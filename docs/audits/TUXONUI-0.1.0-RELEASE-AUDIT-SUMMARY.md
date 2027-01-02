# TuxonUI 0.1.0 — release audit summary

Date: 2027-01-02. Scope: the Debian packaging and accessibility work of M55.5 and M55.5A, a final regression check of M55.1–M55.4, and readiness for the 0.1.0 release.

The final independent audit found the following acceptable for the first release:
- the Debian package set and the installation model;
- the packaging of the public API;
- TuxonUI Gallery;
- the accessibility changes;
- licenses;
- conformance with the visual consistency principle (D-VC-01).

Verdict: **pass with conditions**. The conditions are procedural. They are listed below.

## Independent results

| Check | Result |
|---|---|
| clean Debian 13 build (all tests of the package build) | 28/28 |
| isolated package validation: installation, independent consumer, CMake `find_package`, removal of the development packages and the Gallery, Light/Dark/System, explicit other style, SVG support without recommended packages, reinstall, upgrade, purge, library replacement | 69/69 |
| accessibility checks of the components (InfoBanner announcements, NavigationSidebar activation) | 12/12 |
| Gallery visual regression, no reference updates | 24/24 |
| REUSE | 239/239 |
| lintian | no errors |

Findings:
- The packages have the correct SONAME (`libTuxonUI.so.0`).
- The packages contain no RPATH/RUNPATH and no host paths.
- The copyright file is DEP-5 and consistent with REUSE.
- An ordinary application needs neither the development package, nor the Gallery, nor the token package.

The library-replacement test passed. The same application binary loaded a modified library with the same SONAME and then the original again. This confirms the replaceability required by the LGPL. It is not a general ABI guarantee for future changes.

## Limits of the evidence

- Not validated in the first release:
  - the Orca screen reader;
  - compositor output scaling;
  - the Appearance portal interface;
  - real compositor blur.

  Accessibility signals (announcements, actions) were confirmed at the AT-SPI level on Wayfire 0.11. That is not a screen-reader test.
- Documented constraints:
  - the accessibility limitations of Qt 6.8 (heading levels, ProgressBar value, Slider range);
  - the dependency on the private Qt Quick Templates ABI, which requires a rebuild when Qt changes.
- An independent rebuild was functionally identical but not bit-for-bit identical for every binary package. Full bit-for-bit reproducibility is not claimed.

## Conditions before publication

1. The Project Owner approves tag `v0.1.0`.
2. The official source archive and packages are built from that tag, so that sources, documentation and binaries form one release.
3. The private Qt ABI dependency is kept, and the packages are rebuilt when Qt changes.
4. The checks that were not validated stay marked as such in the release information.

The release candidate that was audited is not itself the published release.
