// Package mail sends short plain-text emails through SMTP or logs them in development.
package mail

import (
	"context"
	"crypto/rand"
	"crypto/tls"
	"encoding/hex"
	"errors"
	"log"
	"mime"
	"mime/quotedprintable"
	"net"
	netmail "net/mail"
	"net/smtp"
	"strconv"
	"strings"
	"time"
)

// Message is one plain-text email.
type Message struct {
	To      string
	Subject string
	Text    string
}

// Sender delivers one message.
type Sender interface {
	Send(ctx context.Context, m Message) error
}

// SMTP sends mail through an SMTP server.
type SMTP struct {
	Host     string
	Port     int
	User     string
	Password string
	From     string
}

// Send connects, validates the message and delivers it within 20 seconds.
func (s *SMTP) Send(ctx context.Context, m Message) error {
	if strings.ContainsAny(s.From, "\r\n") {
		return errors.New("mail: invalid sender")
	}
	if strings.ContainsAny(m.To, "\r\n") {
		return errors.New("mail: invalid recipient")
	}
	if strings.ContainsAny(m.Subject, "\r\n") {
		return errors.New("mail: invalid subject")
	}
	from, err := netmail.ParseAddress(s.From)
	if err != nil {
		return errors.New("mail: invalid sender")
	}
	to, err := netmail.ParseAddress(m.To)
	if err != nil {
		return errors.New("mail: invalid recipient")
	}
	if s.Host == "" {
		return errors.New("mail: missing SMTP host")
	}
	port := s.Port
	if port == 0 {
		port = 587
	}
	body, err := compose(s.From, from.Address, m)
	if err != nil {
		return err
	}

	// One deadline covers the connection, TLS handshake, SMTP talk and data.
	ctx, cancel := context.WithTimeout(ctx, 20*time.Second)
	defer cancel()
	deadline, ok := ctx.Deadline()
	if !ok {
		deadline = time.Now().Add(20 * time.Second)
	}
	addr := net.JoinHostPort(s.Host, strconv.Itoa(port))
	var dialer net.Dialer
	conn, err := dialer.DialContext(ctx, "tcp", addr)
	if err != nil {
		return errors.New("mail: could not connect to the mail server")
	}
	defer conn.Close()
	if err := conn.SetDeadline(deadline); err != nil {
		return err
	}
	tlsConfig := &tls.Config{ServerName: s.Host, MinVersion: tls.VersionTLS12}
	if port == 465 {
		tlsConn := tls.Client(conn, tlsConfig)
		if err := tlsConn.HandshakeContext(ctx); err != nil {
			return errors.New("mail: secure connection failed")
		}
		conn = tlsConn
	}
	client, err := smtp.NewClient(conn, s.Host)
	if err != nil {
		return errors.New("mail: the mail server did not answer")
	}
	defer client.Close()
	if port != 465 {
		offered, _ := client.Extension("STARTTLS")
		if offered {
			if err := client.StartTLS(tlsConfig); err != nil {
				return errors.New("mail: secure connection failed")
			}
		} else if !localHost(s.Host) {
			return errors.New("mail: the mail server does not offer STARTTLS")
		}
	}
	if s.User != "" {
		auth := smtp.PlainAuth("", s.User, s.Password, s.Host)
		if err := client.Auth(auth); err != nil {
			return errors.New("mail: the mail server refused the login")
		}
	}
	if err := client.Mail(from.Address); err != nil {
		return errors.New("mail: the sender address was refused")
	}
	if err := client.Rcpt(to.Address); err != nil {
		return errors.New("mail: the recipient address was refused")
	}
	w, err := client.Data()
	if err != nil {
		return errors.New("mail: the mail server refused the message")
	}
	if _, err := w.Write(body); err != nil {
		w.Close()
		return errors.New("mail: sending the message failed")
	}
	if err := w.Close(); err != nil {
		return errors.New("mail: the mail server refused the message")
	}
	client.Quit()
	return nil
}

// localHost allows plaintext SMTP only for a server on the same machine.
func localHost(host string) bool {
	return strings.EqualFold(host, "localhost") || host == "127.0.0.1"
}

// compose builds the headers and quoted-printable body with CRLF line endings.
func compose(from, fromAddr string, m Message) ([]byte, error) {
	domain := "localhost"
	if at := strings.LastIndex(fromAddr, "@"); at >= 0 && at+1 < len(fromAddr) {
		domain = fromAddr[at+1:]
	}
	var text strings.Builder
	text.WriteString("From: " + from + "\r\n")
	text.WriteString("To: " + m.To + "\r\n")
	text.WriteString("Subject: " + mime.QEncoding.Encode("utf-8", m.Subject) + "\r\n")
	text.WriteString("Date: " + time.Now().Format(time.RFC1123Z) + "\r\n")
	text.WriteString("Message-ID: <" + messageID() + "@" + domain + ">\r\n")
	text.WriteString("MIME-Version: 1.0\r\n")
	text.WriteString("Content-Type: text/plain; charset=utf-8\r\n")
	text.WriteString("Content-Transfer-Encoding: quoted-printable\r\n")
	text.WriteString("\r\n")

	qp := quotedprintable.NewWriter(&text)
	if _, err := qp.Write([]byte(m.Text)); err != nil {
		return nil, err
	}
	if err := qp.Close(); err != nil {
		return nil, err
	}
	return []byte(text.String()), nil
}

func messageID() string {
	var b [12]byte
	rand.Read(b[:])
	return hex.EncodeToString(b[:])
}

// Log writes a message to the log, for development without a mail server.
type Log struct{}

func (Log) Send(ctx context.Context, m Message) error {
	log.Printf("Mail to %s\nSubject: %s\n\n%s", m.To, m.Subject, m.Text)
	return nil
}
