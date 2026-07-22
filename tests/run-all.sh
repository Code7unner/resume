#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
"${PROJECT_ROOT}/scripts/check-guide-assets.sh"
"${PROJECT_ROOT}/scripts/check-local-links.sh"
"${PROJECT_ROOT}/scripts/privacy-scan.sh"
"${PROJECT_ROOT}/tests/test-safety-checks.sh"
"${PROJECT_ROOT}/tests/test-resumes.sh"
"${PROJECT_ROOT}/tests/test-cli.sh"
echo "All tests passed"
