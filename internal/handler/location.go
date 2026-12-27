package handler

import (
	"net"
	"net/http"

	"github.com/oschwald/maxminddb-golang"
	"shortener/internal/model"
)

// UseLocation enables local lookups when reader is not nil. Only enable proxy mode when a trusted
// loopback proxy replaces X-Real-IP on every request.
func (h *Handler) UseLocation(reader *maxminddb.Reader, trustProxy bool) {
	h.geo = reader
	h.trustProxy = trustProxy
}

// clientIP returns the visitor's address: the one a trusted proxy reports, or
// else the address of the connection.
func (h *Handler) clientIP(r *http.Request) net.IP {
	host, _, _ := net.SplitHostPort(r.RemoteAddr)
	ip := net.ParseIP(host)
	if h.trustProxy && ip.IsLoopback() {
		if real := net.ParseIP(r.Header.Get("X-Real-IP")); real != nil {
			return real
		}
	}
	return ip
}

func (h *Handler) location(r *http.Request) model.Location {
	if h.geo == nil {
		return model.Location{}
	}
	ip := h.clientIP(r)
	if !ip.IsGlobalUnicast() || ip.IsPrivate() {
		return model.Location{}
	}

	var record struct {
		CountryName string `maxminddb:"country_name"`
	}
	if err := h.geo.Lookup(ip, &record); err != nil {
		return model.Location{}
	}
	return model.Location{Country: record.CountryName}
}
