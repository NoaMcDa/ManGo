# Operation ManGO 🥭

**Classified · Mission file · 2087**

Every mango on Earth is extinct, except one secret orchard on a sinking island.
Sensors in the orchard write files into a folder: photos, temperatures, the DNA
of the fruit. You are the engineering team in the bunker. Your mission is to
write, in Go, an **agent** that moves every file from the island to the **seed
vault** before the sea swallows it.

By the end you will have two programs that work together:

| Program | Where it runs | What it does |
| --- | --- | --- |
| `agent` | on the island | watches a folder and sends every file to the vault, through storms, floods and crashes |
| `vault` | in the bunker | receives files, checks them, keeps them safe, rejects fakes |

## How the course works

The exercise has 7 chapters. Each one adds a new disaster to the island and a
new Go skill to your code. You keep working on the same code from chapter to
chapter.

| # | Chapter | You learn |
| --- | --- | --- |
| 1 | [First contact](chapters/01-first-contact/README.md) | modules, packages, `net/http`, `fsnotify`, `httptest` |
| 2 | [The storm](chapters/02-storm/README.md) | errors as values, `%w`, `errors.Is/As`, retry with backoff, `slog` |
| 3 | [Harvest season](chapters/03-harvest/README.md) | goroutines, channels, worker pools, `-race` |
| 4 | [The DNA map](chapters/04-dna-map/README.md) | `io.Reader`, streaming, `pprof`, benchmarks |
| 5 | [A spy on the team](chapters/05-spy/README.md) | `crypto/sha256`, HMAC, table tests, fuzzing |
| 6 | [The tsunami](chapters/06-tsunami/README.md) | `context`, graceful shutdown, a crash-safe queue |
| 7 | [Launch day](chapters/07-launch-day/README.md) | Docker, linting, CI, code review |

**The island checks you.** Every push runs a pipeline with three jobs:

- `lint`: `gofmt`, `go vet` and `golangci-lint`.
- `unit`: your own tests, with the race detector.
- `island`: the island scenario for every chapter from 1 up to the one you're on.
  It creates files, breaks the network, kills your programs, then counts how
  many mangoes reached the vault intact.

Green means the chapter passed. You don't need to wait for anyone: move on.

The only manual check is the final review in chapter 7.

## The rules

1. **[CONTRACT.md](CONTRACT.md) is the only fixed thing.** Program names, settings,
   HTTP endpoints and status codes. Everything else, such as packages, folders,
   function names and design, is yours. Two people can pass with completely
   different code.
2. **No internet.** Only the standard library and the libraries in `vendor/`
   (`fsnotify`, `golang.org/x/sync`). That's plenty.
3. **Don't edit `.gitlab-ci.yml`.** It's how the island checks you.
4. **Already know Go?** Skim chapters 1 and 2, but you still have to pass them.

## Getting started

```bash
git clone <your fork URL>
cd mango-mission
make build          # builds bin/agent and bin/vault
make test           # your tests, with -race
make lint           # same lint as CI
make island CH=1    # runs the chapter 1 check locally (needs Docker)
```

`make island` runs the CI image on your machine. If your image has a registry
name, pass it: `make island CH=1 MANGO_CI_IMAGE=registry.internal/go-training/mango-ci:1.0`.

A fresh fork **fails** chapter 1 with "0 of 20 mangoes saved". That's your
starting point. Read [chapter 1](chapters/01-first-contact/README.md) and begin.

## Moving to the next chapter

When the pipeline is green for your current chapter:

```bash
echo 2 > .mango-chapter
git commit -am "start chapter 2" && git push
```

From now on the island also re-checks every earlier chapter, so a change that
breaks chapter 1 is caught at once.

## The scoreboard 🏆

Passing is the minimum. The scoreboard compares **how well** your agent works.
Every island run (in CI or with `make island`) ends with a score line of
measured results and writes `island-out/score.json`:

```
🏆 Score for dana: ch1 ✓ 0.22 s · ch2 ✓ 1.13 s · ch3 ✓ 140 files/s · ch4 ✓ 177 MB/s 9 MB
```

| Chapter | Measured | Better is |
|---|---|---|
| 1 First contact | delivery lag: how long after the last file appears until all are in the vault | lower |
| 2 Storm | recovery lag under dropped and corrupted uploads | lower |
| 3 Harvest | throughput, files per second | higher |
| 4 DNA map | transfer speed (MB/s) and agent memory (MB), half the points each | speed higher, memory lower |
| 5 Spy | vault storage per unique byte (1.00x = no duplicates) | lower |
| 6 Tsunami | recovery lag after the crashes | lower |
| 7 Launch day | image size | lower |

Each passing chapter is worth up to 100 points: the best result in the class
gets 100, everyone else in proportion. A failed chapter scores nothing, so fast
and wrong never pays. Your best passing result per chapter counts. Tiny
differences don't count (lags under 0.5 s, memory under 20 MB, storage under
1.00x and images under 2 MB all score as the best).

Scores go to the `scoreboard` branch of the staff repo, and the board in the
room shows them:

- **CI does it for you** when staff have set it up (the `scoreboard` job).
- **No CI runner?** Run `make island`, then `make submit`. The first time, tell
  git where the staff repo is: `git remote add upstream <staff mango-mission URL>`.

Your name comes from `git config user.name` (or `make island MANGO_NAME=dana`).
Score files are signed by the island. Edit one and the board ignores it. The
only way up the board is a faster, leaner agent.

## Where things are

```
mango-mission/
├── README.md          this file
├── CONTRACT.md        the only fixed rules
├── .mango-chapter     the chapter you're on
├── chapters/          one folder per chapter: story, task, what the island checks
├── cmd/agent/         skeleton agent
├── cmd/vault/         skeleton vault
├── deploy/Dockerfile  chapter 7
├── Makefile           build, test, lint, island, submit
├── scripts/           submit-score.sh (used by make submit and CI)
├── tools.go           keeps the allowed libraries vendored, ignore it
└── vendor/            the allowed libraries
```

Feel free to add `internal/` packages, tests, benchmarks, or anything else.

## Stuck?

- Each chapter README has hints, from gentle to very direct.
- The `island` job's artifacts hold your programs' logs and `island-result.json`.
- Ask your chapter 3 and 6 review partner, then the staff.

🥭 No mango gets left behind.
