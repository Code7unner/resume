#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
OUTPUT_DIR="$(mktemp -d "${TMPDIR:-/tmp}/resume-profile-test.XXXXXX")"
cleanup() {
  case "${OUTPUT_DIR}" in
    "${TMPDIR:-/tmp}"/resume-profile-test.*)
      rm -rf "${OUTPUT_DIR}"
      ;;
    *)
      echo "Refusing to clean unexpected test path: ${OUTPUT_DIR}" >&2
      ;;
  esac
}
trap cleanup EXIT

for profession in developer designer cpo; do
  source="${PROJECT_ROOT}/profiles/${profession}/resume.tex"
  output="${OUTPUT_DIR}/${profession}.pdf"
  log="$(mktemp "${TMPDIR:-/tmp}/resume-profile.XXXXXX")"
  if ! "${PROJECT_ROOT}/scripts/generate-resume-pdf.sh" "${source}" "${output}" >"${log}" 2>&1; then
    echo "Failed to compile ${profession} profile:" >&2
    cat "${log}" >&2
    exit 1
  fi
  if rg -n 'Overfull \\hbox|LaTeX Error|Undefined control sequence' "${log}"; then
    echo "LaTeX quality failure in ${profession}" >&2
    exit 1
  fi
  pages="$(pdfinfo "${output}" | awk '/^Pages:/ {print $2}')"
  if [[ "${pages}" -lt 1 || "${pages}" -gt 2 ]]; then
    echo "${profession} profile has ${pages} pages" >&2
    exit 1
  fi
  text="$(mktemp "${TMPDIR:-/tmp}/resume-profile-text.XXXXXX")"
  pdftotext -layout "${output}" "${text}"
  if [[ "$(wc -c <"${text}" | tr -d ' ')" -lt 500 ]]; then
    echo "${profession} profile has too little extractable text" >&2
    exit 1
  fi
  if rg -n -i 'TODO|TBD|Your Name|Month 20XX|fontawesome5|\\fa[A-Za-z]+' "${source}" \
    || rg -n '\bX years\b' "${source}"; then
    echo "${profession} profile contains placeholders or icon fonts" >&2
    exit 1
  fi
  rm -f "${log}" "${text}"
done

echo "Starter profile compilation tests passed"
