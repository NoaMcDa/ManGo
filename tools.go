//go:build tools

// This file only keeps the course's allowed libraries in go.mod and vendor/,
// so they are there when you need them, even with no internet.
// You don't need to touch it. Import these from your own code when you're ready.
package tools

import (
	_ "github.com/fsnotify/fsnotify"
	_ "golang.org/x/sync/errgroup"
	_ "golang.org/x/sync/semaphore"
)
