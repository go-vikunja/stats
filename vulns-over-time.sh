#!/usr/bin/env bash
# Cumulative vulnerabilities by the release that fixed them and the release
# that introduced them: date;fixed;introduced
#
# Only advisories that name a first affected version count as introduced.
set -euo pipefail

advisories=${1:?usage: $0 <advisories.jsonl> <git-dir>}
git_dir=${2:?usage: $0 <advisories.jsonl> <git-dir>}

git --git-dir="$git_dir" for-each-ref refs/tags --sort=creatordate \
    --format='%(refname:short) %(creatordate:short)' |
  jq -rRn --slurpfile advisories "$advisories" --arg today "$(date +%F)" '
    # "v0.13" and "0.13.0" name the same release
    def norm:
      ltrimstr("v") | split("-")
      | ((.[0] // "") | split(".") | . + ["0", "0"] | .[0:3] | join(".")) + (.[1:] | map("-" + .) | join(""));

    [inputs | split(" ") | {version: (.[0] | norm), date: .[1]}] as $releases
    | ($releases | map({key: .version, value: .date}) | from_entries) as $released

    | def introduced:
        [ splits(",") | gsub("^\\s+|\\s+$"; "")
          | capture("^(?<op>>=|>|=)?\\s*v?(?<v>[0-9][0-9A-Za-z.-]*)$")
          | $released[.v | norm] as $date
          | if .op == ">" then first($releases[] | select(.date > $date) | .date) else $date end
          | select(. != null)
        ] | min;

    [ $advisories[] | select(.withdrawn_at == null)
      | {
          fixed: (([.vulnerabilities[] | $released[.patched_versions // "" | norm] | select(. != null)] | min) // .published_at[0:10]),
          introduced: ([.vulnerabilities[] | .vulnerable_version_range // "" | introduced | select(. != null)] | min)
        }
    ] as $vulns

    | ($vulns | map(.fixed, .introduced) + [$today] | map(select(. != null)) | unique)[] as $date
    | [ $date,
        ($vulns | map(select(.fixed <= $date)) | length),
        ($vulns | map(select(.introduced != null and .introduced <= $date)) | length)
      ] | join(";")'
