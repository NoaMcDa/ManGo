# Chapter 3: Harvest season

> All the fruit ripened the same morning. A thousand mangoes are picked at
> once, and the sensors flood the folder.

## Mission

Build a worker pool with a limit on concurrency, and filter out duplicate
`fsnotify` events.

## Requirements

- [ ] At most `AGENT_WORKERS` uploads in flight at the same time.
- [ ] Debounce repeated events for the same file.
- [ ] Each file is uploaded exactly once when nothing fails.
- [ ] The vault is safe for concurrent requests.
- [ ] No data races: your tests pass with `-race`.
- [ ] A benchmark comparing 1, 8 and 32 workers (`go test -bench`).

## What the island does

1. Sets `AGENT_WORKERS=16`.
2. Writes 1,000 files in about 2 seconds.
3. Touches each file twice more, to cause duplicate `Write` events.
4. Its proxy makes every upload take at least 100 ms, like a slow link, so an
   agent with no limit piles up far more than 16 uploads.
5. It counts uploads in flight and uploads per file.
6. Builds everything with `-race`.

**Pass:** 1,000 of 1,000 within 30 seconds, never more than 16 in flight, each
file uploaded exactly once, no race report.

## Why Go

A goroutine costs a few KB, and channels make concurrency a normal part of the
code, not a library.

## Hints

<details><summary>Hint 1: shape of a worker pool</summary>

One goroutine reads events and puts file names on a channel. N worker
goroutines read from that channel and upload. A `sync.WaitGroup`, or
`errgroup` from `golang.org/x/sync`, lets you wait for them to finish.
</details>

<details><summary>Hint 2: debounce</summary>

Keep a map from file name to a timer. Every new event resets that file's
timer. When it fires, the file goes on the channel. Guard the map with a
mutex, or own it from a single goroutine.
</details>

<details><summary>Hint 3: the race detector</summary>

`go test -race ./...` and `go build -race` find real races. The report shows
both goroutines and the exact lines.
</details>

## Read more, offline

```bash
go doc sync
go doc golang.org/x/sync/errgroup
go doc golang.org/x/sync/semaphore
```
