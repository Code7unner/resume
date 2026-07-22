#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
SANDBOX="$(mktemp -d "${TMPDIR:-/tmp}/resume-toolkit-test.XXXXXX")"
DESCRIPTION=""
cleanup() {
  if [[ -n "${DESCRIPTION}" ]]; then
    rm -f "${DESCRIPTION}"
  fi
  case "${SANDBOX}" in
    "${TMPDIR:-/tmp}"/resume-toolkit-test.*)
      rm -rf "${SANDBOX}"
      ;;
    *)
      echo "Refusing to clean unexpected test path: ${SANDBOX}" >&2
      ;;
  esac
}
trap cleanup EXIT

cp -R "${PROJECT_ROOT}/scripts" "${SANDBOX}/scripts"
cp -R "${PROJECT_ROOT}/profiles" "${SANDBOX}/profiles"
chmod +x "${SANDBOX}"/scripts/*.sh
TEST_ROOT="${SANDBOX}"

expect_failure() {
  if "$@" >/dev/null 2>&1; then
    echo "Expected command to fail: $*" >&2
    exit 1
  fi
}

"${TEST_ROOT}/scripts/new-profile.sh" test-developer developer
"${TEST_ROOT}/scripts/new-profile.sh" test-designer designer
"${TEST_ROOT}/scripts/new-profile.sh" test-cpo cpo
"${TEST_ROOT}/scripts/new-profile.sh" test-researcher designer

expect_failure "${TEST_ROOT}/scripts/new-profile.sh" Bad-Slug developer
expect_failure "${TEST_ROOT}/scripts/new-profile.sh" missing-profile not-a-starter
expect_failure "${TEST_ROOT}/scripts/new-profile.sh" test-developer developer

DESCRIPTION="$(mktemp "${TMPDIR:-/tmp}/resume-description.XXXXXX")"
printf '%s\n' '# Fictional role' 'A complete fictional role description for testing.' >"${DESCRIPTION}"

for profession in developer designer cpo; do
  application="sample-${profession}"
  "${TEST_ROOT}/scripts/new-application.sh" "${profession}" "${application}" "${DESCRIPTION}"
  directory="${TEST_ROOT}/applications/${profession}/${application}"
  printf '%s\n' '# Match report' 'All facts come from the fictional starter profile.' >"${directory}/match-report.md"
  "${TEST_ROOT}/scripts/validate-application.sh" "${directory}"
  expect_failure "${TEST_ROOT}/scripts/new-application.sh" "${profession}" "${application}" "${DESCRIPTION}"
done

expect_failure "${TEST_ROOT}/scripts/new-application.sh" unknown sample "${DESCRIPTION}"
expect_failure "${TEST_ROOT}/scripts/new-application.sh" developer bad_slug "${DESCRIPTION}"
expect_failure "${TEST_ROOT}/scripts/new-application.sh" developer missing-description /not/a/file

"${TEST_ROOT}/scripts/new-application.sh" developer no-description
printf '%s\n' '# Match report' 'This fixture intentionally lacks a description.' \
  >"${TEST_ROOT}/applications/developer/no-description/match-report.md"
expect_failure "${TEST_ROOT}/scripts/validate-application.sh" \
  "${TEST_ROOT}/applications/developer/no-description"

"${TEST_ROOT}/scripts/new-application.sh" developer words-without-headings "${DESCRIPTION}"
INVALID_DIR="${TEST_ROOT}/applications/developer/words-without-headings"
printf '%s\n' '# Match report' 'This fixture tests exact heading validation.' >"${INVALID_DIR}/match-report.md"
perl -0pi -e '
  s/\\section\*\{Professional Summary\}/\\section*{Overview}/g;
  s/\\section\*\{Technical Skills\}/\\section*{Capabilities}/g;
  s/\\section\*\{Professional Experience\}/\\section*{Career Record}/g;
  s/\\section\*\{Education\}/\\section*{Academic Record}/g;
  s/\\begin\{document\}/\\begin{document}\nSummary Experience Education Skills/g;
' "${INVALID_DIR}/resume.tex"
expect_failure "${TEST_ROOT}/scripts/validate-application.sh" "${INVALID_DIR}"

if [[ -d "${PROJECT_ROOT}/.git" ]]; then
  git -C "${PROJECT_ROOT}" check-ignore -q applications/developer/sample-developer/resume.pdf
  git -C "${PROJECT_ROOT}" check-ignore -q outputs/example.pdf
fi

echo "CLI contract tests passed"
