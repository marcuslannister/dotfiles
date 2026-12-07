#!/bin/bash
# Start or stop pink noise (sox `play`).  Run it from a Tinycast custom command.
# Like macOS Background Sounds, the noise stops on screen lock, screen saver, and sleep,
# and does not start again.
# After a USB drop, sox stays bound to the removed device and plays nothing: press the toggle twice.
state="$HOME/Library/Caches/toggle-noise"
mkdir -p "$state" || exit 1

# One call at a time, so two quick calls act like two calls in sequence.  The lock ends with
# this process; the background commands below close fd 9, so they do not keep it.
exec 9> "$state/lock"
lockf -s -t 5 9 || { echo "toggle-noise: cannot lock $state/lock" >&2; exit 1; }

# A PID can be reused, so a process is our player only if its start time also matches.
started() { LC_ALL=C TZ=UTC ps -o lstart= -p "$1" 2> /dev/null; }
is_player() { [ -n "$2" ] && [ "$(started "$1")" = "$2" ]; }
# A stalled `play` (for example after its device is removed) ignores SIGTERM: after 2 s, use SIGKILL.
stop() {
    kill "$1" 2> /dev/null
    for _ in {1..10}; do is_player "$1" "$2" || return 0; sleep 0.2; done
    is_player "$1" "$2" && kill -9 "$1" 2> /dev/null
}

if { read -r player && IFS= read -r born; } 2> /dev/null < "$state/player" && is_player "$player" "$born"; then
    stop "$player" "$born"
    rm -f "$state/player"
    exit
fi

command -v play > /dev/null || { echo "play not found: install sox" >&2; exit 127; }
nohup play -n synth pinknoise lowpass 1500 vol 0.25 > /dev/null 2>&1 9>&- &
player=$!
born="$(started "$player")"
printf '%s\n%s\n' "$player" "$born" > "$state/player"

# The watcher returns on a stop event, when `play` ends, or when it fails.  `play` is stopped
# in each case, so the noise never plays unwatched.  watcher.log gets one line for each event
# that stops the noise; watcher.err holds the errors of the last start.
(
    trap '' HUP
    osascript -l JavaScript - "$player" >> "$state/watcher.log"
    is_player "$player" "$born" && stop "$player" "$born"
) > "$state/watcher.err" 2>&1 9>&- << 'EOF' &
ObjC.import('AppKit')
ObjC.bindFunction('kill', ['int', ['int', 'int']])
function run(argv) {
    let event = null
    ObjC.registerSubclass({ name: 'StopEvent', methods: { 'hit:': { types: ['void', ['id']], implementation: (note) => { event = note.name.js } } } })
    const observer = $.StopEvent.new
    for (const name of ['com.apple.screenIsLocked', 'com.apple.screensaver.didstart'])
        $.NSDistributedNotificationCenter.defaultCenter.addObserverSelectorNameObjectSuspensionBehavior(
            observer, 'hit:', name, $(), $.NSNotificationSuspensionBehaviorDeliverImmediately)
    $.NSWorkspace.sharedWorkspace.notificationCenter.addObserverSelectorNameObject(
        observer, 'hit:', $.NSWorkspaceWillSleepNotification, $())
    while (!event && $.kill(Number(argv[0]), 0) === 0)
        $.NSRunLoop.currentRunLoop.runUntilDate($.NSDate.dateWithTimeIntervalSinceNow(1))
    if (event) return `${new Date().toISOString()} stopped by ${event}`
}
EOF

# A bad audio device or a watcher error shows in about a second: report it to the caller.
sleep 1
if ! is_player "$player" "$born"; then
    rm -f "$state/player"
    echo "toggle-noise: the noise did not start" >&2
    cat "$state/watcher.err" >&2
    exit 1
fi
