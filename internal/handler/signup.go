package handler

import (
	"net/http"
	"regexp"
	"strings"
	"unicode"
	"unicode/utf8"
)

const maxName = 60

type person struct {
	FirstName string
	LastName  string
	Phone     string
}

type signup struct {
	credentials
	person
}

var (
	validPhone   = regexp.MustCompile(`^\+?[0-9]{7,15}$`)
	phoneSpacing = strings.NewReplacer(" ", "", "-", "", ".", "", "(", "", ")", "")
)

func readSignup(w http.ResponseWriter, r *http.Request) (signup, bool) {
	var s signup
	if !readBody(w, r, &s) {
		return s, false
	}
	ok := s.person.check(w) && s.credentials.check(w)
	return s, ok
}

// check tidies the name and phone, or answers 400 and returns false.
func (p *person) check(w http.ResponseWriter) bool {
	p.FirstName, p.LastName = cleanName(p.FirstName), cleanName(p.LastName)
	if p.FirstName == "" {
		problem(w, 400, "Enter your first name.")
		return false
	}
	if p.LastName == "" {
		problem(w, 400, "Enter your last name.")
		return false
	}
	if utf8.RuneCountInString(p.FirstName) > maxName || utf8.RuneCountInString(p.LastName) > maxName {
		problem(w, 400, "Use up to 60 characters for each name.")
		return false
	}
	// People type phone numbers in many ways, so keep only the number.
	p.Phone = phoneSpacing.Replace(strings.TrimSpace(p.Phone))
	if p.Phone != "" && !validPhone.MatchString(p.Phone) {
		problem(w, 400, "Enter a phone number with 7 to 15 digits, or leave it empty.")
		return false
	}
	return true
}

// cleanName drops control characters and repeated spaces.
func cleanName(name string) string {
	name = strings.Map(func(r rune) rune {
		if unicode.IsControl(r) {
			return ' '
		}
		return r
	}, name)
	return strings.Join(strings.Fields(name), " ")
}
