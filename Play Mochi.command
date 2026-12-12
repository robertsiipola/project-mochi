#!/bin/zsh
set -eu
cd "${0:A:h}"
engine="$PWD/.tools/Godot.app/Contents/MacOS/Godot"
if [[ ! -x "$engine" ]]; then
    engine="/Applications/Godot.app/Contents/MacOS/Godot"
fi
if [[ ! -x "$engine" ]]; then
    echo "Install Godot 4.7.2 Standard in Applications. See README.md for help." >&2
    exit 1
fi
exec "$engine" --path "$PWD/game" "$@"
