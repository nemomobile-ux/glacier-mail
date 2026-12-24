#!/bin/bash
# Makes a new home folder for the UI test and fills its mail store.
# Usage: prepare-home.sh HOME PREPARE_MAIL
set -e
rm -rf "$1"
mkdir -p "$1/.local/share" "$1/.config" "$1/.cache"
"$2"
