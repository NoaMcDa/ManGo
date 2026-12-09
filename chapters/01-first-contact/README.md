# Chapter 1: First contact

> The first sensor on the island wakes up and writes a file. The bunker is
> silent. If that file never reaches the vault, nobody will know the orchard
> is still alive.

## Mission

Build the skeleton: an agent that watches a folder and sends every new file,
and a basic vault that receives and stores them.

## Requirements

- [ ] The agent sends every file that is already in `AGENT_WATCH_DIR` when it starts.
- [ ] The agent watches the folder with `fsnotify` and sends every new file with `PUT /files/{name}`.
- [ ] The vault stores each file under `VAULT_DATA_DIR` and returns `201`.
- [ ] `GET /files/{name}` returns exactly what was stored, or `404`.
- [ ] The vault's storage sits behind an interface (for example `Store`), with a disk implementation, so you can swap it in tests.
- [ ] Your own tests for the vault's store and upload path, using `net/http/httptest`.
- [ ] Both programs exit with code 0 on SIGTERM (the skeleton already does).

## What the island does

1. Puts 5 files in the folder **before** starting your agent.
2. Starts both programs and writes 15 more files, slowly.
3. Reads all 20 back with `GET /files/{name}` and compares byte for byte.
4. Runs `go vet` and `gofmt -l`.

**Pass:** 20 of 20 mangoes in the vault, `go vet` and `gofmt` clean.

## Why Go

A small network service that compiles to one binary with no dependencies.
That's exactly what Go was built for.

## Hints

<details><summary>Hint 1: where to start</summary>

Start with the vault, because you can test it with `curl` alone. Then write the
agent's "send one file" function. Then the "send everything already there"
loop. Only then add `fsnotify`.
</details>

<details><summary>Hint 2: fsnotify events</summary>

`fsnotify` gives you `Create` and `Write` events. A file is often created
empty and written right after, so you may see both. Sending a file twice is
fine in this chapter: the second `PUT` just replaces the content.
</details>

<details><summary>Hint 3: testing the vault</summary>

`httptest.NewRecorder()` lets you call a handler directly, with no network.
`t.TempDir()` gives each test its own clean folder.
</details>

## Read more, offline

```bash
go doc net/http.ServeMux
go doc net/http/httptest
go doc github.com/fsnotify/fsnotify
```
