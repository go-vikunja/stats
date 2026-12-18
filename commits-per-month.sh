#!/usr/bin/env bash
# Commits per month: month;all;people;bots
set -euo pipefail
dir=$(cd "$(dirname "$0")" && pwd)

git --git-dir="${1:?usage: $0 <git-dir>}" -c mailmap.file="$dir/mailmap" \
    log --use-mailmap --format='%cs%x09%aN' |
  jq -rRn --arg bots "$(paste -sd'|' "$dir/bots.txt")" '
    reduce (inputs | split("\t")) as [$date, $author] ({};
      .[$date[0:7] + "-01"][if $author | ascii_downcase | test($bots) then "bots" else "people" end] += 1)
    | to_entries | sort_by(.key)[]
    | [.key, .value.people + .value.bots, .value.people // 0, .value.bots // 0]
    | join(";")'
