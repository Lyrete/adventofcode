#!/usr/bin/env bash
set -euo pipefail

read -r -p "Day: " day
if [[ ! "$day" =~ ^[0-9]+$ ]]; then
  printf 'Day must be a non-negative integer\n' >&2
  exit 1
fi

out="lib/days/${day}.ex"
data_file="data/${day}.txt"

for f in "$out" "$data_file"; do
    if [[ -e "$out" || -L "$out" ]]; then
      printf 'File already exists: %s\n' "$out" >&2
      exit 1
    fi
done

# Write .ex file and empty input file
mkdir -p data
sed "s/@day 0/@day $day/" template.ex | sed "s/Day0/Day$day/" > "$out"
: > "$data_file"
