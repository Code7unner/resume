#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <application-directory>" >&2
  exit 2
fi

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
APPLICATION_DIR="$1"
if [[ "${APPLICATION_DIR}" != /* ]]; then
  APPLICATION_DIR="${PROJECT_ROOT}/${APPLICATION_DIR}"
fi
if [[ ! -d "${APPLICATION_DIR}" ]]; then
  echo "Application directory not found: ${APPLICATION_DIR}" >&2
  exit 1
fi
APPLICATION_DIR="$(cd "${APPLICATION_DIR}" && pwd -P)"
TEX_FILE="${APPLICATION_DIR}/resume.tex"
PDF_FILE="${APPLICATION_DIR}/resume.pdf"

for required in "${TEX_FILE}" "${APPLICATION_DIR}/description.md" "${APPLICATION_DIR}/match-report.md"; do
  if [[ ! -s "${required}" ]]; then
    echo "Required application artifact is missing or empty: ${required}" >&2
    exit 1
  fi
done

if rg -n -i 'TODO|TBD|Your Name|your\.email|example\.com|Month 20XX|Candidate Name' "${TEX_FILE}" \
  || rg -n '\bX years\b' "${TEX_FILE}"; then
  echo "Placeholder content remains in ${TEX_FILE}" >&2
  exit 1
fi
if rg -n 'fontawesome5|\\fa[A-Za-z]+' "${TEX_FILE}"; then
  echo "Icon fonts are not ATS-safe. Use plain linked text." >&2
  exit 1
fi

for command in pdfinfo pdftotext rg; do
  command -v "${command}" >/dev/null 2>&1 || {
    echo "Required command is not installed: ${command}" >&2
    exit 1
  }
done

BUILD_LOG="$(mktemp "${TMPDIR:-/tmp}/resume-validation.XXXXXX")"
TEXT_OUTPUT="$(mktemp "${TMPDIR:-/tmp}/resume-text.XXXXXX")"
cleanup() {
  rm -f "${BUILD_LOG}" "${TEXT_OUTPUT}"
}
trap cleanup EXIT

if ! "${PROJECT_ROOT}/scripts/generate-resume-pdf.sh" "${TEX_FILE}" "${PDF_FILE}" >"${BUILD_LOG}" 2>&1; then
  sed -n '1,240p' "${BUILD_LOG}" >&2
  exit 1
fi
if rg -n 'Overfull \\hbox|LaTeX Error|Undefined control sequence' "${BUILD_LOG}"; then
  echo "LaTeX quality failure detected." >&2
  exit 1
fi

PAGE_COUNT="$(pdfinfo "${PDF_FILE}" | awk '/^Pages:/ {print $2}')"
if [[ -z "${PAGE_COUNT}" || "${PAGE_COUNT}" -lt 1 || "${PAGE_COUNT}" -gt 2 ]]; then
  echo "Resume must contain one or two pages; found: ${PAGE_COUNT:-unknown}" >&2
  exit 1
fi

pdftotext -layout "${PDF_FILE}" "${TEXT_OUTPUT}"
if [[ "$(wc -c <"${TEXT_OUTPUT}" | tr -d ' ')" -lt 500 ]]; then
  echo "PDF text extraction produced too little text." >&2
  exit 1
fi

declare -a SECTION_LABELS=(
  "summary"
  "experience"
  "education"
  "skills or competencies"
)
declare -a SECTION_PATTERNS=(
  '^[[:space:]]*(Professional Summary|Executive Summary|Summary|Professional Profile)[[:space:]]*$'
  '^[[:space:]]*(Professional Experience|Leadership Experience|Work Experience|Experience|Employment History)[[:space:]]*$'
  '^[[:space:]]*Education[[:space:]]*$'
  '^[[:space:]]*(Technical Skills|Design Skills|Core Competencies|Skills|Areas of Expertise)[[:space:]]*$'
)

for index in 0 1 2 3; do
  if ! rg -i -q "${SECTION_PATTERNS[${index}]}" "${TEXT_OUTPUT}"; then
    echo "Extracted PDF is missing a required resume heading: ${SECTION_LABELS[${index}]}" >&2
    exit 1
  fi
done

echo "Validated ${PDF_FILE} (${PAGE_COUNT} page(s), ATS text extraction passed)"
