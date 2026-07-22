#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: $0 <resume.tex> [output.pdf]" >&2
}

if [[ $# -lt 1 || $# -gt 2 ]]; then
  usage
  exit 2
fi

INPUT_PATH="$1"
if [[ ! -f "${INPUT_PATH}" ]]; then
  echo "LaTeX source not found: ${INPUT_PATH}" >&2
  exit 1
fi
if [[ "${INPUT_PATH}" != *.tex ]]; then
  echo "Input must be a .tex file: ${INPUT_PATH}" >&2
  exit 2
fi

INPUT_DIR="$(cd "$(dirname "${INPUT_PATH}")" && pwd -P)"
INPUT_ABS="${INPUT_DIR}/$(basename "${INPUT_PATH}")"
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
PARENT_SLUG="$(basename "${INPUT_DIR}")"
OUTPUT_PATH="${2:-${PROJECT_ROOT}/outputs/${PARENT_SLUG}-resume.pdf}"
if [[ "${OUTPUT_PATH}" != *.pdf ]]; then
  echo "Output must be a .pdf file: ${OUTPUT_PATH}" >&2
  exit 2
fi

mkdir -p "$(dirname "${OUTPUT_PATH}")"
OUTPUT_DIR="$(cd "$(dirname "${OUTPUT_PATH}")" && pwd -P)"
OUTPUT_ABS="${OUTPUT_DIR}/$(basename "${OUTPUT_PATH}")"
BUILD_DIR="$(mktemp -d "${TMPDIR:-/tmp}/resume-toolkit.XXXXXX")"
cleanup() {
  rm -rf "${BUILD_DIR}"
}
trap cleanup EXIT

if command -v latexmk >/dev/null 2>&1; then
  latexmk -pdf -interaction=nonstopmode -halt-on-error -file-line-error \
    -outdir="${BUILD_DIR}" "${INPUT_ABS}"
elif command -v pdflatex >/dev/null 2>&1; then
  pdflatex -interaction=nonstopmode -halt-on-error -file-line-error \
    -output-directory="${BUILD_DIR}" "${INPUT_ABS}"
  pdflatex -interaction=nonstopmode -halt-on-error -file-line-error \
    -output-directory="${BUILD_DIR}" "${INPUT_ABS}"
else
  echo "Neither latexmk nor pdflatex is installed." >&2
  exit 1
fi

cp "${BUILD_DIR}/$(basename "${INPUT_PATH}" .tex).pdf" "${OUTPUT_ABS}"
echo "Generated ${OUTPUT_ABS}"

