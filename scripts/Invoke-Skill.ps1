<#
.SYNOPSIS
PowerShell runner for standalone skill repository tst-accessibility-automated-axe.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/tst-accessibility-automated-axe'
)

$ErrorActionPreference = 'Stop'
$SkillId = '120'
$SkillSlug = 'tst-accessibility-automated-axe'
$RepoUrl = 'https://github.com/vbc-official/tst-accessibility-automated-axe.git'

$RequiredInputs = @(
    @{ Field = 'Target Pages/Components'; Detail = 'Routes, Storybook stories, or UI flows to audit.' },
    @{ Field = 'WCAG Target'; Detail = 'Compliance level (typically WCAG 2.1 AA: `wcag2a`, `wcag2aa`, `wcag21aa`).' },
    @{ Field = 'Test Runner'; Detail = 'Playwright (`@axe-core/playwright`) or Vitest/Jest (`vitest-axe` / `jest-axe`).' },
    @{ Field = 'Interactive States'; Detail = 'Modals, drawers, tabs, and error states that must be opened before scanning.' }
)
$Checklist = @(
    'Automated `@axe-core/playwright` or component axe test covering key pages and open states.',
    'Zero critical or serious WCAG 2.1 AA violations.',
    'Verified keyboard navigation (`Tab`, `Enter`, `Space`, `Escape`) and modal focus management.',
    'Color contrast and form label checks passing.'
)

$WorkflowSteps = @(
    @{ Step = 'Integrate axe-core into Automated Tests'; Actions = @('Run `new AxeBuilder({ page }).withTags([''wcag2a'', ''wcag2aa'', ''wcag21aa'']).analyze()` on target routes.', 'Assert `results.violations` is empty (or explicitly track any scoped legacy exclusions with a ticket).') },
    @{ Step = 'Scan Dynamic and Error UI States'; Actions = @('Trigger form validation errors, open modals/drawers, and expand accordions before running `analyze()`.', 'Verify dynamic status announcements use `aria-live=''polite''` or `role=''alert''` appropriately.') },
    @{ Step = 'Execute Keyboard-Only Navigation Audit'; Actions = @('Verify `Tab` / `Shift+Tab` reaches every interactive element in logical DOM order with visible `:focus-visible` outlines.', 'Verify modals trap focus while open, close on `Escape`, and return focus to the triggering button.') },
    @{ Step = 'Fix Violations at the Semantic Root'; Actions = @('Replace clickable `<div>`/`<span>` elements with `<button>` or `<a>`, associate `<label for=...>` with inputs, and fix color contrast (>= 4.5:1 normal text, >= 3:1 large text/UI).', 'Re-run both axe-core and keyboard tests to confirm zero violations.') },
    @{ Step = 'Verify Screen-Reader Semantics and CI Gate'; Actions = @('Verify heading hierarchy (`h1` -> `h2` -> `h3`), landmark regions (`main`, `nav`), and accessible names on icon-only buttons.', 'Ensure the axe-core spec runs in CI on every PR touching UI components.') }
)
$Rules = @(
    'Contrast Minimums (WCAG AA): >= 4.5:1 for normal text, >= 3:1 for large text (>= 18pt or 14pt bold) and UI components.',
    'First Rule of ARIA: Use a native HTML element instead of `div` + `role` + `tabindex` whenever possible.',
    'Focus Return Rule: Closing a modal/popover must restore focus to the element that opened it.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Automated Accessibility Testing with axe-core and Keyboard Audits'
            Category = 'Testing, Debugging & Quality'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
