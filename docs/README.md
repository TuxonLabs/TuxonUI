# TuxonUI documentation

This directory holds the design and engineering documentation of TuxonUI. Areas are added when they get their first real document; empty placeholders are not kept.

| Area | Purpose | Status |
|---|---|---|
| `architecture/` | library architecture: module layout, QML/C++ split, Qt Quick Controls 2 style, packaging, dependencies, integration with Tuxon Desktop | planned (M54) |
| `design-language/` | Tuxon Design Language (TDL): design tokens, colour, typography, spacing, radii, surfaces, elevation, motion, states, effect quality levels, accessibility rules | active (colour: Color System 1.0) |
| `audits/` | reports on completed documentation and design tasks: what was produced, how it was checked, open decisions | active |
| `research/` | audits and analyses of existing projects and of the current TDE UI that inform decisions; organised per milestone | active |
| `development/` | contributor guide: build, test, coding and review rules, release and Debian packaging | planned (from M55) |

## Design language

- `design-language/color/` — **Tuxon Color System 1.0** (in Polish): [specification](design-language/color/COLOR-SYSTEM.md), [tokens](design-language/color/COLOR-TOKENS.md), [Adaptive Glass](design-language/color/ADAPTIVE-GLASS.md), [accessibility & validation](design-language/color/COLOR-ACCESSIBILITY.md), [token source of truth (nested JSON)](design-language/color/tokens/tuxon-color-tokens-1.0.json). Values and contracts (JSON structure, Adaptive Glass fallback, system colour scheme) approved by the Project Owner; open questions marked `TBD`.

## Audits

- `audits/COLOR-SYSTEM-1.0-DOCUMENTATION-REPORT.md` — report on documenting Color System 1.0 (in Polish).
- `audits/CODEX-COLOR-SYSTEM-1.0-AUDIT.md` — independent Codex audit of Color System 1.0 (in Polish).
- `audits/COLOR-SYSTEM-1.0-REMEDIATION-REPORT.md` — remediation of audit findings F-01 (TBD manifest) and F-05 (validator) (in Polish).
- `audits/COLOR-SYSTEM-1.0-DOCUMENTATION-CONSOLIDATION-REPORT.md` — consolidation: nested JSON (F-02), Adaptive Glass fallback contract (F-03), system colour scheme contract (F-06) (in Polish).
- `audits/TBD-M01-XDG-PORTAL-FEEDBACK-LOOP-RESOLUTION.md` — TBD-M01: separating the TDE Appearance Service's environment-preference input from its XDG portal publication (decision D-23) (in Polish).
- `audits/CODEX-COLOR-SYSTEM-1.0-FINAL-AUDIT.md` — Codex final audit of the consolidated Color System 1.0 (in Polish).
- `audits/COLOR-SYSTEM-1.0-CODEX-REMEDIATION.md` — fixes for final-audit findings C-01 (TBD-M01 specification status), C-02 (portal client vs backend), C-03 (Opaque Surface WCAG claim) (in Polish).

## Research

- `research/M54/LINGMOUI-AUDIT.md` — M54 Task 1: technical audit of LingmoUI (in Polish). Conclusion: reimplement TuxonUI; adapt selected patterns as concepts only, without reusing code.

Research documents record findings and risks at a point in time. They are not legal opinions.
