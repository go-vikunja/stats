#!/usr/bin/env bash
# Commits per week, dated by the week's Monday (UTC): date;all;people;bots
set -euo pipefail
dir=$(cd "$(dirname "$0")" && pwd)

git --git-dir="${1:?usage: $0 <git-dir>}" -c mailmap.file="$dir/mailmap" \
    log --use-mailmap --format='%ct%x09%aN' |
  jq -rRn --arg bots "$(paste -sd'|' "$dir/bots.txt")" '
    # 1970-01-01 was a Thursday, hence the three days.
    def monday: . - (. + 3 * 86400) % 604800 | strftime("%Y-%m-%d");

    reduce (inputs | split("\t")) as [$time, $author] ({};
      .[$time | tonumber | monday][if $author | ascii_downcase | test($bots) then "bots" else "people" end] += 1)
    | to_entries | sort_by(.key)[]
    | [.key, .value.people + .value.bots, .value.people // 0, .value.bots // 0]
    | join(";")'
