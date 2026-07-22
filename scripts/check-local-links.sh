#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
FAILURES=0

while IFS=: read -r source target; do
  case "${target}" in
    http://*|https://*|mailto:*|\#*)
      continue
      ;;
  esac
  target="${target%%#*}"
  [[ -z "${target}" ]] && continue
  source_dir="$(dirname "${source}")"
  if [[ ! -e "${source_dir}/${target}" ]]; then
    echo "Broken local link in ${source#${PROJECT_ROOT}/}: ${target}" >&2
    FAILURES=$((FAILURES + 1))
  fi
done < <(
  rg -o --no-heading '\[[^]]+\]\([^)]+\)' "${PROJECT_ROOT}" \
    --glob '*.md' \
    --glob '!outputs/**' \
    --glob '!applications/**' |
  sed -E 's#^([^:]+):\[[^]]+\]\(([^)]+)\)$#\1:\2#'
)

if [[ "${FAILURES}" -ne 0 ]]; then
  exit 1
fi
echo "Local Markdown links passed"

