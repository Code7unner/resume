#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
SOURCE_BRAND='ksu''helpme'
SOURCE_TITLE='resume guide by ''ksu'
PERSON='cher''badzhi'
HANDLE='code7''unner'
LEGACY_COMPANIES='coin''base|phan''tom|offchain ''labs|defuse ''labs|ar''kis|bcb ''group|shelter''zoom|vectra[.]''dev'
PATTERN="${SOURCE_BRAND}|${SOURCE_TITLE}|${PERSON}|${HANDLE}|${LEGACY_COMPANIES}"

if rg -a -n -i "${PATTERN}" "${PROJECT_ROOT}" \
  --glob '!outputs/**' \
  --glob '!applications/**' \
  --glob '!.git/**'; then
  echo "Privacy or legacy-brand scan failed." >&2
  exit 1
fi

OLD_GUIDE='resume-guide-by-''ksu'
OLD_PROFILE='positions/''developer'
OLD_TEMPLATE='CV_''Your name'
if rg -a -n "${OLD_GUIDE}|${OLD_PROFILE}|${OLD_TEMPLATE}" "${PROJECT_ROOT}" \
  --glob '!outputs/**' \
  --glob '!applications/**' \
  --glob '!.git/**'; then
  echo "Stale repository path scan failed." >&2
  exit 1
fi

for document in "${PROJECT_ROOT}"/templates/*.docx; do
  [[ -e "${document}" ]] || continue
  if unzip -p "${document}" | rg -a -n -i "${PATTERN}|${OLD_GUIDE}|${OLD_PROFILE}|${OLD_TEMPLATE}"; then
    echo "Privacy or stale-path scan failed inside: ${document}" >&2
    exit 1
  fi
done

echo "Privacy and stale-path scan passed"
