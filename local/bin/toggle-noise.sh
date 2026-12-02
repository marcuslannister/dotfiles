#!/bin/bash
# Start or stop pink noise (sox `play`).  Run it from a Tinycast custom command.
if pgrep -f "play -n synth" > /dev/null; then
    pkill -f "play -n synth"
else
    # The background start below hides "command not found" and exits 0.
    command -v play > /dev/null || { echo "play not found: install sox" >&2; exit 127; }
    nohup play -n synth pinknoise lowpass 1500 vol 0.25 > /dev/null 2>&1 &
fi
