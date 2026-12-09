# Chapter 2: The storm

> A storm hits the island. The connection drops every few seconds, and some
> files arrive damaged. The bunker has one simple law: not a single mango may
> be lost.

## Mission

Teach the agent and the vault to handle failure the Go way: return a clear
error, wrap it, and decide when it's worth trying again.

## Requirements

- [ ] The agent sends `X-Content-SHA256` with every upload, and the vault returns `422` when the body doesn't match.
- [ ] The vault returns `507` with a clear message when an upload would exceed `VAULT_QUOTA_BYTES`.
- [ ] Sentinel errors and at least one error type of your own, wrapped with `%w`, checked with `errors.Is` / `errors.As`.
- [ ] Retry with exponential backoff and jitter, only when trying again can help: network errors, `5xx`, `507`, and `422` (the transfer was damaged, the file on disk is fine). Never for other `4xx` such as `400` or `401`.
- [ ] Don't send a file while it's still being written. However you detect that, the final content must arrive.
- [ ] Structured logs with `log/slog`. No `panic` anywhere.

## What the island does

1. Its proxy drops 30% of connections in the middle of the body.
2. It flips bytes in 10% of upload bodies on the way to the vault.
3. It writes some files slowly, in small chunks.
4. It sends one corrupted upload straight to your vault and expects `422`.
5. It starts a second copy of your vault with `VAULT_QUOTA_BYTES=4096`, sends a
   1 KB upload (expects `2xx`) and an 8 KB upload (expects `507`, and nothing stored).

**Pass:** every file arrives intact, the corrupted upload got `422`, the quota
upload got `507`, and no `panic`.

## Why Go

There are no exceptions. An error is a value you return and check, which forces
you to think about every failure.

## Hints

<details><summary>Hint 1: which errors are temporary?</summary>

A dropped connection gives you an error from `client.Do`. A corrupted body
gives you `422`, which means "send it again", because the file on disk is fine
and only the transfer was damaged. Decide per status code, in one small
function you can unit test.
</details>

<details><summary>Hint 2: backoff</summary>

Wait `base * 2^attempt`, capped at a maximum, plus a random jitter so that many
files don't retry at the same instant. `time.After` inside a `select` lets you
stop waiting early later, in chapter 6.
</details>

<details><summary>Hint 3: files still being written</summary>

One common approach: after the last event on a file, wait until it has been
quiet for a short time before sending. Another: if a newer event arrives after
you sent it, send it again.
</details>

## Read more, offline

```bash
go doc errors
go doc log/slog
go doc crypto/sha256
```
