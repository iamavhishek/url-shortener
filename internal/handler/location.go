package handler

import (
	"net"
	"net/http"

	"github.com/oschwald/maxminddb-golang"
	"shortener/internal/model"
)

// UseLocation enables local lookups. Only enable proxy mode when a trusted
// loopback proxy replaces X-Real-IP on every request.
func (h *Handler) UseLocation(reader *maxminddb.Reader, trustProxy bool) {
	h.geo = reader
	h.trustProxy = trustProxy
}

type place struct {
	Names map[string]string `maxminddb:"names"`
}

func (h *Handler) location(r *http.Request) model.Location {
	if h.geo == nil {
		return model.Location{}
	}
	host, _, _ := net.SplitHostPort(r.RemoteAddr)
	ip := net.ParseIP(host)
	if h.trustProxy && ip.IsLoopback() {
		ip = net.ParseIP(r.Header.Get("X-Real-IP"))
	}
	if !ip.IsGlobalUnicast() || ip.IsPrivate() {
		return model.Location{}
	}

	var record struct {
		Country      place   `maxminddb:"country"`
		Subdivisions []place `maxminddb:"subdivisions"`
		City         place   `maxminddb:"city"`
	}
	if err := h.geo.Lookup(ip, &record); err != nil {
		return model.Location{}
	}
	result := model.Location{Country: record.Country.Names["en"], City: record.City.Names["en"]}
	if len(record.Subdivisions) > 0 {
		result.Region = record.Subdivisions[0].Names["en"]
	}
	return result
}
