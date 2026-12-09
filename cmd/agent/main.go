// Command agent is the island's side of Operation ManGO.
//
// It watches a folder and sends every file in it to the seed vault.
// This is a skeleton: it reads its settings, says hello, and waits to be
// stopped. Nothing is sent yet. Chapter 1 is where you make it work.
//
// You may restructure this however you like (packages under internal/,
// a different folder, other names). The only fixed rules are in CONTRACT.md.
package main

import (
	"context"
	"log/slog"
	"os"
	"os/signal"
	"syscall"
)

func main() {
	watchDir := os.Getenv("AGENT_WATCH_DIR")
	vaultURL := os.Getenv("AGENT_VAULT_URL")

	slog.Info("agent starting", "watch_dir", watchDir, "vault_url", vaultURL)

	// Stop cleanly on Ctrl+C or SIGTERM. CONTRACT.md: exit 0 within 10 seconds.
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()

	// TODO(chapter 1): send the files that are already in watchDir,
	// then watch it with fsnotify and send every new file to the vault
	// with PUT {vaultURL}/files/{name}.
	slog.Warn("TODO: watch the island. No mango is being saved yet.")

	<-ctx.Done()
	slog.Info("agent stopped")
}
