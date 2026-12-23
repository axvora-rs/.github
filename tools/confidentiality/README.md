# Publication confidentiality checker

Canonical implementation (Rust):

```sh
cargo run --offline --quiet --manifest-path <ecosystem>/tools/axvora-eng/Cargo.toml -- \
  --root . confidentiality check [--staged]
cargo run ... -- confidentiality check --self-test
cargo run ... -- confidentiality install-hooks
```

This directory ships a POSIX shell fallback `check_publication.sh` with the same
allowlist semantics so product-repo pre-commit hooks do not require Python or a
prebuilt binary. Prefer `axvora-eng` when available.

## Synthetic control regression

Allowlist-only canaries:

```sh
cargo run --offline --quiet --manifest-path <ecosystem>/tools/axvora-eng/Cargo.toml -- \
  confidentiality check --self-test
```

Full org-github controls (allowlist + Gitleaks synthetic canaries; requires
`gitleaks` on PATH):

```sh
./tools/confidentiality/test_controls.sh
```
