# Chapter 5: A spy on the team

> Someone on the inside is sending fake mangoes to the vault, and flooding it
> with copies of the same fruit to fill its disk.

## Mission

The vault stores files by content, recognises duplicates, and rejects any file
without a valid signature.

## Requirements

- [ ] Content-addressed storage: identical content is stored once, even under different names. Both names still work with `GET`.
- [ ] An HMAC signature on every upload (`X-Signature`, see `CONTRACT.md`). The vault returns `401` on a missing or wrong signature.
- [ ] Compare signatures in constant time with `hmac.Equal`.
- [ ] Table-driven tests for every validation case.
- [ ] A fuzz test for header parsing (`go test -fuzz`).

## What the island does

1. Sets `VAULT_HMAC_KEY` and `AGENT_HMAC_KEY` to the same secret.
2. Writes 150 unique files, then 200 copies of them under new names.
3. Sends 50 forged uploads straight to your vault, with bad or missing signatures.
4. Measures the size of `VAULT_DATA_DIR`.

**Pass:** all 350 names read back correctly, all 50 forged uploads got `401` and
aren't stored, and the data folder holds at most 110% of the unique content.

## Why Go

The standard library includes cryptography and built-in fuzzing. No external
libraries needed.

## Hints

<details><summary>Hint 1: two maps</summary>

Think of two things: blobs stored by hash, and names pointing to a hash. Where
the name index lives is up to you, as long as it survives a restart.
</details>

<details><summary>Hint 2: computing the signature</summary>

`mac := hmac.New(sha256.New, key); mac.Write([]byte(hashHex)); hex.EncodeToString(mac.Sum(nil))`
</details>

## Read more, offline

```bash
go doc crypto/hmac
go doc testing.F
```
