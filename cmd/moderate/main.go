package main

import (
	"context"
	"errors"
	"fmt"
	"io"
	"log"
	"os"
	"time"

	"shortener/internal/config"
	"shortener/internal/db"
	"shortener/internal/repository"
)

func main() {
	cfg, err := config.Load()
	if err != nil {
		log.Fatal(err)
	}
	pool, err := db.Open(cfg.DatabaseURL)
	if err != nil {
		log.Fatal(err)
	}
	defer pool.Close()
	os.Exit(run(os.Args[1:], repository.New(pool).Reports, os.Stdout, os.Stderr))
}

// run answers one operator command and returns the exit status.
func run(args []string, reports *repository.ReportRepository, out, errOut io.Writer) int {
	if len(args) == 0 {
		args = []string{"list"}
	}
	switch args[0] {
	case "list":
		if len(args) != 1 {
			return usage(errOut)
		}
		items, err := reports.ListOpen(context.Background())
		if err != nil {
			fmt.Fprintln(errOut, err)
			return 1
		}
		if len(items) == 0 {
			fmt.Fprintln(out, "No open reports.")
			return 0
		}
		for _, item := range items {
			blocked := "no"
			if item.Blocked {
				blocked = "yes"
			}
			fmt.Fprintf(out, "%s  %s  %q  %q  %q  %d open  blocked: %s\n",
				item.Created.UTC().Format(time.RFC3339), item.Code,
				item.Destination, item.Reason, item.Details, item.Open, blocked)
		}
		return 0
	case "block", "unblock", "dismiss":
		if len(args) != 2 {
			return usage(errOut)
		}
		code := args[1]
		var err error
		switch args[0] {
		case "block":
			err = reports.Block(context.Background(), code)
		case "unblock":
			err = reports.Unblock(context.Background(), code)
		case "dismiss":
			err = reports.Dismiss(context.Background(), code)
		}
		if errors.Is(err, repository.ErrNotFound) {
			fmt.Fprintf(errOut, "No such link: %s\n", code)
			return 1
		}
		if err != nil {
			fmt.Fprintln(errOut, err)
			return 1
		}
		fmt.Fprintf(out, "%s %s\n", map[string]string{
			"block": "Blocked", "unblock": "Unblocked", "dismiss": "Dismissed",
		}[args[0]], code)
		return 0
	default:
		fmt.Fprintf(errOut, "Unknown command: %s\n", args[0])
		return 1
	}
}

func usage(w io.Writer) int {
	fmt.Fprintln(w, "Try: moderate [list], moderate block CODE, moderate unblock CODE, moderate dismiss CODE")
	return 1
}
