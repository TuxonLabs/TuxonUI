# Visual Baseline 1.0 — raport z dokumentowania

**Data:** 2026-12-18
**Zakres:** dokumentacja Visual Baseline 1.0 (TDL), bez implementacji
**Status wyniku:** PROPOZYCJA do akceptacji Project Ownera

## 1. Pliki utworzone i zmienione

| Plik | Operacja | Zawartość |
|---|---|---|
| `docs/design-language/VISUAL-BASELINE.md` | utworzony | cel i filozofia, kierunek D2, kompozycja, ikony/typografia/kształt (zasady bez wartości), Light/Dark, opis dziewięciu powierzchni (§6), relacje (§7), responsywność, multi-monitor i zależności integracyjne D-INT-01…07 (§8), kwestie otwarte VB-TBD-01…12 (§9), kryteria akceptacji (§10) |
| `docs/design-language/VISUAL-SURFACES.md` | utworzony | role powierzchni (background, base, raised, overlay, inset, backdrop) → tokeny semantyczne; model głębi L0–L5; materiały Opaque/Tinted/Full Glass i ich stosowanie; macierz materiałów per powierzchnia; tapeta jako podłoże; stany interakcji |
| `docs/design-language/VISUAL-REFERENCE-MAPPING.md` | utworzony | pearOS, WildOS, Fluent: wzorzec / adaptacja / czego nie kopiujemy / przekształcenie; mapowanie inspiracji na powierzchnie; VB-TBD-13 |
| `docs/README.md` | zmieniony | status `design-language/`, wpis Visual Baseline 1.0, wpisy audytów (ten raport oraz brakujący dotąd `COLOR-SYSTEM-1.0-RE-AUDIT.md`) |
| `docs/audits/VISUAL-BASELINE-1.0-REPORT.md` | utworzony | ten raport |

Nie zmieniono: żadnego pliku w `docs/design-language/color/` (dokumenty, JSON, narzędzia), `README.md`, repozytorium TDE.

**Analiza duplikatów.** W repozytorium nie było dokumentu o zakresie Visual Baseline ani systemu powierzchni. Materiały pokrewne zostały wykorzystane jako źródła, a nie zduplikowane:

- Color System 1.0 — przywoływany przez odnośniki do tokenów i kontraktów, bez kopiowania tabel wartości;
- nieśledzona lokalna inwentaryzacja M54 Task 2 (`docs/TUXON-UI-INVENTORY.md`) — źródło stanu TDE;
- TDE `docs/TUXON_UI_GUIDELINES_0.1.md` (commit `edb28a7`, odczyt tylko do odczytu) — stan obecny, traktowany jako opis historyczny, nie norma.

Nieśledzone audyty `docs/audits/TDL-*.md` nie były podstawą (część jest nieaktualna względem Color System 1.0).

## 2. Przyjęte zasady (podsumowanie)

1. Reguły pierwszeństwa: czytelność i dostępność > przewidywalność (Windows-first) > spójność > efekt. Estetyka jest własna.
2. Kierunek D2 przełożony na konkretne reguły (tabela VB §3). Akcent wyłącznie dla stanów aktywnych, wybranych i akcji głównych.
3. Kompozycja: jedna treść główna na powierzchnię, trzy stopnie hierarchii, grupowanie powierzchnią, rozwijanie w miejscu, wspólna siatka.
4. Powierzchnie: sześć ról → tokeny `background.*` / `surface.*`. Raised i inset tylko wewnątrz base lub overlay. Jeden overlay naraz. Kierunek głębi zależy od motywu, nie od komponentu.
5. Głębia: poziomy L0–L5 (pulpit, okna/panel, elementy, overlay, komunikaty, blokada). Bez cieni do czasu tokenów Elevation.
6. Materiały: najpierw Opaque. Glass tylko na panelu, overlay i komunikatach. Raised i inset na glass pozostają nieprzezroczyste. Do decyzji R-06/R-07 tekst na glass tylko `text.primary`. Glass nie przenosi stanu. Overview, Display Settings i karta Lock Screen są w 1.0 wyłącznie Opaque.
7. Light/Dark: jedna struktura, różne wartości tokenów. Projekt nie może zakładać „raised = jaśniej” ani białego tekstu na akcencie.
8. Responsywność: rozmiar jako ułamek outputu z limitem, kolumny i przewijanie zamiast skalowania tekstu, jednostki niezależne od gęstości, obsługa skalowania tekstu.
9. Dostępność: cele ≥ 24×24 px, widoczny fokus, stan nie tylko kolorem, nazwy dostępności. Brak deklaracji zgodności dla elementów niezweryfikowanych.

## 3. Mapowanie dziewięciu powierzchni

