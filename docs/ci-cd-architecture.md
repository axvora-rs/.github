# AXVORA CI/CD Architecture

## Goals
- Fast PR feedback (<5 min warm-cache target for library repos) with deterministic, secure checks.
- Centralized, versioned, native GitHub Actions logic in `axvora-rs/.github`.
- Repo workflows stay small declarative callers; repo-specific needs remain local.
- Secure-by-default supply chain: least privilege, SHA-pinned actions, OIDC publish, no untrusted code in privileged contexts.

## Layout (platform repo: `axvora-rs/.github`)
- `.github/workflows/rust-ci.yml` - reusable Rust validation (fmt, audit, deny, check, clippy, test/nextest, doctest, docs, feature matrix, MSRV, package/semver).
- `.github/workflows/rust-release-readiness.yml` - reusable package dry-run/readiness.
- `.github/workflows/rust-publish.yml` - reusable Trusted Publishing (OIDC): dry-run + publish; callers compose the `rust-ci` verify job first.
- `.github/workflows/workflow-lint.yml` - actionlint for this repo.

## Consumer pattern (per repo)
```yaml
jobs:
  ci:
    uses: axvora-rs/.github/.github/workflows/rust-ci.yml@<pinned-sha> # v1
    with:
      msrv: '1.94.0'
      check-all-features: true
      clippy-all-features-targets: '--lib'
      test-all-features: true
      doc-all-features: true
      feature-checks: |
        [{"package":"axvora-storage","features":"s3"}]
```
`feature-checks` is a JSON array of `{package, features}` objects. The reusable workflow invokes Cargo directly (without a shell) and passes `--locked` to every feature check. Pin to an immutable SHA (tag comment); bump via Dependabot/Renovate.

## Validation strategy
- **PR/push:** fmt, clippy, check (locked), tests, doctests, docs, cargo-deny (licenses+advisories), cargo-audit, relevant feature combos, MSRV check. Concurrency cancels superseded runs.
- **main/master:** same + optional broader matrix/coverage (repo opt-in).
- **Scheduled (opt-in):** extended advisories/MSRV/cross-platform; mutation/fuzz only where value proven.
- **Release/publish:** only the dedicated `trusted-publish.yml` caller exposes `workflow_dispatch`; ordinary CI, `pull_request`, and merge validation never call it. The caller runs `rust-ci` verify, then `rust-publish` (metadata + `cargo publish --dry-run` before OIDC token); publish only on the allowed default branch, with `id-token: write` scoped to the publish job. No `environment` is set so crates.io Trusted Publishing claims (repository, `workflow_ref` filename, environment) stay unchanged.

## Security
- Workflow/job `permissions: contents: read` by default; `id-token: write` only publish job.
- `persist-credentials: false` on checkout.
- All third-party actions pinned to full SHA; version in comment.
- No scripts from PR-controlled data; no `pull_request_target` for untrusted build.
- Secrets never logged; tokens masked.
- cargo-deny bans unknown registries/git; advisories checked.
- Trusted Publishing (OIDC) only; no long-lived crates.io token.
- crates.io validates the OIDC `workflow_ref` claim. For reusable workflows GitHub reports the *caller* workflow there, so each consumer's caller file must keep the filename registered in crates.io (`trusted-publish.yml`) and must not add an `environment` unless crates.io is configured with one.

## Caching
- `Swatinem/rust-cache` keyed by toolchain + OS + job key; save only on default branch.
- Prebuilt tools via `taiki-e/install-action` (no `cargo install` compile on hot path).

## Cross-repo integration
- `integration` repo keeps custom workflow (services/real providers) but uses shared setup/action conventions, SHA pins, cache, prebuilt tools, locked builds, and immutable dependency refs for snapshots.
- Dependency graph drives release order (foundation -> data/identity/crypto/storage/messaging/runtime/enterprise/ai -> axvora -> integration).

## CI/CD rollout order
1. Platform `.github`
2. foundation
3. identity, data, crypto
4. messaging, storage, runtime, enterprise, ai
5. axvora
6. harness
7. integration

## Governance (recommended)
- Required checks: `validate` (or repo-specific job name kept stable) + workflow-lint.
- Rulesets protect main/master; require PR + status checks; disallow force-push.
- CODEOWNERS for `.github/workflows` and release files.
- Dependabot for github-actions + cargo.
