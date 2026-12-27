package mail

import (
	"bufio"
	"context"
	"encoding/base64"
	"fmt"
	"net"
	"strings"
	"sync"
	"testing"
)

// fakeServer is a tiny SMTP server that records one message.
type fakeServer struct {
	ln    net.Listener
	wg    sync.WaitGroup
	auth  string
	from  string
	to    string
	data  string
	admin bool
}

func startServer(t *testing.T, advertiseAuth bool) *fakeServer {
	t.Helper()
	ln, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { ln.Close() })
	s := &fakeServer{ln: ln, admin: advertiseAuth}
	s.wg.Add(1)
	go func() {
		defer s.wg.Done()
		conn, err := ln.Accept()
		if err != nil {
			return
		}
		defer conn.Close()
		reader := bufio.NewReader(conn)
		fmt.Fprint(conn, "220 localhost ESMTP\r\n")
		for {
			line, err := reader.ReadString('\n')
			if err != nil {
				return
			}
			line = strings.TrimSuffix(strings.TrimSuffix(line, "\n"), "\r")
			switch {
			case strings.HasPrefix(line, "EHLO"):
				if s.admin {
					fmt.Fprint(conn, "250-localhost\r\n250-AUTH PLAIN\r\n250 OK\r\n")
				} else {
					fmt.Fprint(conn, "250-localhost\r\n250 OK\r\n")
				}
			case strings.HasPrefix(line, "AUTH PLAIN "):
				s.auth = strings.TrimPrefix(line, "AUTH PLAIN ")
				fmt.Fprint(conn, "235 ok\r\n")
			case strings.HasPrefix(line, "MAIL FROM:"):
				s.from = strings.TrimPrefix(line, "MAIL FROM:")
				fmt.Fprint(conn, "250 ok\r\n")
			case strings.HasPrefix(line, "RCPT TO:"):
				s.to = strings.TrimPrefix(line, "RCPT TO:")
				fmt.Fprint(conn, "250 ok\r\n")
			case line == "DATA":
				fmt.Fprint(conn, "354 go\r\n")
				var b strings.Builder
				for {
					part, err := reader.ReadString('\n')
					if err != nil {
						break
					}
					if part == ".\r\n" {
						break
					}
					if strings.HasPrefix(part, "..") {
						part = part[1:]
					}
					b.WriteString(part)
				}
				s.data = b.String()
				fmt.Fprint(conn, "250 queued\r\n")
			case strings.HasPrefix(line, "QUIT"):
				fmt.Fprint(conn, "221 bye\r\n")
				return
			default:
				fmt.Fprint(conn, "250 ok\r\n")
			}
		}
	}()
	return s
}

func (s *fakeServer) port() int {
	return s.ln.Addr().(*net.TCPAddr).Port
}

func TestSMTPSend(t *testing.T) {
	srv := startServer(t, true)
	sender := &SMTP{Host: "127.0.0.1", Port: srv.port(), User: "mailer", Password: "pw",
		From: "Snip <no-reply@snip.example>"}
	text := "Hello,\nThis is a test line that is definitely longer than seventy six characters so that it wraps.\n\nCafé au lait\n"
	err := sender.Send(context.Background(), Message{To: "User <user@example.org>", Subject: "Grüße von Snip", Text: text})
	if err != nil {
		t.Fatal(err)
	}
	srv.wg.Wait()

	if srv.from != "<no-reply@snip.example>" || srv.to != "<user@example.org>" {
		t.Fatalf("envelope from=%q to=%q", srv.from, srv.to)
	}
	if got, err := base64.StdEncoding.DecodeString(srv.auth); err != nil || string(got) != "\x00mailer\x00pw" {
		t.Fatalf("auth = %q, %v", srv.auth, err)
	}
	headers, body, ok := strings.Cut(srv.data, "\r\n\r\n")
	if !ok {
		t.Fatalf("missing header separator: %q", srv.data)
	}
	for _, line := range []string{
		"From: Snip <no-reply@snip.example>",
		"To: User <user@example.org>",
		"MIME-Version: 1.0",
		"Content-Type: text/plain; charset=utf-8",
		"Content-Transfer-Encoding: quoted-printable",
		"Date: ",
		"Message-ID: <",
		"@snip.example>",
	} {
		if !strings.Contains(headers, line) {
			t.Errorf("headers missing %q:\n%s", line, headers)
		}
	}
	subject := ""
	for _, line := range strings.Split(headers, "\r\n") {
		if strings.HasPrefix(line, "Subject: ") {
			subject = strings.TrimPrefix(line, "Subject: ")
		}
	}
	if !strings.Contains(subject, "=?utf-8?") {
		t.Errorf("subject not encoded: %q", subject)
	}
	if !strings.Contains(body, "Hello,\r\n") || !strings.Contains(body, "Caf=C3=A9 au lait") {
		t.Errorf("unexpected quoted-printable body:\n%s", body)
	}
	rest := strings.ReplaceAll(srv.data, "\r\n", "")
	if strings.ContainsAny(rest, "\r\n") {
		t.Errorf("message has bare line endings: %q", srv.data)
	}
}

func TestSMTPNoAuthWithoutUser(t *testing.T) {
	srv := startServer(t, true)
	sender := &SMTP{Host: "127.0.0.1", Port: srv.port(), From: "hi@snp.example"}
	if err := sender.Send(context.Background(), Message{To: "user@example.org", Subject: "Hi", Text: "Body\n"}); err != nil {
		t.Fatal(err)
	}
	srv.wg.Wait()
	if srv.auth != "" {
		t.Fatalf("sent AUTH without a user: %q", srv.auth)
	}
}

func TestSMTPHeaderInjection(t *testing.T) {
	for _, m := range []Message{
		{To: "user@example.org\r\nBcc: victim@example.net", Subject: "Hi", Text: "Body"},
		{To: "user@example.org", Subject: "Hi\r\nBcc: victim@example.net", Text: "Body"},
		{To: "user@example.org", Subject: "Hi\nBcc: victim@example.net", Text: "Body"},
	} {
		err := (&SMTP{Host: "127.0.0.1", Port: 1, From: "hi@snp.example"}).Send(context.Background(), m)
		if err == nil || !strings.Contains(err.Error(), "invalid") {
			t.Errorf("accepted %+v: %v", m, err)
		}
	}
	err := (&SMTP{Host: "127.0.0.1", Port: 1, From: "hi@snp.example\r\nBcc: x@example.net"}).
		Send(context.Background(), Message{To: "user@example.org", Subject: "Hi", Text: "Body"})
	if err == nil || !strings.Contains(err.Error(), "invalid") {
		t.Errorf("accepted injected sender: %v", err)
	}
}

func TestLocalHost(t *testing.T) {
	if !localHost("localhost") || !localHost("127.0.0.1") {
		t.Fatal("local host not allowed")
	}
	if localHost("smtp.example.org") || localHost("localhost.example.org") {
		t.Fatal("remote host treated as local")
	}
}
