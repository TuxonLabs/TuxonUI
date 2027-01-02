# TuxonUI 0.1.0

TuxonUI 0.1.0 is the first release of the TuxonUI library. It is the native Qt 6 / QML implementation of the Tuxon Design Language (TDL), made for Tuxon Desktop Environment and for applications built for Tuxon. It closes milestone M55 — TuxonUI Core Components.

Version 0.x means that the API is not stable yet: minor versions may change it ([architecture §5.3](../architecture/ARCHITECTURE.md), in Polish).

## What the release contains

**Library and QML modules**

| Module | Contents |
|---|---|
| `libTuxonUI.so.0` (C++) | typed design tokens, theme runtime, typography, effects runtime; `TuxonUI::initializeStyle()` |
| `Tuxon.UI` | foundation: `Theme`, `Typography`, `Effects`, `Surface`, `FocusIndicator`, `Separator`, `Icon` |
| `Tuxon.UI.Style` | Qt Quick Controls style for the P0 and P1 controls, with a token-based fallback palette for the other standard controls |
| `Tuxon.UI.Components` | ListHeader, Card, PageHeader, Section, NavigationItem, NavigationSidebar, SearchField, SegmentedControl, InfoBanner, EmptyState, ErrorState, LoadingState, StatusIndicator |

- All 37 P0 and P1 items of the approved M55 scope are implemented ([components](../architecture/COMPONENTS.md), in Polish).
- The P0 controls cover eight basic controls. The P1 controls add CheckBox, Switch, Slider, ComboBox, Dialog, Menu, ProgressBar and BusyIndicator.

**Theme**
- Light and Dark.
- System mode follows the XDG desktop portal (`org.freedesktop.portal.Settings`). Without a portal that provides it, the library uses Light and reports why.

**Design foundations**
- Tuxon Color System 1.4.
- Foundation Tokens 1.0.
- Typography System 1.0: Selawik as the interface font, with Noto Sans and the system font as fallbacks. The font itself is not part of TuxonUI.
- Adaptive Glass: Opaque surfaces always. Tinted appears only when the environment reports a transparency capability. Nothing depends on blur.

**Accessibility**
- Roles, names and states for assistive technology.
- Keyboard operation and visible focus.
- InfoBanner Warning and Error messages are announced when they appear.
- Navigation entries can be activated through accessibility actions.

**TuxonUI Gallery**
- A demonstration application with every control and component in all states, in Light and Dark.
- It includes an example application and text and Qt scaling.
- It is installable as a desktop application.

## Debian packages

| Package | Purpose |
|---|---|
| `libtuxonui0` | C++ runtime |
| `qml6-module-tuxon-ui` | QML modules (`Tuxon.UI`, `Tuxon.UI.Style`, `Tuxon.UI.Components`) |
| `libtuxonui-dev` | headers and CMake package (`find_package(TuxonUI 0.1)`) |
| `tuxonui-tokens` | design-token JSON files for tools outside QML |
| `tuxonui-gallery` | TuxonUI Gallery |

- Version `0.1.0-1`, built for Debian 13 (trixie), amd64 (`tuxonui-tokens`: all).
- An application needs only `libtuxonui0` and `qml6-module-tuxon-ui`.
- Building and installation: [INSTALL](../library/INSTALL.md) (in Polish).
- The packages are attached to the GitHub release. There is no APT repository yet.

## Platform

- Debian 13 with Qt 6.8, Wayland and Wayfire.
- No dependency on KDE Plasma, KWin or KDE Frameworks.

## Verification

The release was checked by an independent final audit ([summary](../audits/TUXONUI-0.1.0-RELEASE-AUDIT-SUMMARY.md)):
- a clean Debian 13 build with all tests passing;
- isolated installation, upgrade and removal tests;
- accessibility checks of the changed components;
- Gallery visual regression against the reference images;
- REUSE compliance;
- lintian without errors.

The library also ran on the target desktop (Wayfire 0.11) with application scaling from 100% to 200%.

The official packages are built from the sources of tag `v0.1.0`.

## Known limitations

- Not validated in this release:
  - the Orca screen reader;
  - compositor output scaling and monitors of different density;
  - the Appearance portal interface of the desktop;
  - real compositor blur.

  Accessibility signals were checked at the AT-SPI level.
- Qt 6.8 limitations:
  - heading levels are not exposed to assistive technology;
  - ProgressBar has no value interface;
  - the Slider range is not reported.
- The style uses private Qt Quick Templates API. The QML module depends on the exact Qt version (`qt6-declarative-private-abi`) and must be rebuilt when Debian's Qt changes.
- The binary packages are not claimed to be bit-for-bit reproducible.
- The release artifacts are not cryptographically signed; verify them with `SHA256SUMS`.
- No claim of full WCAG conformance is made. The contrast rules of Color System 1.4 are documented per token.

## Licenses

- Library: LGPL-3.0-or-later.
- Tokens, tests, tools and Debian packaging: MIT.
- Documentation: CC-BY-4.0.
- Details: [licensing policy](../LICENSING-POLICY.md) (in Polish).
