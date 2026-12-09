# The contract

The island tests your programs **from the outside only**. It builds them, runs
them, talks to them over HTTP, sends them signals, and looks at the vault's data
folder. It never reads your code, imports your packages or calls your functions.

This file is **everything** the island relies on. Anything not listed here is
your choice. Each row says from which chapter it applies; before that chapter
the island doesn't check it.

## 1. Build

| Rule | Details |
| --- | --- |
| `make build` | Must produce two executables: `bin/agent` and `bin/vault`. |
| No network | The build runs offline. Only the standard library and `vendor/`. |
| Race detector | The island sets `GOFLAGS="-race -mod=vendor"` (not in chapter 4). Go applies it to every `go build`, so you don't need a special target. |

You can move `cmd/` anywhere and rewrite the Makefile, as long as `make build`
still produces those two files.

## 2. Vault settings

Environment variables. No flags or config files are required.

| Variable | From ch. | Meaning |
| --- | --- | --- |
| `VAULT_ADDR` | 1 | Address to listen on, for example `127.0.0.1:18080`. |
| `VAULT_DATA_DIR` | 1 | Folder for everything the vault keeps. Must survive a restart. Keep nothing important elsewhere. |
| `VAULT_QUOTA_BYTES` | 2 | Maximum total bytes stored. An upload that would exceed it gets `507`. Unset means no limit. |
| `VAULT_HMAC_KEY` | 5 | When set, every upload must carry a valid signature. |

## 3. Agent settings

| Variable | From ch. | Meaning |
| --- | --- | --- |
| `AGENT_WATCH_DIR` | 1 | Folder to watch. Flat: files only, no subfolders. |
| `AGENT_VAULT_URL` | 1 | Base URL of the vault, for example `http://127.0.0.1:18081`. During chaos chapters it points at the island's proxy, not at your vault. |
| `AGENT_WORKERS` | 3 | Maximum number of uploads in flight at the same time. |
| `AGENT_STATE_DIR` | 6 | A folder you may use for your own state (a queue, for example). Kept across restarts. |
| `AGENT_HMAC_KEY` | 5 | Same secret as the vault's, used to sign uploads. |

## 4. Vault HTTP API

| Request | Meaning |
| --- | --- |
| `PUT /files/{name}` | Store the body under `{name}`. Uploading the same name again replaces the content. |
| `GET /files/{name}` | Return the stored content exactly, or `404`. The island uses this to compare. |
| `GET /healthz` | `200` when the vault is ready. The island waits for it after each start. |

Headers on `PUT`:

| Header | From ch. | Value |
| --- | --- | --- |
| `X-Content-SHA256` | 2 | Lowercase hex SHA-256 of the full body. |
| `X-Signature` | 5 | Lowercase hex HMAC-SHA256 of the `X-Content-SHA256` value, keyed with the HMAC key. |

Status codes:

| Code | When |
| --- | --- |
| any `2xx` | Stored. |
| `401` | Signature missing or wrong, while `VAULT_HMAC_KEY` is set. Nothing stored. |
| `422` | Body doesn't match `X-Content-SHA256`. Nothing stored. |
| `507` | Storing it would exceed `VAULT_QUOTA_BYTES`. Nothing stored. |

You may add your own endpoints, for example for resumable uploads in chapter 4.
When the island counts "uploads per file", it counts complete
`PUT /files/{name}` requests without a `Content-Range` header.

## 5. Process behaviour

| Rule | From ch. | Details |
| --- | --- | --- |
| Existing files | 1 | When the agent starts, files already in the folder are sent too. |
| SIGTERM | 1 | Both programs exit with code `0` within 10 seconds. |
| No lost files | 6 | A file the agent has seen is eventually in the vault, even across agent restarts. |
| Crash safety | 6 | After the vault is killed (`SIGKILL`) and restarted, `GET` never returns half-written content. |
| Logs | 1 | Write whatever you want to stdout and stderr. A line containing `WARNING: DATA RACE` or `panic:` fails the chapter. |

## Example

```bash
VAULT_ADDR=127.0.0.1:18080 VAULT_DATA_DIR=/tmp/vault ./bin/vault &
AGENT_WATCH_DIR=/tmp/orchard AGENT_VAULT_URL=http://127.0.0.1:18080 ./bin/agent &

echo "ripe" > /tmp/orchard/mango-001.txt
curl -s http://127.0.0.1:18080/files/mango-001.txt   # ripe
```
