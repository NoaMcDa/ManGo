# Chapter 6: The tsunami

> A giant wave hits the bunker. The vault goes down in the middle of a
> transfer, and the agent's power can be cut at any moment. The island is
> sinking.

## Mission

The agent remembers what it hasn't sent yet, carries on after a crash, and
shuts down cleanly when asked.

## Requirements

- [ ] A local queue on disk, under `AGENT_STATE_DIR`, so after a restart the agent continues where it stopped.
- [ ] A `context.Context` passed to every long operation, cancelled on shutdown.
- [ ] SIGTERM: the agent finishes or saves what it's doing and exits within 10 seconds.
- [ ] The vault shuts down with `http.Server.Shutdown`, and never leaves a half-written file visible.
- [ ] Uploading the same file again never creates a duplicate.

## What the island does

1. Writes 500 files over time, every 25th one 2 to 4 MB. Each file appears
   complete (written next to the folder, then moved in).
2. Kills your vault with `SIGKILL` 5 times at random moments, and restarts it.
3. Sends `SIGTERM` to your agent during an upload, then starts it again.
4. Times every shutdown.
5. Compares the vault with the folder at the end.

**Pass:** 500 of 500 match, no half-written content is ever returned, and every
shutdown takes under 10 seconds.

## Why Go

`context` is the standard way to cancel work across goroutines, and the whole
standard library respects it.

## Hints

<details><summary>Hint 1: what does the queue need to remember?</summary>

Only the names that were seen but not yet confirmed by the vault. Write the
entry before you start an upload, and remove it after the `2xx`.
</details>

<details><summary>Hint 2: surviving a crash</summary>

Write to a temporary file, `Sync()` it, then `os.Rename` it into place. A
rename within one folder is atomic. The same trick protects the vault.
</details>

<details><summary>Hint 3: shutdown order</summary>

`signal.NotifyContext` gives you a context that's cancelled on SIGTERM. Stop
taking new work, let in-flight uploads finish or save them to the queue, then
return from `main`.
</details>

## Read more, offline

```bash
go doc context
go doc os/signal.NotifyContext
go doc net/http.Server.Shutdown
```
