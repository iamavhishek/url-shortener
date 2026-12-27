package handler

import (
	"fmt"
	"math"
	"net"
	"net/http"
	"strconv"
	"sync"
	"time"
)

const (
	limitWindow  = 15 * time.Minute
	accountLimit = 5  // wrong passwords for one email from one address
	addressLimit = 30 // wrong passwords and sign-ups from one address

	requestLimit = 120 // API and MCP requests of one account each minute
	guestLimit   = 10  // links one address makes without an account each day
	guestWindow  = 24 * time.Hour
	reportLimit  = 10 // reports one address sends each hour
)

type attempt struct {
	key string
	max int
	per time.Duration
}

type window struct {
	count int
	ends  time.Time
}

// limiter counts attempts in memory. A restart clears it, and each server
// process counts on its own. The zero value is ready to use.
type limiter struct {
	mu      sync.Mutex
	windows map[string]window
	sweep   time.Time
}

// take counts one attempt against every key, or none if any key is used up.
// It then returns how long to wait. Counting comes before the password check,
// so many requests at once cannot slip past the limit.
func (l *limiter) take(now time.Time, attempts ...attempt) time.Duration {
	l.mu.Lock()
	defer l.mu.Unlock()
	if l.windows == nil {
		l.windows = map[string]window{}
	}
	if now.After(l.sweep) {
		for key, w := range l.windows {
			if !now.Before(w.ends) {
				delete(l.windows, key)
			}
		}
		l.sweep = now.Add(time.Minute)
	}
	var wait time.Duration
	for _, a := range attempts {
		if w := l.windows[a.key]; now.Before(w.ends) && w.count >= a.max {
			wait = max(wait, w.ends.Sub(now))
		}
	}
	if wait > 0 {
		return wait
	}
	for _, a := range attempts {
		w := l.windows[a.key]
		if !now.Before(w.ends) {
			w = window{ends: now.Add(a.per)}
		}
		w.count++
		l.windows[a.key] = w
	}
	return 0
}

// undo gives back one attempt, for one that was not a wrong guess.
func (l *limiter) undo(attempts ...attempt) {
	l.mu.Lock()
	defer l.mu.Unlock()
	for _, a := range attempts {
		if w, ok := l.windows[a.key]; ok && w.count > 0 {
			w.count--
			l.windows[a.key] = w
		}
	}
}

// clear forgets a key after a correct password.
func (l *limiter) clear(a attempt) {
	l.mu.Lock()
	defer l.mu.Unlock()
	delete(l.windows, a.key)
}

func (h *Handler) byAddress(r *http.Request) attempt {
	return attempt{"address " + addressKey(h.clientIP(r)), addressLimit, limitWindow}
}

func (h *Handler) byAccount(r *http.Request, email string) attempt {
	return attempt{"account " + addressKey(h.clientIP(r)) + " " + email, accountLimit, limitWindow}
}

// Both limits count per account, so more keys don't give more requests.
func byRequest(id int64) attempt {
	return attempt{"request " + strconv.FormatInt(id, 10), requestLimit, time.Minute}
}

func (h *Handler) byGuest(r *http.Request) attempt {
	return attempt{"guest " + addressKey(h.clientIP(r)), guestLimit, guestWindow}
}

func (h *Handler) byReport(r *http.Request) attempt {
	return attempt{"report " + addressKey(h.clientIP(r)), reportLimit, time.Hour}
}

// guestAllowed counts one guest link, or answers 429 when the address is used up.
func (h *Handler) guestAllowed(w http.ResponseWriter, r *http.Request) (attempt, bool) {
	a := h.byGuest(r)
	wait := h.takeLimit(a)
	if wait == 0 {
		return a, true
	}
	w.Header().Set("Retry-After", strconv.Itoa(int(math.Ceil(wait.Seconds()))))
	problem(w, 429, fmt.Sprintf("You can make %d links a day without an account. Sign up for free to make as many as you like.", guestLimit))
	return a, false
}

// addressKey groups IPv6 by /64, because one customer usually holds a whole /64.
func addressKey(ip net.IP) string {
	if ip.To4() == nil && len(ip) == net.IPv6len {
		return ip.Mask(net.CIDRMask(64, 128)).String()
	}
	return ip.String()
}

// allowed counts the attempts, or answers 429 and returns false.
func (h *Handler) allowed(w http.ResponseWriter, attempts ...attempt) bool {
	return h.permit(w, "attempts", attempts...)
}

func (h *Handler) permit(w http.ResponseWriter, what string, attempts ...attempt) bool {
	wait := h.takeLimit(attempts...)
	if wait == 0 {
		return true
	}
	w.Header().Set("Retry-After", strconv.Itoa(int(math.Ceil(wait.Seconds()))))
	problem(w, 429, tooMany(what, wait))
	return false
}

func (h *Handler) takeLimit(attempts ...attempt) time.Duration {
	if h.noLimits {
		return 0
	}
	return h.limits.take(time.Now(), attempts...)
}

func tooMany(what string, wait time.Duration) string {
	unit, minutes := "minutes", int(math.Ceil(wait.Minutes()))
	if minutes == 1 {
		unit = "minute"
	}
	return fmt.Sprintf("Too many %s. Try again in %d %s.", what, minutes, unit)
}
