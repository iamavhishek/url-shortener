package main

import (
	"bytes"
	"strings"
	"testing"
)

func TestModerateBadCommands(t *testing.T) {
	for _, args := range [][]string{{"nope"}, {"block"}, {"unblock"}, {"dismiss"}, {"list", "extra"}} {
		var out, errOut bytes.Buffer
		if code := run(args, nil, &out, &errOut); code != 1 {
			t.Fatalf("%v exited %d", args, code)
		}
		if errOut.Len() == 0 || !strings.Contains(errOut.String(), "Try:") && !strings.Contains(errOut.String(), "Unknown command") {
			t.Fatalf("%v wrote %q", args, errOut.String())
		}
	}
	var out, errOut bytes.Buffer
	if code := run([]string{"nope"}, nil, &out, &errOut); code != 1 || !strings.Contains(errOut.String(), "Unknown command: nope") {
		t.Fatalf("unknown command: %d %q", code, errOut.String())
	}
}
