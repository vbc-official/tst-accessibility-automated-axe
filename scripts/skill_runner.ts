import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
