#!/usr/bin/env bash
# Run local/bin/toggle-noise.sh against stub commands, so it makes no sound.
# The stubs expand $TEST_DIR when they run, not here:
# shellcheck disable=SC2016
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
test_dir="$(mktemp -d "${TMPDIR:-/tmp}/toggle-noise-test.XXXXXX")"
trap 'rm -r -- "$test_dir"' EXIT

stub() {
  printf '#!/bin/sh\n%s\n' "$2" > "$test_dir/$1"
  chmod +x "$test_dir/$1"
}

# PATH holds only the stubs and nohup, so a real `play` is never found.
toggle() {
  TEST_DIR="$test_dir" PATH="$test_dir" /bin/bash "$repo_root/local/bin/toggle-noise.sh"
}

fail() {
  printf '%s\n' "$1" >&2
  exit 1
}

ln -s "$(command -v nohup)" "$test_dir/nohup"
stub pgrep '[ -e "$TEST_DIR/running" ]'
stub pkill 'echo "pkill $*" >> "$TEST_DIR/log"'

code=0
message="$(toggle 2>&1)" || code=$?
[[ "$code" == 127 && "$message" == *"install sox"* ]] ||
  fail "expected exit 127 without play, got $code: $message"

stub play 'echo "play $*" >> "$TEST_DIR/log"'
toggle
for _ in {1..20}; do
  [[ -s "$test_dir/log" ]] && break
  sleep 0.1
done
[[ "$(cat "$test_dir/log")" == "play -n synth pinknoise lowpass 1500 vol 0.25" ]] ||
  fail "expected a stopped toggle to start play"

: > "$test_dir/log"
: > "$test_dir/running"
toggle
[[ "$(cat "$test_dir/log")" == "pkill -f play -n synth" ]] ||
  fail "expected a running toggle to stop play"

echo "toggle-noise: ok"
