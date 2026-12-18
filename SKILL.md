---
name: tst-accessibility-automated-axe
description: >-
  Use when: Building or modifying UI components, forms, modals, navigation menus, or checkout flows. Catches WCAG 2.1 AA violations, missing labels, contrast failures, and keyboard/focus traps using automated axe-core checks in Playwright/Vitest paired with keyboard navigation verification. Produces: Automated `@axe-core/playwright` or component axe test covering key pages and open states. | Kích hoạt khi cần: Kiểm thử khả năng tiếp cận tự động với axe-core và bàn phím - Phát hiện vi phạm WCAG 2.1 AA, thiếu nhãn, lỗi tương phản và bẫy focus bàn phím bằng kiểm tra axe-core tự động trong Playwright/Vitest kết hợp rà soát điều hướng phím..
---

# Automated Accessibility Testing with axe-core and Keyboard Audits (Kiểm thử khả năng tiếp cận tự động với axe-core và bàn phím)

> **Language Rule / Quy tắc ngôn ngữ:** Respond in the user's language (English or Vietnamese) or bilingually when requested.
> **Category / Danh mục:** Testing, Debugging & Quality | **Repository:** `vbc-official/tst-accessibility-automated-axe`
> **VI Summary:** Phát hiện vi phạm WCAG 2.1 AA, thiếu nhãn, lỗi tương phản và bẫy focus bàn phím bằng kiểm tra axe-core tự động trong Playwright/Vitest kết hợp rà soát điều hướng phím.

## 1. When to Use / Khi nào kích hoạt
- Building or modifying UI components, forms, modals, navigation menus, or checkout flows.
- Adding automated accessibility regression gates to Playwright E2E or component tests.
- Auditing a web page for WCAG 2.1 Level AA compliance and keyboard usability.

## 2. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn
- Automated tools like axe-core catch ~30-50% of accessibility issues; always pair them with keyboard-only navigation checks.
- Use native semantic HTML (`<button>`, `<a href>`, `<label>`, `<dialog>`) before reaching for `role` and `aria-*` attributes.
- Test interactive states (open modals, dropdowns, validation errors, disabled states), not just static initial page loads.
- Every interactive control must be reachable via `Tab`, activatable via `Enter`/`Space`, and have a visible focus indicator.

## 3. Required Inputs / Dữ liệu đầu vào
| Input Field | Requirement & Format |
| :--- | :--- |
| **Target Pages/Components** | Routes, Storybook stories, or UI flows to audit. |
| **WCAG Target** | Compliance level (typically WCAG 2.1 AA: `wcag2a`, `wcag2aa`, `wcag21aa`). |
| **Test Runner** | Playwright (`@axe-core/playwright`) or Vitest/Jest (`vitest-axe` / `jest-axe`). |
| **Interactive States** | Modals, drawers, tabs, and error states that must be opened before scanning. |

## 4. Step-by-Step Workflow / Quy trình thực hiện
### Step 1: Integrate axe-core into Automated Tests
  - Run `new AxeBuilder({ page }).withTags(['wcag2a', 'wcag2aa', 'wcag21aa']).analyze()` on target routes.
  - Assert `results.violations` is empty (or explicitly track any scoped legacy exclusions with a ticket).

### Step 2: Scan Dynamic and Error UI States
  - Trigger form validation errors, open modals/drawers, and expand accordions before running `analyze()`.
  - Verify dynamic status announcements use `aria-live='polite'` or `role='alert'` appropriately.

### Step 3: Execute Keyboard-Only Navigation Audit
  - Verify `Tab` / `Shift+Tab` reaches every interactive element in logical DOM order with visible `:focus-visible` outlines.
  - Verify modals trap focus while open, close on `Escape`, and return focus to the triggering button.

### Step 4: Fix Violations at the Semantic Root
  - Replace clickable `<div>`/`<span>` elements with `<button>` or `<a>`, associate `<label for=...>` with inputs, and fix color contrast (>= 4.5:1 normal text, >= 3:1 large text/UI).
  - Re-run both axe-core and keyboard tests to confirm zero violations.

### Step 5: Verify Screen-Reader Semantics and CI Gate
  - Verify heading hierarchy (`h1` -> `h2` -> `h3`), landmark regions (`main`, `nav`), and accessible names on icon-only buttons.
  - Ensure the axe-core spec runs in CI on every PR touching UI components.

## 5. Rules, Formulas & Guardrails / Quy tắc kiểm soát
- Contrast Minimums (WCAG AA): >= 4.5:1 for normal text, >= 3:1 for large text (>= 18pt or 14pt bold) and UI components.
- First Rule of ARIA: Use a native HTML element instead of `div` + `role` + `tabindex` whenever possible.
- Focus Return Rule: Closing a modal/popover must restore focus to the element that opened it.

## 6. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu
### Common Pitfalls to Avoid
- [!] Running axe-core only on the initial landing page and missing inaccessible modals or error states.
- [!] Suppressing focus outlines (`outline: none`) without providing a high-contrast `:focus-visible` replacement.
- [!] Using `aria-label` that contradicts or hides visible button text (breaking voice-control users).

### Verification Checklist
- [ ] Automated `@axe-core/playwright` or component axe test covering key pages and open states.
- [ ] Zero critical or serious WCAG 2.1 AA violations.
- [ ] Verified keyboard navigation (`Tab`, `Enter`, `Space`, `Escape`) and modal focus management.
- [ ] Color contrast and form label checks passing.
