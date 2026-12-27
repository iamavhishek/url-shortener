package handler

import (
	"encoding/json"
	"errors"
	"log"
	"net/http"
)

func respond(w http.ResponseWriter, status int, data any) {
	w.Header().Set("Content-Type", "application/json")
	w.Header().Set("Cache-Control", "no-store")
	w.WriteHeader(status)
	json.NewEncoder(w).Encode(data)
}

func problem(w http.ResponseWriter, status int, message string) {
	respond(w, status, map[string]string{"error": message})
}

// refusal is an error whose text is written for the person or program asking.
type refusal struct {
	status  int
	message string
}

func (e refusal) Error() string { return e.message }

// fail answers with a refusal as it is, and hides any other error.
func fail(w http.ResponseWriter, err error) {
	var no refusal
	if errors.As(err, &no) {
		problem(w, no.status, no.message)
		return
	}
	serverError(w, err)
}

func serverError(w http.ResponseWriter, err error) {
	log.Print(err)
	problem(w, 500, "Something went wrong. Please try again.")
}

func readBody(w http.ResponseWriter, r *http.Request, target any) bool {
	r.Body = http.MaxBytesReader(w, r.Body, 16384)
	if err := json.NewDecoder(r.Body).Decode(target); err != nil {
		problem(w, 400, "Invalid request body.")
		return false
	}
	return true
}
