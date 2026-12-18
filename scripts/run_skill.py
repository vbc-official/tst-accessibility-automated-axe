#!/usr/bin/env python3
"""Python runner and input validator for tst-accessibility-automated-axe."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "120",
  "slug": "tst-accessibility-automated-axe",
  "title": "Automated Accessibility Testing with axe-core and Keyboard Audits",
  "description": "Catches WCAG 2.1 AA violations, missing labels, contrast failures, and keyboard/focus traps using automated axe-core checks in Playwright/Vitest paired with keyboard navigation verification.",
  "category": "Testing, Debugging & Quality",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Target Pages/Components",
      "detail": "Routes, Storybook stories, or UI flows to audit."
    },
    {
      "field": "WCAG Target",
      "detail": "Compliance level (typically WCAG 2.1 AA: `wcag2a`, `wcag2aa`, `wcag21aa`)."
    },
    {
      "field": "Test Runner",
      "detail": "Playwright (`@axe-core/playwright`) or Vitest/Jest (`vitest-axe` / `jest-axe`)."
    },
    {
      "field": "Interactive States",
      "detail": "Modals, drawers, tabs, and error states that must be opened before scanning."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Integrate axe-core into Automated Tests",
      "actions": [
        "Run `new AxeBuilder({ page }).withTags(['wcag2a', 'wcag2aa', 'wcag21aa']).analyze()` on target routes.",
        "Assert `results.violations` is empty (or explicitly track any scoped legacy exclusions with a ticket)."
      ]
    },
    {
      "stepTitle": "Scan Dynamic and Error UI States",
      "actions": [
        "Trigger form validation errors, open modals/drawers, and expand accordions before running `analyze()`.",
        "Verify dynamic status announcements use `aria-live='polite'` or `role='alert'` appropriately."
      ]
    },
    {
      "stepTitle": "Execute Keyboard-Only Navigation Audit",
      "actions": [
        "Verify `Tab` / `Shift+Tab` reaches every interactive element in logical DOM order with visible `:focus-visible` outlines.",
        "Verify modals trap focus while open, close on `Escape`, and return focus to the triggering button."
      ]
    },
    {
      "stepTitle": "Fix Violations at the Semantic Root",
      "actions": [
        "Replace clickable `<div>`/`<span>` elements with `<button>` or `<a>`, associate `<label for=...>` with inputs, and fix color contrast (>= 4.5:1 normal text, >= 3:1 large text/UI).",
        "Re-run both axe-core and keyboard tests to confirm zero violations."
      ]
    },
    {
      "stepTitle": "Verify Screen-Reader Semantics and CI Gate",
      "actions": [
        "Verify heading hierarchy (`h1` -> `h2` -> `h3`), landmark regions (`main`, `nav`), and accessible names on icon-only buttons.",
        "Ensure the axe-core spec runs in CI on every PR touching UI components."
      ]
    }
  ],
  "rules": [
    "Contrast Minimums (WCAG AA): >= 4.5:1 for normal text, >= 3:1 for large text (>= 18pt or 14pt bold) and UI components.",
    "First Rule of ARIA: Use a native HTML element instead of `div` + `role` + `tabindex` whenever possible.",
    "Focus Return Rule: Closing a modal/popover must restore focus to the element that opened it."
  ],
  "pitfalls": [
    "Running axe-core only on the initial landing page and missing inaccessible modals or error states.",
    "Suppressing focus outlines (`outline: none`) without providing a high-contrast `:focus-visible` replacement.",
    "Using `aria-label` that contradicts or hides visible button text (breaking voice-control users)."
  ],
  "checklist": [
    "Automated `@axe-core/playwright` or component axe test covering key pages and open states.",
    "Zero critical or serious WCAG 2.1 AA violations.",
    "Verified keyboard navigation (`Tab`, `Enter`, `Space`, `Escape`) and modal focus management.",
    "Color contrast and form label checks passing."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