| # | Powierzchnia | Treść główna | Rola / poziom | Materiał | Kluczowe zależności i kwestie otwarte |
|---|---|---|---|---|---|
| 1 | Desktop / Wallpaper | tapeta | L0 | n/d | D-INT-01; VB-TBD-01, 02, 06 |
| 2 | Panel / Taskbar | trzy strefy: start/przegląd, zadania, status/zegar | base, L1 | Opaque + Tinted/Full Glass | VB-TBD-07, 08 |
| 3 | Launcher / Start | wyszukiwanie + siatka aplikacji | overlay, L3 | Opaque + Tinted/Full Glass | D-INT-02, 03; VB-TBD-04, 09 |
| 4 | Overview | miniatury obszarów roboczych i okien | overlay, L3 | Opaque | cele 12×12 px poniżej 24 px; TBD-C04 |
| 5 | Quick Settings | kafle + suwaki + sesja | overlay, L3 | Opaque + Tinted/Full Glass | D-INT-02, 03; VB-TBD-04 |
| 6 | Notifications | karta: tytuł, treść, akcje | base, L4 | Opaque (glass z treścią po R-06/R-07) | D-INT-05; VB-TBD-08, 10 |
| 7 | Lock Screen | zegar + karta odblokowania | L5 | Opaque; glass tylko nad własną sceną | VB-TBD-11 |
| 8 | Audio OSD | pasek poziomu | base, L4 | Opaque + Tinted/Full Glass | D-INT-05; VB-TBD-08 |
| 9 | Display Settings | kanwa układu monitorów | background + base (okno) | Opaque | VB-TBD-12 |

Kolejność w VB §6 jest zgodna ze zleceniem, z wyjątkiem zamiany miejscami Lock Screen (6.7) i Audio OSD (6.8).

## 4. Kwestie nierozstrzygnięte

- **Visual Baseline:** VB-TBD-01…13. Lista i uzasadnienia: VB §9, VISUAL-REFERENCE-MAPPING §6. Najważniejsze dla dalszych prac:
  - VB-TBD-05 — wartości Typography/Geometry/Elevation/Motion (następny etap);
  - VB-TBD-01 — właściciel tapety (decyzja TDE);
  - VB-TBD-04 — zakotwiczenie Launchera i Quick Settings przy panelu (decyzja TDE);
  - VB-TBD-08 — fokus i dostępność powierzchni bez fokusu (kontrakt TDE).
- **Zależności integracyjne TDE:** D-INT-01…07 (VB §8.3). Opisane, nie rozwiązane.
- **Color System (pozostają otwarte, bez zmian):** TBD-G01 (kolor Opaque Surface), TBD-G04, TBD-G05, TBD-G06, TBD-C01…C05, TBD-M01, TBD-V01; rekomendacje R-01…R-09.

## 5. Zgodność z Color System 1.0

- Nie wprowadzono żadnej wartości koloru. Dokumenty Visual Baseline nie zawierają wartości HEX.
- Używane są wyłącznie istniejące tokeny semantyczne (`background.*`, `surface.*`, `text.*`, `accent.primary`, `accent.foreground`, `state.*`, `status.*`, `border.*`, `glass.*`). Tokeny bez wartości w jednym z motywów (`TBD-C01`…`C05`) nie są używane, z wyjątkiem `surface.backdrop` z jawnym odwołaniem do `TBD-C04`.
- Respektowane: model Light/Dark/System (D-7, D-11, §5), obowiązkowy Opaque Surface i opcjonalne warianty Adaptive Glass (D-17, D-18), ograniczenia tekstu na glass (COLOR-ACCESSIBILITY §4.3), izolacja TuxonUI (D-16).
- Brak deklaracji zgodności WCAG dla elementów niezweryfikowanych — kontrast panelu i OSD oznaczony **NOT VALIDATED**.
- Pliki Color System nie zostały zmienione. Weryfikacja: walidator `PASS=13 WARNING=0 FAIL=0`, testy `52 OK` (§7).

## 6. Brak zmian w kodzie i architekturze TDE

Repozytorium TDE (`../tuxon-desktop-environment`, commit `edb28a7`) było wyłącznie czytane: dokumenty guidelines, konfiguracja Wayfire, fragmenty QML.

Nie powstał żaden kod QML, C++, styl QQC2, tokeny Typography/Geometry/Motion, komponenty, animacje ani efekty. Kontrakty `outputId`, layer-shell, lifecycle, lock screen/PAM i integracja z Wayfire są opisane jako stan zastany.

Nie wykonano commit ani push.

## 7. Weryfikacja

| Kontrola | Wynik |
|---|---|
| walidator Color System (`validate_color_tokens.py`) | `PASS=13 WARNING=0 FAIL=0`, exit 0 |
| testy walidatora (`test_validate_color_tokens.py`) | `Ran 52 tests — OK` |
| odnośniki i kotwice w `README.md` i `docs/**/*.md` | 87 odnośników względnych, 0 niedziałających |
| wartości HEX w nowych dokumentach i raporcie | brak |
| zmiany w `docs/design-language/color/` (`git diff`) | brak |

## 8. Rekomendacja dotycząca następnego etapu

Po akceptacji Visual Baseline 1.0:

1. Project Owner rozstrzyga lub akceptuje jako otwarte VB-TBD-01…13. Decyzje zależne od TDE (VB-TBD-01, 04, 08, 11) warto przekazać do planowania TDE jako zależności, bez zmiany obecnych kontraktów.
2. **Następny etap (wymaga osobnej akceptacji):** specyfikacja pozostałych tokenów TDL — Typography, Geometry (spacing, radius, rozmiary celów, focus ring), Elevation, Motion — w tym samym modelu co Color System (JSON jako źródło prawdy, walidator). Visual Baseline dostarcza wymagania jakościowe; ten etap nada im wartości.
3. Następnie architektura motywów QML i specyfikacja Core Components. Rozstrzygnięcie TBD-G01 (kolor Opaque Surface) jest warunkiem wstępnym dla każdej powierzchni z glass.
4. Pierwsza powierzchnia referencyjna do weryfikacji Visual Baseline: Audio OSD (zgodnie z rekomendacją inwentaryzacji), potem Notification Popup.

Nie rozpoczęto żadnego z tych etapów.
