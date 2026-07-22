#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: $0 <profession-slug> [starter-slug]" >&2
}

if [[ $# -lt 1 || $# -gt 2 ]]; then
  usage
  exit 2
fi

PROFESSION="$1"
STARTER="${2:-$1}"
SLUG_PATTERN='^[a-z0-9]+(-[a-z0-9]+)*$'
for slug in "${PROFESSION}" "${STARTER}"; do
  if [[ ! "${slug}" =~ ${SLUG_PATTERN} ]]; then
    echo "Slugs must use lowercase letters, digits, and single hyphens: ${slug}" >&2
    exit 2
  fi
done

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
SOURCE="${PROJECT_ROOT}/profiles/${STARTER}/resume.tex"
TARGET="${PROJECT_ROOT}/profiles/${PROFESSION}"
if [[ ! -f "${SOURCE}" ]]; then
  echo "Starter profile not found: ${SOURCE}" >&2
  exit 1
fi
if [[ -e "${TARGET}" ]]; then
  echo "Profile already exists: ${TARGET}" >&2
  exit 1
fi

mkdir -p "${TARGET}"
cp "${SOURCE}" "${TARGET}/resume.tex"
echo "Created ${TARGET} from starter '${STARTER}'"

