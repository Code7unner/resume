#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: $0 <profession-slug> <application-slug> [description.md]" >&2
}

if [[ $# -lt 2 || $# -gt 3 ]]; then
  usage
  exit 2
fi

PROFESSION="$1"
APPLICATION="$2"
DESCRIPTION="${3:-}"
SLUG_PATTERN='^[a-z0-9]+(-[a-z0-9]+)*$'
for slug in "${PROFESSION}" "${APPLICATION}"; do
  if [[ ! "${slug}" =~ ${SLUG_PATTERN} ]]; then
    echo "Slugs must use lowercase letters, digits, and single hyphens: ${slug}" >&2
    exit 2
  fi
done

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
PROFILE="${PROJECT_ROOT}/profiles/${PROFESSION}/resume.tex"
TARGET="${PROJECT_ROOT}/applications/${PROFESSION}/${APPLICATION}"
if [[ ! -f "${PROFILE}" ]]; then
  echo "Profile not found: ${PROFILE}" >&2
  exit 1
fi
if [[ -e "${TARGET}" ]]; then
  echo "Application already exists: ${TARGET}" >&2
  exit 1
fi
if [[ -n "${DESCRIPTION}" && ! -s "${DESCRIPTION}" ]]; then
  echo "Description not found or empty: ${DESCRIPTION}" >&2
  exit 1
fi

mkdir -p "${TARGET}"
cp "${PROFILE}" "${TARGET}/resume.tex"
if [[ -n "${DESCRIPTION}" ]]; then
  cp "${DESCRIPTION}" "${TARGET}/description.md"
fi
echo "Created ${TARGET}"

