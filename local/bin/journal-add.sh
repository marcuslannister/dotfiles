#!/bin/zsh

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Journal Add
# @raycast.mode silent
# @raycast.packageName Emacs

# Optional parameters:
# @raycast.icon 📓
# @raycast.argument1 { "type": "text", "placeholder": "Note" }

# Documentation:
# @raycast.description Add a timed heading with the note to today's Denote journal in Emacs.
# Run it from a Tinycast command.  nix-config links it into ~/.local/bin.

text=${1//\\/\\\\}   # escape backslashes for the Lisp string
text=${text//\"/\\\"} # escape double quotes
# Full path: launchers run scripts without the login PATH.
/opt/homebrew/bin/emacsclient -e "(my/denote-journal-add \"$text\")" >/dev/null &&
  echo "Added to journal"
