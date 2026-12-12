#!/bin/zsh
set -eu
cd "${0:A:h}"
exec "./Play Mochi.command" --editor "res://hill.tscn" "$@"
