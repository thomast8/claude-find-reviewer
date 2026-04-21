#!/usr/bin/env bash
# familiarity.sh — compute a candidate's commit familiarity with a PR's changed files.
# Usage: familiarity.sh <login> <file_authors_json>
#   <file_authors_json> is built by gather.sh in PR mode. Schema:
#     { "<file_path>": ["login1", "login2", "login1", ...], ... }
#   Each login appearance = one commit on that file. A login appearing in more
#   than one file's list = touched multiple files.
# Output: {"files_touched": N, "commits": N}
#
# Stays fast because it never makes gh calls — all the work is a single jq pass
# over a small pre-computed JSON blob.

set -uo pipefail

LOGIN="${1:-}"
AUTHORS_JSON="${2:-}"

if [ -z "$LOGIN" ] || [ ! -s "$AUTHORS_JSON" ]; then
  printf '{"files_touched":0,"commits":0}\n'
  exit 0
fi

jq --arg l "$LOGIN" '
  to_entries
  | {
      files_touched: ([.[] | select(.value | any(. == $l))] | length),
      commits: ([.[] | .value[] | select(. == $l)] | length)
    }
' "$AUTHORS_JSON" 2>/dev/null || printf '{"files_touched":0,"commits":0}\n'
