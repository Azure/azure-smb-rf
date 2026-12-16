#!/usr/bin/env bash
set -euo pipefail

for attempt in 1 2 3; do
  if report=$(npm audit --package-lock-only --audit-level=low --json "$@"); then
    jq -e '.metadata.vulnerabilities | objects' <<< "$report"
    exit 0
  else
    status=$?
  fi

  if (( attempt == 3 )) || ! jq -e '.statusCode == 429' <<< "$report" > /dev/null; then
    printf '%s\n' "$report" >&2
    exit "$status"
  fi

  delay=$((15 * attempt))
  printf 'npm audit was rate limited; retrying in %s seconds.\n' "$delay" >&2
  sleep "$delay"
done
