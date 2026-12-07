#!/usr/bin/env bash
# Run local/bin/toggle-noise.sh with a stub `play`, so it makes no sound.  macOS only: the
# watcher is real, but listens for test notification names, so the test never fakes a lock.
# The stubs expand $TEST_DIR when they run, not here:
# shellcheck disable=SC2016
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
test_dir="$(mktemp -d "${TMPDIR:-/tmp}/toggle-noise-test.XXXXXX")"
lock_event="test.toggle-noise.$$.lock"
saver_event="test.toggle-noise.$$.saver"
bystander=""

cleanup() {
  local pid
  for pid in $bystander $(cat "$test_dir/pids" 2>/dev/null); do
    kill "$pid" 2>/dev/null || true
  done
  # A stub that ignores SIGTERM needs SIGKILL. Only the last player can still run, so no old PID is hit.
  [[ ! -s "$test_dir/pids" ]] || kill -9 "$(tail -n 1 "$test_dir/pids")" 2>/dev/null || true
  rm -r -- "$test_dir"
}
trap cleanup EXIT

stub() {
  printf '#!/bin/sh\n%s\n' "$2" > "$test_dir/$1"
  chmod +x "$test_dir/$1"
}

fail() {
  printf '%s\n' "$1" >&2
  exit 1
}

script="$test_dir/toggle-noise.sh"
sed -e "s/com\.apple\.screenIsLocked/$lock_event/" \
  -e "s/com\.apple\.screensaver\.didstart/$saver_event/" \
  "$repo_root/local/bin/toggle-noise.sh" > "$script"
grep -q "$lock_event" "$script" || fail "the script does not watch for screen lock"
grep -q "$saver_event" "$script" || fail "the script does not watch for the screen saver"
grep -q NSWorkspaceWillSleepNotification "$script" || fail "the script does not watch for sleep"

toggle() {
  HOME="$test_dir" TEST_DIR="$test_dir" PATH="$test_dir:/usr/bin:/bin" /bin/bash "$script"
}

starts() { wc -l < "$test_dir/pids" | tr -d ' '; }
last_player() { tail -n 1 "$test_dir/pids"; }
player_runs() { kill -0 "$(last_player)" 2>/dev/null; }
player_ended() { ! player_runs; }

# Wait up to 5 seconds for a command to succeed.
wait_for() {
  for _ in {1..50}; do
    "$@" && return 0
    sleep 0.1
  done
  return 1
}

post_and_check() {
  /usr/bin/osascript -l JavaScript -e "ObjC.import('Foundation'); \$.NSDistributedNotificationCenter.defaultCenter.postNotificationNameObject('$1', \$())" > /dev/null
  player_ended
}

code=0
message="$(toggle 2>&1)" || code=$?
[[ "$code" == 127 && "$message" == *"install sox"* ]] ||
  fail "expected exit 127 without play, got $code: $message"

stub play 'echo $$ >> "$TEST_DIR/pids"; exec /bin/sleep 60'

# A process with the same words, named by a stale PID file, is not ours.
(exec -a "play -n synth" /bin/sleep 60) &
bystander=$!
printf '%s\n%s\n' "$bystander" "Thu Jan  1 00:00:00 1970" > "$test_dir/Library/Caches/toggle-noise/player"
toggle || fail "expected a start"
player_runs || fail "expected the player to keep running"
kill -0 "$bystander" 2>/dev/null || fail "the start signaled an unrelated process"

toggle || fail "expected a stop"
wait_for player_ended || fail "expected the second call to stop the player"
kill -0 "$bystander" 2>/dev/null || fail "the stop signaled an unrelated process"

before="$(starts)"
toggle &
first=$!
toggle &
second=$!
wait "$first" || fail "first simultaneous call failed"
wait "$second" || fail "second simultaneous call failed"
[[ "$(starts)" == "$((before + 1))" ]] || fail "two simultaneous calls must start one player"
wait_for player_ended || fail "two simultaneous calls must leave no player"

for event in "$lock_event" "$saver_event"; do
  toggle || fail "expected a start before $event"
  before="$(starts)"
  player_runs || fail "expected the player to run before $event"
  wait_for post_and_check "$event" || fail "expected $event to stop the player"
  grep -q "stopped by $event" "$test_dir/Library/Caches/toggle-noise/watcher.log" ||
    fail "expected watcher.log to name $event"
  sleep 1.5
  [[ "$(starts)" == "$before" ]] || fail "the noise started again after $event"
done
# A stop by the toggle writes nothing, so the log holds the two events above and no more.
lines="$(wc -l < "$test_dir/Library/Caches/toggle-noise/watcher.log" | tr -d ' ')"
[[ "$lines" == 2 ]] || fail "expected 2 lines in watcher.log, got $lines"

# A stalled `play` ignores SIGTERM, and the stop must still end it.
stub play 'trap "" TERM; echo $$ >> "$TEST_DIR/pids"; exec /bin/sleep 60'
toggle || fail "expected a start of a player that ignores SIGTERM"
player_runs || fail "expected the player that ignores SIGTERM to run"
toggle || fail "expected a stop of a player that ignores SIGTERM"
wait_for player_ended || fail "the stop must end a player that ignores SIGTERM"
# The event path must end a stalled player too, and it adds one line to watcher.log.
toggle || fail "expected a start of a player that ignores SIGTERM before an event"
player_runs || fail "expected the player that ignores SIGTERM to run before an event"
wait_for post_and_check "$lock_event" || fail "an event must end a player that ignores SIGTERM"
lines="$(wc -l < "$test_dir/Library/Caches/toggle-noise/watcher.log" | tr -d ' ')"
[[ "$lines" == 3 ]] || fail "expected 3 lines in watcher.log, got $lines"
stub play 'echo $$ >> "$TEST_DIR/pids"; exec /bin/sleep 60'

stub osascript 'sleep 0.3; echo "watcher broke" >&2; exit 1'
before="$(starts)"
code=0
message="$(toggle 2>&1)" || code=$?
[[ "$code" == 1 && "$message" == *"watcher broke"* ]] ||
  fail "expected a watcher error to be reported, got $code: $message"
[[ "$(starts)" == "$((before + 1))" ]] || fail "expected a player before the watcher error"
wait_for player_ended || fail "a watcher error must stop the player"
rm -- "$test_dir/osascript"

stub play 'exit 1'
code=0
message="$(toggle 2>&1)" || code=$?
[[ "$code" == 1 && "$message" == *"did not start"* ]] ||
  fail "expected a failed play to be reported, got $code: $message"

echo "toggle-noise: ok"
