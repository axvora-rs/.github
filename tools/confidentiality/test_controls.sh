#!/usr/bin/env sh
# Exercise publication policy and secret gates with synthetic canaries.
# Prefer `axvora-eng confidentiality check --self-test` for allowlist-only
# regressions; this script also proves the Gitleaks canary rule.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd)
CHECKER="$ROOT/tools/confidentiality/check_publication.sh"
GITLEAKS_CONFIG="$ROOT/security/gitleaks.toml"

die() {
  echo "confidentiality controls FAILED: $*" >&2
  exit 1
}

run_expect() {
  expected=$1
  shift
  set +e
  "$@" >/dev/null 2>&1
  code=$?
  set -e
  if [ "$code" -ne "$expected" ]; then
    die "$* returned $code, expected $expected"
  fi
}

command -v gitleaks >/dev/null 2>&1 || die "gitleaks not found on PATH"
[ -f "$CHECKER" ] || die "missing checker: $CHECKER"
[ -f "$GITLEAKS_CONFIG" ] || die "missing gitleaks config: $GITLEAKS_CONFIG"
[ -x "$CHECKER" ] || chmod +x "$CHECKER"

TMP=$(mktemp -d "${TMPDIR:-/tmp}/axvora-confidentiality.XXXXXX")
trap 'rm -rf "$TMP"' EXIT
REPO=$TMP
git -C "$REPO" init -q
printf '%s\n' '.publication-allowlist' 'safe/**' >"$REPO/.publication-allowlist"
mkdir -p "$REPO/safe"
printf '%s\n' "mode = 'fixture'" >"$REPO/safe/config.toml"
git -C "$REPO" add .
run_expect 0 "$CHECKER" "$REPO" --staged

mkdir -p "$REPO/.harness"
printf '%s\n' '{"synthetic": true}' >"$REPO/.harness/state.json"
git -C "$REPO" add .harness/state.json
run_expect 1 "$CHECKER" "$REPO" --staged
git -C "$REPO" reset -q -- .harness/state.json
rm -f "$REPO/.harness/state.json"

git -C "$REPO" \
  -c user.name='AXVORA Synthetic Test' \
  -c user.email='test@example.invalid' \
  commit -qm fixture

printf '%s\n' 'AXVORA_TEST_SECRET_AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA' >"$REPO/safe/synthetic.txt"
git -C "$REPO" add safe/synthetic.txt
# gitleaks --staged requires cwd inside the target repo.
run_expect 1 sh -c "cd \"$REPO\" && gitleaks git --pre-commit --staged --config \"$GITLEAKS_CONFIG\" --redact --exit-code 1"
git -C "$REPO" reset -q -- safe/synthetic.txt
rm -f "$REPO/safe/synthetic.txt"

printf '%s\n' 'AXVORA_TEST_SECRET_BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB' >"$REPO/safe/synthetic.txt"
git -C "$REPO" add safe/synthetic.txt
git -C "$REPO" \
  -c user.name='AXVORA Synthetic Test' \
  -c user.email='test@example.invalid' \
  commit -qm 'synthetic regression'
run_expect 1 sh -c "cd \"$REPO\" && gitleaks git --config \"$GITLEAKS_CONFIG\" --log-opts 'HEAD~1..HEAD' --redact --exit-code 1"
echo "confidentiality controls passed: allowlist, local state, staged secret, history"
