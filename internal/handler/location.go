package handler

import (
	"net"
	"net/http"
	"net/netip"

	"github.com/oschwald/maxminddb-golang"
	"shortener/internal/model"
)

// UseLocation enables local lookups when reader is not nil. trusted lists the
// proxy addresses whose X-Real-IP header is believed.
func (h *Handler) UseLocation(reader *maxminddb.Reader, trusted []netip.Prefix) {
	h.geo = reader
	h.trusted = trusted
}

// clientIP returns the visitor's address: the one a trusted proxy reports, or
// else the address of the connection.
func (h *Handler) clientIP(r *http.Request) net.IP {
	host, _, _ := net.SplitHostPort(r.RemoteAddr)
	addr, err := netip.ParseAddr(host)
	if err != nil {
		return net.ParseIP(host)
	}
	addr = addr.Unmap()
	if trustedAddr(addr, h.trusted) {
		if real, err := netip.ParseAddr(r.Header.Get("X-Real-IP")); err == nil {
			return net.IP(real.Unmap().AsSlice())
		}
	}
	return net.IP(addr.AsSlice())
}

// trustedAddr compares unmapped addresses, so a container's IPv4-mapped IPv6
// connection address still matches an IPv4 network.
func trustedAddr(addr netip.Addr, trusted []netip.Prefix) bool {
	for _, prefix := range trusted {
		if prefix.Contains(addr) {
			return true
		}
	}
	return false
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
