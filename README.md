# TuxonUI

TuxonUI is the user interface library of the Tuxon ecosystem. It will become the shared visual and component foundation for **Tuxon Desktop Environment (TDE)** and for applications built for Tuxon.

> **Status: M54 — Foundation.** TuxonUI is **not yet a usable library**. This repository currently contains research and design documentation only. There is no QML module, no component and no stable API yet.

## Role in the Tuxon ecosystem

- **Tuxon Desktop Environment** — the shell surfaces (panel, launcher, quick settings, notifications, OSD, lock screen, settings) will gradually adopt TuxonUI.
- **Tuxon applications** — system tools and future Tuxon apps will use the same components and visual language, so that the desktop and its applications look and behave consistently.

Integration with Tuxon Desktop takes priority over broad portability.

## Technology

- **Qt 6 / Qt Quick / QML** as the UI technology. Qt Widgets is not the basis of TuxonUI.
- C++ for logic and performance-sensitive parts; QML for presentation.
- Target environment: **Wayland + Wayfire**, **Debian 13 Trixie** as the base platform.
- **No dependency on KDE Plasma, KWin or KDE Frameworks.**

TuxonUI is planned to provide both:

- its own `Tuxon*` QML components, and
- its own **Qt Quick Controls 2 style**, so that standard Qt Quick controls follow the Tuxon look.

## Tuxon Design Language (TDL)

The **Tuxon Design Language (TDL)** — colours, typography, spacing, corner radii, surfaces, elevation, motion, interaction states and effect quality levels — is part of TuxonUI and lives in this repository. TDL defines *what* the interface looks and behaves like; the TuxonUI library implements it.

## Roadmap

| Milestone | Scope |
|---|---|
| **M54 — TuxonUI Foundation** | audits of existing solutions, inventory of the current TDE UI, TDL design, library architecture and dependency analysis |
| **M55 — TuxonUI Core Components** | first working QML component library |
| **M56 — Tuxon Desktop Visual Integration** | gradual integration of TuxonUI into existing TDE surfaces |
| **M57 — Tuxon UI Applications Foundation** | foundation for future Tuxon applications |

## Documentation

See [`docs/`](docs/README.md). Completed so far:

- [M54 Task 1 — LingmoUI technical audit](docs/research/M54/LINGMOUI-AUDIT.md) (in Polish)
- [Tuxon Color System 1.0](docs/design-language/color/COLOR-SYSTEM.md) — colour architecture, tokens (JSON source of truth), Adaptive Glass, system colour scheme, accessibility (in Polish)
- [Launcher A — App Center](docs/design-language/components/LAUNCHER-APP-CENTER.md) — concept document for the Tuxon Launcher, variant A (App Center), with approved decisions on placement, default width and column proportions and a list of open questions. Not yet an approved component specification (in Polish)

## License

**No license has been chosen yet.** See [`LICENSE`](LICENSE).
