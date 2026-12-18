# TuxonUI documentation

This directory holds the design and engineering documentation of TuxonUI. Areas are added when they get their first real document; empty placeholders are not kept.

| Area | Purpose | Status |
|---|---|---|
| `architecture/` | library architecture: module layout, QML/C++ split, Qt Quick Controls 2 style, packaging, dependencies, integration with Tuxon Desktop | planned (M54) |
| `design-language/` | Tuxon Design Language (TDL): design tokens, colour, typography, spacing, radii, surfaces, elevation, motion, states, effect quality levels, accessibility rules | planned (M54) |
| `research/` | audits and analyses of existing projects and of the current TDE UI that inform decisions; organised per milestone | active |
| `development/` | contributor guide: build, test, coding and review rules, release and Debian packaging | planned (from M55) |

## Research

- `research/M54/LINGMOUI-AUDIT.md` — M54 Task 1: technical audit of LingmoUI (in Polish). Conclusion: reimplement TuxonUI; adapt selected patterns as concepts only, without reusing code.

Research documents record findings and risks at a point in time. They are not legal opinions.
