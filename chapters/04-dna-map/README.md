# Chapter 4: The DNA map

> The full genome of the mango has been found: a 5 GB file. The island's
> computer has only 256 MB of memory. Load it into memory and the map is lost.

## Mission

Move files as streams, without loading them into memory, and prove it with
measurements.

## Requirements

- [ ] Streaming upload: copy from the file to the request with `io.Copy`, never `io.ReadAll` or `os.ReadFile`.
- [ ] The SHA-256 header must still be right, without reading the file into memory.
- [ ] The vault writes to disk as a stream and computes the hash while writing.
- [ ] Bonus: chunked upload that can resume from the middle (your own endpoint, see `CONTRACT.md`).
- [ ] A benchmark with `-benchmem` for a large file.
- [ ] A heap profile from `pprof`, attached to your merge request with a short explanation.

## What the island does

1. Writes one large file next to the folder and moves it in when it's complete:
   1 GB in CI, 5 GB in the final event.
2. Builds without `-race` this time, because the race detector multiplies memory.
3. Reads your agent's peak memory from the operating system while it uploads.
4. Checks the SHA-256 of what's in the vault.

**Pass:** the file arrives intact and the agent's peak memory stays under 256 MB.

## Why Go

Go has a garbage collector, but `io.Reader` and `io.Writer` give you full
control over what's in memory at any moment.

## Hints

<details><summary>Hint 1: the hash header comes before the body</summary>

You need the hash in a header, but headers are sent before the body. One option
is to read the file twice: once through `sha256.New()` with `io.Copy`, then
again for the upload. Both passes use a small buffer, not the whole file.
</details>

<details><summary>Hint 2: on the vault side</summary>

`io.TeeReader` or `io.MultiWriter` lets you write to a file and to a hash at the
same time. Write to a temporary file and rename it only when the hash matches.
</details>

<details><summary>Hint 3: measuring</summary>

`go test -bench . -benchmem -memprofile mem.out`, then `go tool pprof mem.out`.
</details>

## Read more, offline

```bash
go doc io.Copy
go doc io.Pipe
go doc runtime/pprof
```
