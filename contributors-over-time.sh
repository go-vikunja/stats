#!/usr/bin/env bash
# Cumulative unique human commit authors, by the day of their first commit: date;contributors
set -euo pipefail
dir=$(cd "$(dirname "$0")" && pwd)

# The pattern travels through the environment because awk -v would eat its backslashes.
git --git-dir="${1:?usage: $0 <git-dir>}" -c mailmap.file="$dir/mailmap" \
    log --use-mailmap --format='%cs%x09%aN' |
  sort |
  BOTS=$(paste -sd'|' "$dir/bots.txt") awk -F'\t' -v today="$(date +%F)" '
    function flush() { if (day != "" && total != printed) { printf "%s;%d\n", day, total; printed = total } }
    $1 != day { flush(); day = $1 }
    { name = tolower($2); if (name !~ ENVIRON["BOTS"] && !(name in seen)) { seen[name]; total++ } }
    END { flush(); if (day != today) printf "%s;%d\n", today, total }'
