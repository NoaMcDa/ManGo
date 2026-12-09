# Chapter 7: Launch day

> The vault goes live. From today it's a real service, and the last mango in
> the world depends on it staying up.

## Mission

Package it, harden it and deploy it in the other network. From here it's a
project of the unit like any other.

## Requirements

- [ ] A multi-stage `deploy/Dockerfile` that builds the vault and produces a small image (distroless or `scratch`), under 30 MB.
- [ ] Settings from environment variables only, and `GET /healthz` works inside the container.
- [ ] `golangci-lint` passes with zero issues.
- [ ] A Makefile with `build`, `test`, `lint` and `island`. Already there, keep it working.
- [ ] A green pipeline: lint, `test -race` and the full island run.
- [ ] A final merge request, reviewed and approved by `CODEOWNERS`.

## What the island does

1. Runs chapters 1 to 6 back to back.
2. Runs `golangci-lint` with the staff config.
3. If Docker is available in the job, builds `deploy/Dockerfile` from the repo root, checks the image size, and runs the container with only `VAULT_ADDR=0.0.0.0:8080` set, then calls `/healthz`. Your image must provide a writable `VAULT_DATA_DIR` itself. If Docker isn't available, the island says so, and staff check the Dockerfile in review.

**Pass:** everything green, plus an approved review. This is the one manual step
of the course.

## Why Go

One static binary inside a tiny image. Go makes deployment simple.

## Hints

<details><summary>Hint 1: a static binary</summary>

`CGO_ENABLED=0 go build` produces a binary that runs in `scratch`. Remember
that the build stage must use `vendor/`, because there's no network.
</details>

<details><summary>Hint 2: what reviewers look at</summary>

Clear package boundaries, errors that say what failed, tests that would catch a
regression, and no surprises in shutdown.
</details>
