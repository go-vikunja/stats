#!/usr/bin/env bash
# Merged pull requests per month: month;all;people;other bots;dependency bots
set -euo pipefail

jq -rs '
  def kind:
    if .author | test("^(renovate|dependabot)\\[bot\\]$") then "dependencies"
    elif .bot then "bots"
    else "people" end;
  def count($k): map(select(kind == $k)) | length;

  group_by(.merged_at[0:7])[]
  | [.[0].merged_at[0:7] + "-01", length, count("people"), count("bots"), count("dependencies")]
  | join(";")' "${1:?usage: $0 <prs.jsonl>}"
