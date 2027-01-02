# TuxonUI documentation

This directory holds the design and engineering documentation of TuxonUI. Areas are added when they get their first real document; empty placeholders are not kept.

| Area | Purpose | Status |
|---|---|---|
| `architecture/` | library architecture: module layout, QML/C++ split, Qt Quick Controls 2 style, components, packaging, roadmap | active (M55: architecture approved; M55.1 closed, M55.2 approved) |
| `library/` | API of the implemented library and state-to-token mapping (in Polish) | active (M55.2 accepted; M55.3 style and Gallery accepted by the Project Owner, including the M55.3A interaction-state refinement and the M55.3B accessibility remediation; M55.4 P1 components accepted: all 37 P0 and P1 items implemented; M55.5 Debian packaging and M55.5A accessibility closeout, final audit passed; TuxonUI 0.1.0) |
| `design-language/` | Tuxon Design Language (TDL): design tokens, colour, typography, spacing, radii, surfaces, elevation, motion, states, effect quality levels, accessibility rules | active (colour: Color System 1.4; foundation tokens and Typography System 1.0 — approved; Visual Baseline 1.0 — proposal; components: Launcher A concept) |
| `audits/` | reports on completed documentation and design tasks: what was produced, how it was checked, open decisions | active |
| `research/` | audits and analyses of existing projects and of the current TDE UI that inform decisions; organised per milestone | no documents at present |
| `development/` | contributor guide: build, test, coding and review rules, release and Debian packaging | planned (from M55) |

## Architecture

- `architecture/` — **TuxonUI library architecture** (in Polish, approved by the Project Owner): [architecture](architecture/ARCHITECTURE.md) (token runtime, theme runtime and preference sources, modules and public API, versioning, Qt Quick Controls 2 style, Adaptive Glass, accessibility, feasibility validation results), [components](architecture/COMPONENTS.md) (M55 scope: 17 P0 + 20 P1, acceptance criteria K-01…K-11, state-to-token mapping requirement), [packaging and licensing](architecture/PACKAGING-AND-LICENSING.md) (five Debian packages, LGPL obligations, library swap test), [roadmap](architecture/ROADMAP.md) (M55.0–M55.7, the future `tuxon-fonts` project, stages after M55).
- `library/` — **API of the implemented library** (in Polish): [foundation API](library/FOUNDATION-API.md) (M55.2: `Tuxon.UI` module, C++ headers, state-to-token mapping of the foundation elements), [Qt Quick Controls style and TuxonUI Gallery](library/STYLE.md) (M55.3 and M55.4: enabling `Tuxon.UI.Style`, P0 and P1 controls, the fallback style palette, launching the Gallery from a private prefix, Gallery visual regression), [components API](library/COMPONENTS-API.md) (M55.4: the `Tuxon.UI.Components` module), [building, Debian packages and installation](library/INSTALL.md) (M55.5: the five packages, building with CMake and `dpkg-buildpackage`, installation, removal, use in applications, validation results).

## Design language

- `design-language/VISUAL-CONSISTENCY-PRINCIPLE.md` — **Visual Consistency Principle** ([`D-VC-01`](design-language/VISUAL-CONSISTENCY-PRINCIPLE.md), in Polish, approved and binding). It governs the whole design language: TDL, TuxonUI and Cross-Toolkit Visual Integration; integration levels Native, Integrated and Compatible; obligations for every UI task; deviations only with the Project Owner's approval.
- `design-language/color/` — **Tuxon Color System 1.4** (in Polish): [specification](design-language/color/COLOR-SYSTEM.md), [tokens](design-language/color/COLOR-TOKENS.md), [Adaptive Glass](design-language/color/ADAPTIVE-GLASS.md), [accessibility & validation](design-language/color/COLOR-ACCESSIBILITY.md), [token source of truth (nested JSON, 1.4)](design-language/color/tokens/tuxon-color-tokens-1.4.json); versions [1.3](design-language/color/tokens/tuxon-color-tokens-1.3.json), [1.2](design-language/color/tokens/tuxon-color-tokens-1.2.json), [1.1](design-language/color/tokens/tuxon-color-tokens-1.1.json) and [1.0](design-language/color/tokens/tuxon-color-tokens-1.0.json) are kept unchanged for existing consumers. Values and contracts (JSON structure, Adaptive Glass fallback, system colour scheme) approved by the Project Owner; open questions marked `TBD`.
- `design-language/foundation/` — **Tuxon Foundation Tokens 1.0** (in Polish, approved specification): [specification](design-language/foundation/FOUNDATION-TOKENS.md) (spacing, radii, control sizes, border, focus, motion, typography tokens). The JSON file is created in M55.2.
- `design-language/typography/` — **Tuxon Typography System 1.0** (in Polish, approved): [specification](design-language/typography/TYPOGRAPHY-SYSTEM.md) (Selawik, fallback hierarchy, roles with sizes, line heights and weights, text scaling, Polish characters, compatibility fonts and the future `tuxon-fonts` project).
- `design-language/` — **Tuxon Visual Baseline 1.0** (in Polish, proposal awaiting Project Owner acceptance): [Visual Baseline](design-language/VISUAL-BASELINE.md) (direction D2, composition, Light/Dark, glass, responsive rules, accessibility, the nine TDE surfaces), [surface system](design-language/VISUAL-SURFACES.md) (surface roles, depth levels, Opaque / Tinted / Full Glass usage), [reference mapping](design-language/VISUAL-REFERENCE-MAPPING.md) (pearOS, WildOS, Fluent → Tuxon). Uses Color System 1.0 tokens only; open questions marked `VB-TBD`.
- `design-language/components/` — component and shell-surface concept descriptions (in Polish): [P0 controls of the Tuxon.UI.Style style](design-language/components/CONTROLS-P0.md) (M55.3: state-to-token maps K-11 for Label, Button, ToolButton, TextField, ScrollBar/ScrollView, ItemDelegate, ToolTip, Popup; open issues `M55.3-Q-xx`), [P1 components](design-language/components/COMPONENTS-P1.md) (M55.4, accepted: state-to-token maps K-11 for the eight P1 controls, the list style and ListHeader, and the `Tuxon.UI.Components` containers, navigation and states; working geometry values M55.4-PO-3; open issues `M55.4-Q-xx`), [Launcher A — App Center](design-language/components/LAUNCHER-APP-CENTER.md) (description of the existing Tuxon Launcher concept, variant A: three-column layout, surfaces and Adaptive Glass, Light/Dark rules, TuxonUI / TDE boundary; findings marked CONFIRMED / INFERRED / OPEN, open questions `LA-Qxx`; approved decisions `D-LA-01`…`D-LA-11`: left-side placement, default width 33% of the screen adjustable within 20–80%, 16 px margins, default height 65% of the work area, column proportions 12/63/25; the earlier values 25% and 22/55/23 are kept as superseded history). Concept description, not an approved component specification.

