#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
SANDBOX="$(mktemp -d "${TMPDIR:-/tmp}/resume-safety-test.XXXXXX")"
cleanup() {
  case "${SANDBOX}" in
    "${TMPDIR:-/tmp}"/resume-safety-test.*)
      rm -rf "${SANDBOX}"
      ;;
    *)
      echo "Refusing to clean unexpected test path: ${SANDBOX}" >&2
      ;;
  esac
}
trap cleanup EXIT

expect_failure() {
  if "$@" >/dev/null 2>&1; then
    echo "Expected command to fail: $*" >&2
    exit 1
  fi
}

ASSET_ROOT="${SANDBOX}/asset-check"
mkdir -p "${ASSET_ROOT}/scripts" "${ASSET_ROOT}/docs"
cp "${PROJECT_ROOT}/scripts/check-guide-assets.sh" "${ASSET_ROOT}/scripts/"
cp -R "${PROJECT_ROOT}/docs/resume-guide" "${ASSET_ROOT}/docs/resume-guide"
perl -pi -e \
  's#assets/05-experience-example-01[.]png#assets/03-experience-structure-example-01.png#' \
  "${ASSET_ROOT}/docs/resume-guide/05-experience.md"
expect_failure "${ASSET_ROOT}/scripts/check-guide-assets.sh"

PRIVACY_ROOT="${SANDBOX}/privacy-check"
mkdir -p "${PRIVACY_ROOT}/scripts" "${PRIVACY_ROOT}/templates"
cp "${PROJECT_ROOT}/scripts/privacy-scan.sh" "${PRIVACY_ROOT}/scripts/"
cp "${PROJECT_ROOT}/templates/resume.docx" "${PRIVACY_ROOT}/templates/"
printf '\0%s\0' 'ksu''helpme' >"${PRIVACY_ROOT}/public-metadata.bin"
expect_failure "${PRIVACY_ROOT}/scripts/privacy-scan.sh"

echo "Safety checker regression tests passed"

