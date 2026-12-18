#!/usr/bin/env bash
# Cumulative commits per day: date;all;people;bots
set -euo pipefail
dir=$(cd "$(dirname "$0")" && pwd)

# The pattern travels through the environment because awk -v would eat its backslashes.
git --git-dir="${1:?usage: $0 <git-dir>}" -c mailmap.file="$dir/mailmap" \
    log --use-mailmap --format='%cs%x09%aN' |
  sort |
  BOTS=$(paste -sd'|' "$dir/bots.txt") awk -F'\t' '
    function flush() { if (day != "") printf "%s;%d;%d;%d\n", day, people + bots, people, bots }
    $1 != day { flush(); day = $1 }
    { if (tolower($2) ~ ENVIRON["BOTS"]) bots++; else people++ }
    END { flush() }'
