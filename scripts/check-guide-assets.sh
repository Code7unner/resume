#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
GUIDE="${PROJECT_ROOT}/docs/resume-guide"
ASSETS="${GUIDE}/assets"
REFERENCED_ASSETS="$(mktemp "${TMPDIR:-/tmp}/resume-referenced-assets.XXXXXX")"
ACTUAL_ASSETS="$(mktemp "${TMPDIR:-/tmp}/resume-actual-assets.XXXXXX")"
cleanup() {
  rm -f "${REFERENCED_ASSETS}" "${ACTUAL_ASSETS}"
}
trap cleanup EXIT

COUNT="$(find "${ASSETS}" -type f -name '*.png' | wc -l | tr -d ' ')"
if [[ "${COUNT}" -ne 24 ]]; then
  echo "Expected exactly 24 guide images; found ${COUNT}" >&2
  exit 1
fi

if rg -n '!\[[^]]*\]\(https?://' "${GUIDE}" --glob '*.md'; then
  echo "Guide images must be local." >&2
  exit 1
fi

rg -o '!\[[^]]+\]\(assets/[^)]+\)' "${GUIDE}" --glob '*.md' |
  sed -E 's/^.*\((assets\/[^)]+)\)$/\1/' |
  sort >"${REFERENCED_ASSETS}"

REFERENCE_COUNT="$(wc -l <"${REFERENCED_ASSETS}" | tr -d ' ')"
if [[ "${REFERENCE_COUNT}" -ne 24 ]]; then
  echo "Expected 24 local image references; found ${REFERENCE_COUNT}" >&2
  exit 1
fi

find "${ASSETS}" -maxdepth 1 -type f -name '*.png' -exec basename {} \; |
  sed 's#^#assets/#' |
  sort >"${ACTUAL_ASSETS}"

if ! diff -u "${ACTUAL_ASSETS}" "${REFERENCED_ASSETS}"; then
  echo "Guide image files and Markdown references are not one-to-one." >&2
  exit 1
fi

if command -v pngcheck >/dev/null 2>&1; then
  pngcheck -q "${ASSETS}"/*.png
elif command -v python3 >/dev/null 2>&1 && python3 -c 'from PIL import Image' >/dev/null 2>&1; then
  python3 - "${ASSETS}" <<'PY'
import pathlib
import sys
from PIL import Image

for path in sorted(pathlib.Path(sys.argv[1]).glob("*.png")):
    with Image.open(path) as image:
        if image.format != "PNG":
            raise SystemExit(f"Not a PNG image: {path}")
        image.verify()
PY
else
  echo "Install pngcheck or Python Pillow to decode and verify guide images." >&2
  exit 1
fi

(cd "${ASSETS}" && shasum -a 256 -c SHA256SUMS)
echo "Validated 24 local guide images and references"
