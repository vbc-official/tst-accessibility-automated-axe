#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="120"
SKILL_SLUG="tst-accessibility-automated-axe"
REPO_URL="https://github.com/vbc-official/tst-accessibility-automated-axe.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Target Pages/Components" "Routes, Storybook stories, or UI flows to audit."
  printf '  - %s: %s\n' "WCAG Target" "Compliance level (typically WCAG 2.1 AA: `wcag2a`, `wcag2aa`, `wcag21aa`)."
  printf '  - %s: %s\n' "Test Runner" "Playwright (`@axe-core/playwright`) or Vitest/Jest (`vitest-axe` / `jest-axe`)."
  printf '  - %s: %s\n' "Interactive States" "Modals, drawers, tabs, and error states that must be opened before scanning."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Automated `@axe-core/playwright` or component axe test covering key pages and open states."
  printf '%s\n' "2. [ ] Zero critical or serious WCAG 2.1 AA violations."
  printf '%s\n' "3. [ ] Verified keyboard navigation (`Tab`, `Enter`, `Space`, `Escape`) and modal focus management."
  printf '%s\n' "4. [ ] Color contrast and form label checks passing."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
