# AXVORA CI/CD Architecture

## Goals
- Fast PR feedback (<5 min warm-cache target for library repos) with deterministic, secure checks.
- Centralized, versioned, native GitHub Actions logic in `axvora-rs/.github`.
- Repo workflows stay small declarative callers; repo-specific needs remain local.
- Secure-by-default supply chain: least privilege, SHA-pinned actions, OIDC publish, no untrusted code in privileged contexts.

## Layout (platform repo: `axvora-rs/.github`)
- `.github/workflows/rust-ci.yml` - reusable Rust validation (fmt, audit, deny, check, clippy, test/nextest, doctest, docs, feature matrix, MSRV, package/semver).
- `.github/workflows/rust-release-readiness.yml` - reusable package dry-run/readiness.
- `.github/workflows/rust-publish.yml` - reusable Trusted Publishing (OIDC) with verify + package-check + publish gates.
- `.github/workflows/workflow-lint.yml` - actionlint for this repo.
- `actions/setup-rust/action.yml` - composite: dtolnay/rust-toolchain + Swatinem/rust-cache.

## Consumer pattern (per repo)
```yaml
jobs:
  ci:
    uses: axvora-rs/.github/.github/workflows/rust-ci.yml@<pinned-sha> # v1
    with:
      msrv: '1.94.0'
      all-features: true
      feature-matrix: '["cargo check -p axvora-storage --features s3"]'
```
Pin to immutable SHA (tag comment). Bump via Dependabot/Renovate.

## Validation strategy
- **PR/push:** fmt, clippy, check (locked), tests, doctests, docs, cargo-deny (licenses+advisories), cargo-audit, relevant feature combos, MSRV check. Concurrency cancels superseded runs.
- **main/master:** same + optional broader matrix/coverage (repo opt-in).
- **Scheduled (opt-in):** extended advisories/MSRV/cross-platform; mutation/fuzz only where value proven.
- **Release/publish:** verify + metadata + semver-checks + `cargo publish --dry-run` before OIDC token; publish only on allowed branch, `environment: crates-io`, `id-token: write` scoped to publish job.

## Security
- Workflow/job `permissions: contents: read` by default; `id-token: write` only publish job.
- `persist-credentials: false` on checkout.
- All third-party actions pinned to full SHA; version in comment.
- No scripts from PR-controlled data; no `pull_request_target` for untrusted build.
- Secrets never logged; tokens masked.
- cargo-deny bans unknown registries/git; advisories checked.
- Trusted Publishing (OIDC) only; no long-lived crates.io token.

## Caching
- `Swatinem/rust-cache` keyed by toolchain + OS + job key; save only on default branch.
- Prebuilt tools via `taiki-e/install-action` (no `cargo install` compile on hot path).

## Cross-repo integration
- `integration` repo keeps custom workflow (services/real providers) but uses shared setup/action conventions, SHA pins, cache, prebuilt tools, locked builds, and immutable dependency refs for snapshots.
- Dependency graph drives release order (foundation -> data/identity/crypto/storage/messaging/runtime/enterprise/ai -> axvora -> integration).

## Release order (derived from Cargo manifests)
1. foundation (axvora-core)
2. identity, data, crypto (parallel after foundation where independent)
3. messaging, storage, runtime, enterprise, ai (per manifest deps)
4. axvora
5. integration (non-published test fixtures)

## Governance (recommended)
- Required checks: `validate` (or repo-specific job name kept stable) + workflow-lint.
- Rulesets protect main/master; require PR + status checks; disallow force-push.
- CODEOWNERS for `.github/workflows` and release files.
- Dependabot for github-actions + cargo.