## Releases

- `releases/TUXONUI-0.1.0.md` — [TuxonUI 0.1.0](releases/TUXONUI-0.1.0.md): the first release — contents, Debian packages, platform, verification and known limitations.

## Licensing

- `LICENSING-POLICY.md` — [licensing policy](LICENSING-POLICY.md) (in Polish): approved license matrix (decision PO-2), rules for marking new files and for third-party material.
- `PO-2-IMPLEMENTATION-REPORT.md` — [report on introducing the policy](PO-2-IMPLEMENTATION-REPORT.md) (in Polish), with an analysis of what the LGPL means for M55.

## Audits

- `audits/COLOR-SYSTEM-1.0-DOCUMENTATION-REPORT.md` — report on documenting Color System 1.0 (in Polish).
- `audits/CODEX-COLOR-SYSTEM-1.0-AUDIT.md` — independent Codex audit of Color System 1.0 (in Polish).
- `audits/COLOR-SYSTEM-1.0-REMEDIATION-REPORT.md` — remediation of audit findings F-01 (TBD manifest) and F-05 (validator) (in Polish).
- `audits/COLOR-SYSTEM-1.0-DOCUMENTATION-CONSOLIDATION-REPORT.md` — consolidation: nested JSON (F-02), Adaptive Glass fallback contract (F-03), system colour scheme contract (F-06) (in Polish).
- `audits/TBD-M01-XDG-PORTAL-FEEDBACK-LOOP-RESOLUTION.md` — TBD-M01: separating the TDE Appearance Service's environment-preference input from its XDG portal publication (decision D-23) (in Polish).
- `audits/CODEX-COLOR-SYSTEM-1.0-FINAL-AUDIT.md` — Codex final audit of the consolidated Color System 1.0 (in Polish).
- `audits/COLOR-SYSTEM-1.0-CODEX-REMEDIATION.md` — fixes for final-audit findings C-01 (TBD-M01 specification status), C-02 (portal client vs backend), C-03 (Opaque Surface WCAG claim) (in Polish).
- `audits/COLOR-SYSTEM-1.0-RE-AUDIT.md` — Codex re-audit of fixes C-01–C-03 (in Polish).
- `audits/VISUAL-BASELINE-1.0-REPORT.md` — report on documenting Visual Baseline 1.0 (in Polish).
- `audits/TUXONUI-0.1.0-RELEASE-AUDIT-SUMMARY.md` — summary of the independent final audit before the TuxonUI 0.1.0 release (M55.5, M55.5A).
- `audits/LAUNCHER-APP-CENTER-SPECIFICATION-REPORT.md` — report on describing the Launcher A (App Center) concept: scope, source material, findings, open questions, validation (in Polish).
- `audits/LAUNCHER-APP-CENTER-UPDATE-REPORT.md` — update of the Launcher A specification with approved placement and width decisions (D-LA-01…D-LA-03, LA-Q03 resolved) (in Polish).
- `audits/VISUAL-CONSISTENCY-ADOPTION-REPORT.md` — adoption of the Visual Consistency Principle `D-VC-01`: documents changed, decisions recorded, roadmap, compliance obligations, conflicts and open questions (in Polish).
- `audits/VISUAL-CONSISTENCY-CLOSEOUT-REPORT.md` — closeout of the `D-VC-01` adoption: Project Owner resolutions K-1…K-9, Launcher A synchronisation (decisions `D-LA-04`…`D-LA-11`), checks and publication (in Polish).
- `audits/COLOR-SYSTEM-1.1-UPDATE-REPORT.md` — Color System 1.1: the three accent values of decision D-24 (closing `TBD-C01`…`TBD-C03`), kept 1.0 artefact, validator and test changes (in Polish).
- `audits/COLOR-SYSTEM-1.2-UPDATE-REPORT.md` — Color System 1.2: new `state.hover` and `state.pressed` values and the `state.indicator` token (decision D-25), kept 1.1 and 1.0 artefacts, validator, test and control-mapping changes, known limitations (in Polish).
- `audits/COLOR-SYSTEM-1.3-UPDATE-REPORT.md` — Color System 1.3: Dark `accent.pressed` reaching 4.5:1 with `accent.foreground`, the `border.control` token for functional control boundaries and the text rule on state surfaces (decision D-26), kept 1.2, 1.1 and 1.0 artefacts, validator, test and control-mapping changes (in Polish).
- `audits/COLOR-SYSTEM-1.4-UPDATE-REPORT.md` — Color System 1.4: the `surface.scrim` token for modal dimming (decision D-27, closes TBD-C04), kept 1.3 and earlier artefacts, validator and test changes (in Polish).
