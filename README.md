# TuxonUI

TuxonUI is the user interface library of the Tuxon ecosystem. It will become the shared visual and component foundation for **Tuxon Desktop Environment (TDE)** and for applications built for Tuxon.

> **Status: TuxonUI 0.1.0 — first release (M55 — Core Components, accepted).** The release contains `libTuxonUI` (typed design tokens, theme, typography and effects runtimes) and three QML modules: `Tuxon.UI` (foundation: `Theme`, `Typography`, `Effects`, `Surface`, `FocusIndicator`, `Separator`, `Icon`), `Tuxon.UI.Style` (a Qt Quick Controls style for the P0 and P1 controls, with a token-based fallback palette for other standard controls) and `Tuxon.UI.Components` (ListHeader, Card, PageHeader, Section, NavigationItem, NavigationSidebar, SearchField, SegmentedControl, InfoBanner, EmptyState, ErrorState, LoadingState, StatusIndicator); Light, Dark and System; Color System 1.4, Foundation Tokens 1.0 and Typography System 1.0; TuxonUI Gallery (`gallery/`). All 37 P0 and P1 items of the M55 scope are implemented. Debian packages for Debian 13: `libtuxonui0`, `qml6-module-tuxon-ui`, `libtuxonui-dev`, `tuxonui-tokens`, `tuxonui-gallery`. Release information and known limitations: [docs/releases/TUXONUI-0.1.0.md](docs/releases/TUXONUI-0.1.0.md); building and installation: [docs/library/INSTALL.md](docs/library/INSTALL.md). Version 0.x: the API is not stable. API: [docs/library/FOUNDATION-API.md](docs/library/FOUNDATION-API.md), style and Gallery: [docs/library/STYLE.md](docs/library/STYLE.md), components: [docs/library/COMPONENTS-API.md](docs/library/COMPONENTS-API.md) (in Polish). The design documentation is in `docs/`.

## Role in the Tuxon ecosystem

- **Tuxon Desktop Environment** — the shell surfaces (panel, launcher, quick settings, notifications, OSD, lock screen, settings) will gradually adopt TuxonUI.
- **Tuxon applications** — system tools and future Tuxon apps will use the same components and visual language, so that the desktop and its applications look and behave consistently.

Integration with Tuxon Desktop takes priority over broad portability.

## Technology

- **Qt 6 / Qt Quick / QML** as the UI technology. Qt Widgets is not the basis of TuxonUI.
- C++ for logic and performance-sensitive parts; QML for presentation.
- Target environment: **Wayland + Wayfire**, **Debian 13 Trixie** as the base platform.
- **No dependency on KDE Plasma, KWin or KDE Frameworks.**

TuxonUI provides both:

- its own QML components (`Tuxon.UI.Components`), and
- its own **Qt Quick Controls 2 style**, so that standard Qt Quick controls follow the Tuxon look.

## Visual consistency principle

**Tuxon's visual consistency is a non-negotiable design principle** (Project Owner decision `D-VC-01`, binding). Tuxon is one visually coherent environment, whatever technology an application is built with. See the [Visual Consistency Principle](docs/design-language/VISUAL-CONSISTENCY-PRINCIPLE.md) (in Polish). It is the single governing document: it defines the integration levels (Native, Integrated, Compatible) and says that deviations need an explicit justification and the Project Owner's approval.

## Tuxon Design Language (TDL)

The **Tuxon Design Language (TDL)** is the technology-independent visual standard of the whole Tuxon ecosystem. It covers colours, typography, iconography, spacing, corner radii, surfaces, components, window decorations, motion, effects, accessibility and interaction rules. TDL lives in this repository. TDL defines *what* the interface looks like and how it behaves. TuxonUI is its reference native implementation in Qt 6/QML.

## Roadmap

| Milestone | Scope |
|---|---|
| **M54 — TuxonUI Foundation** | audits of existing solutions, inventory of the current TDE UI, TDL design, library architecture and dependency analysis |
| **M55 — TuxonUI Core Components** | first working QML component library — **accepted; TuxonUI 0.1.0** |
| **M56 — Tuxon Desktop Visual Integration** | gradual integration of TuxonUI into existing TDE surfaces |
| **M57 — Tuxon UI Applications Foundation** | foundation for future Tuxon applications |
| **TuxonUI — Cross-Toolkit Visual Integration** (after M55; milestone number to be assigned) | visual integration of applications built with other toolkits: GTK2/GTK3/GTK4 themes, a Qt Widgets style, libadwaita integration, shared icon and cursor themes, TDE Appearance Service integration, Flatpak applications, window decorations within each toolkit's limits, visual consistency tests. Planned, not yet approved for implementation |

## Documentation

See [`docs/`](docs/README.md). Completed so far:

- [Visual Consistency Principle](docs/design-language/VISUAL-CONSISTENCY-PRINCIPLE.md) (`D-VC-01`) — the binding, ecosystem-wide principle of visual consistency (in Polish)
- [Tuxon Color System 1.4](docs/design-language/color/COLOR-SYSTEM.md) — colour architecture, tokens (JSON source of truth), Adaptive Glass, system colour scheme, accessibility (in Polish)
- [P0 controls](docs/design-language/components/CONTROLS-P0.md) and [P1 components](docs/design-language/components/COMPONENTS-P1.md) — state-to-token maps (in Polish)
- [Launcher A — App Center](docs/design-language/components/LAUNCHER-APP-CENTER.md) — concept document for the Tuxon Launcher, variant A (App Center), with approved decisions on placement, size and column proportions (synchronised with the Launcher A acceptance in Tuxon Desktop) and a list of open questions. Not yet an approved component specification (in Polish)

## Contributing

Bug reports and feature proposals are welcome. External code is not accepted until the rules for granting rights to contributions are settled; see the [licensing policy, §7](docs/LICENSING-POLICY.md#7-kontrybucje-zewnętrzne) (in Polish).

## License

Copyright © 2026 Michał Mazur (TuxonLabs)

TuxonLabs is the brand under which the Tuxon products are developed, not a separate legal entity.

Different kinds of material have different licenses (Project Owner decision PO-2):

| Material | License |
|---|---|
| Design tokens (JSON), code examples, demo applications, repository tools | MIT |
| Documentation and specifications | CC-BY-4.0 |
| QML component library, its C++ code, Qt Quick Controls 2 style (from M55) | LGPL-3.0-or-later |

Applications that use TuxonUI, including closed-source ones, may keep their own license as long as they meet the conditions of the LGPL. The licenses grant no rights to the Tuxon name or logos.

The license of each file is given in its header or in [`REUSE.toml`](REUSE.toml), following the [REUSE](https://reuse.software/) specification; the texts are in [`LICENSES/`](LICENSES/). See [`LICENSE`](LICENSE) and the [licensing policy](docs/LICENSING-POLICY.md) (in Polish).
