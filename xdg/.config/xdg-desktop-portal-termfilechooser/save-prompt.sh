#!/usr/bin/env bash
# Runs inside the terminal: edit the suggested filename, then pick a folder in yazi.
# $1 = suggested full path, $2 = portal output file
path="$1"
out="$2"
dir="$(dirname "$path")"
name="$(basename "$path")"

printf 'Save to: %s\n' "$dir"
read -r -e -i "$name" -p "Filename: " name || exit 0 # Ctrl+D cancels
[ -z "$name" ] && exit 0

path="$dir/$name"
printf '%s\n' "$path" >"$out.path" # tell the wrapper the final name

# Empty placeholder so yazi can hover it (only if nothing exists there yet)
if [ ! -e "$path" ]; then
    mkdir -p "$dir"
    : >"$path" && : >"$out.created"
fi

exec yazi --chooser-file="$out" --cwd-file="$out.cwd" "$path"
