# Operation ManGO Makefile.
#
# The island (grader) only relies on one target: `make build` must produce
# bin/agent and bin/vault. Everything else here is for you. Change it freely.

MANGO_CI_IMAGE ?= mango-ci:1.0
# Inside the CI image this points at the staff lint config.
# Locally it falls back to the copy in this repo.
MANGO_LINT_CONFIG ?= .golangci.yml
CH ?= $(shell cat .mango-chapter)

.PHONY: build test lint island clean

build:
	go build -o bin/agent ./cmd/agent
	go build -o bin/vault ./cmd/vault

test:
	go test -race ./...

lint:
	@out="$$(gofmt -l $$(go list -f '{{.Dir}}' ./...))"; \
		if [ -n "$$out" ]; then echo "$$out"; echo "run: gofmt -w on the files above"; exit 1; fi
	go vet ./...
	golangci-lint run --config $(MANGO_LINT_CONFIG) ./...

# Runs the same island check as CI, for chapter CH, inside the CI image.
# Example: make island CH=3
island:
	docker run --rm --network none -v "$(CURDIR)":/src -w /src $(MANGO_CI_IMAGE) \
		island run --repo /src --chapter $(CH) --out island-out

clean:
	rm -rf bin island-out
