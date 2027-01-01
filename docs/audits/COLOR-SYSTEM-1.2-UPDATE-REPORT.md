# Raport — aktualizacja Tuxon Color System 1.2

**Data:** 2026-12-31
**Podstawa:** decyzja Michała Mazura (Project Owner) z 2026-12-31, podjęta po ocenie wizualnej w TuxonUI Gallery, zapisana jako `D-25`
**Charakter:** kontrolowana aktualizacja tokenów stanów interakcji i dokumentacji. Wartości spoza zakresu D-25, typografia i geometria bez zmian.

## 1. Zakres zmian

| Token | Modern Light | Dark Elegant | Wcześniej (1.1) |
|---|---|---|---|
| `state.hover` | `#C4DDF7` | `#365979` | `#E8F1FA` / `#29425F` |
| `state.pressed` | `#ACCEF0` | `#42668A` | `#DCEAF8` / `#304B6A` |
| `state.indicator` (nowy) | `#185FA8` | `#91CCFA` | — |

- **Cel `state.hover` / `state.pressed`:** podświetlenie w wersji 1.1 było praktycznie niewidoczne (tło stanu wobec `surface.base`: Light 1.14:1, w nawigacji `background.secondary` 1.02:1). W 1.2: Light 1.40:1 (nawigacja 1.25:1), Dark 1.98:1 (nawigacja 2.13:1).
- **Rola `state.indicator`:** kolor wskaźników zaznaczenia i fokusu rysowanych **na neutralnych powierzchniach stanów** selected, hover i pressed. W TuxonUI: pasek zaznaczenia i pierścień fokusu wewnątrz wiersza `ItemDelegate`. Nie zastępuje `accent.primary` ani `state.focus`; nie jest używany na wypełnieniach akcentowych ani destrukcyjnych.

Bez zmian: wszystkie pozostałe wartości 1.1 (sprawdza walidator i suma kontrolna palety), struktura semantyczna i format JSON (D-14, D-15), manifest TBD (14 pozycji otwartych, 3 zamknięte).

## 2. Wersjonowanie

| Artefakt | Wersja | Stan |
|---|---|---|
| `tokens/tuxon-color-tokens-1.2.json` | `1.2.0` | **nowe źródło prawdy** (D-15); 42 tokeny w każdym motywie (40 nieprzezroczystych + 2 glass) |
| `tokens/tuxon-color-tokens-1.1.json` | `1.1.0` | **zachowany bajtowo bez zmian**; SHA-256 `490eba80e659c7b29d829d803bab694374d227bd064c49ee9c27f3333e609d47` |
| `tokens/tuxon-color-tokens-1.0.json` | `1.0.0` | **zachowany bajtowo bez zmian**; SHA-256 `c0f17aba7da71406cddfce383a0fb8fc8bace82491ad4e0907149c532011c152` |

Wersja 1.2 **nie jest** nadzbiorem 1.1 z identycznymi wartościami: zmienia cztery wartości. Walidator dopuszcza wyłącznie zmiany wymienione w D-25 (stara i nowa wartość) i zgłasza błąd przy każdej innej zmianie. Biblioteka TuxonUI używa 1.2. Konsumenci przypięci do 1.1 lub 1.0 nie muszą niczego zmieniać.

## 3. Zmienione pliki

| Obszar | Pliki | Zmiana |
|---|---|---|
| tokeny | `docs/design-language/color/tokens/tuxon-color-tokens-1.2.json` | nowy plik: 1.1 + D-25 |
| specyfikacje | `COLOR-SYSTEM.md`, `COLOR-TOKENS.md`, `COLOR-ACCESSIBILITY.md`, `ADAPTIVE-GLASS.md` | wersja 1.2; decyzja D-25; tabela stanów i liczności (40 + 2); macierz kontrastu przeliczona, nowa kategoria **K** (`state.indicator`); R-08 zaktualizowane, nowe **R-10** |
| walidator | `tools/validate_color_tokens.py`, `tools/test_validate_color_tokens.py` | źródło 1.2; kontrola `legacy`: pliki 1.1 i 1.0 zachowane, każda wartość 1.0 identyczna w 1.1, każda wartość 1.1 identyczna w 1.2 poza listą D-25; zabezpieczenie palety 1.2 (84 wpisy, SHA-256 `bfdd01c4…289d4164`); 64 testy |
| generator i biblioteka | `CMakeLists.txt`, `tools/tokens/tests/test_generate_tokens.py`, `tests/auto/tst_tokens.cpp`, `tests/qml/tst_foundation.qml` | źródło 1.2; 42 tokeny; wersja `1.2.0` |
| styl | `src/style/ItemDelegate.qml` | pasek zaznaczenia i pierścień fokusu w wierszu: `state.indicator` (wcześniej `accent.primary` / `state.focus`); geometria bez zmian |
| testy stylu | `tests/style/tst_style.qml`, `tests/style/tst_state_matrix.qml` (nowy), `tests/CMakeLists.txt` | mapowanie wskaźników, przypadek selected + pressed; macierz stanów `tst_style_states` |
| kontrola instalacji | `tests/install/install_check.cpp` | odczyt wypełnienia przycisku przez alias `background.fill` (§6) |
| dokumentacja | `CONTROLS-P0.md`, `docs/library/STYLE.md`, `FOUNDATION-API.md`, `ARCHITECTURE.md`, `COMPONENTS.md`, `PACKAGING-AND-LICENSING.md`, `FOUNDATION-TOKENS.md`, `TYPOGRAPHY-SYSTEM.md`, `README.md`, `docs/README.md`, `gallery/qml/ColorsPage.qml` | odwołania do bieżącej wersji 1.2; mapowanie `ItemDelegate`; otwarte kwestie |

Historyczne raporty w `docs/audits/` i opisy zakończonych etapów w roadmapie pozostały bez zmian.

## 4. Kontrast

Obliczenia walidatora (`validate_color_tokens.py --matrix`), 170 wierszy macierzy:

| Para | Light | Dark | Próg | Wynik |
|---|---|---|---|---|
| `text.primary` na `state.hover` / `state.pressed` | 10.73 / 9.17 | 6.82 / 5.58 | 4.5 | PASS |
| `text.secondary` na `state.hover` / `state.pressed` | 4.29 / 3.67 | 4.54 / 3.72 | 4.5 | **FAIL** (Light obie, Dark pressed) — R-10 |
| `state.indicator` na `state.selected` / `hover` / `pressed` | 5.35 / 4.64 / 3.96 | 6.13 / 4.27 / 3.49 | 3.0 | PASS |
| `state.indicator` na `background.secondary` / `surface.base` | 5.80 / 6.48 | 9.10 / 8.46 | 3.0 | PASS |
| `state.indicator` na `accent.primary` / `hover` / `pressed` | 1.42 / 1.27 / 1.00 | 1.80 / 1.47 / 2.65 | 3.0 | FAIL — dlatego nie jest tam stosowany |
| `state.indicator` na `status.error` / `status.error.surface` | 1.07 / 5.54 | 1.36 / 7.57 | 3.0 | na wypełnieniu błędu FAIL, na powierzchni PASS |

W wersji 1.1 w TuxonUI wskaźniki na powierzchniach stanów nie spełniały 3:1 w jednym miejscu: Dark pasek zaznaczenia na `state.pressed` 2.90:1. Z wartościami hover/pressed 1.2, a bez `state.indicator`, byłoby 6 przypadków poniżej 3:1 (najniżej 1.94:1). Z `state.indicator`: wszystkie ≥ 3.49:1.

## 5. Testy

| Kontrola | Wynik |
|---|---|
| walidator Color System | PASS=13, WARNING=0, FAIL=0 |
| testy walidatora | 64/64 OK |
| ctest biblioteki (24 testy, w tym `tst_style`, `tst_style_hover`, `tst_style_states`, walidatory, generator, qmllint, AOT, literały kolorów) | 24/24 PASS |
| macierz stanów `tst_style_states` (Button, ToolButton, ItemDelegate; `surface.base` i nawigacja; Light i Dark) | 22/22 PASS |
| trwałość hover `tst_style_hover` (wskaźnik nad kontrolką 10 s, wejście `motion.fast`, wyjście `motion.normal`, pressed natychmiast, reduced motion, kontrolki nieaktywne) | PASS |
| kontrola instalacji (prywatny prefiks, moduł, styl, Gallery) | PASS |
| REUSE | zgodne |
| `git diff --check` | czysto |

Kontrast obliczony dla pary tokenów nie dowodzi zgodności renderowanej kontrolki z WCAG. Testy stylu mierzą kolory na wyrenderowanych pikselach (offscreen); walidacja w środowisku docelowym pozostaje `NOT VALIDATED` (V-10).

## 6. Ograniczenia i kwestie otwarte

- **R-10 (nowe):** `text.secondary` traci AA na Light `state.hover` / `state.pressed` i Dark `state.pressed`. Kontrolki P0 używają na tych stanach `text.primary`. Decyzja należy do Project Ownera (`M55.3-Q-06`).
- **Nadal otwarte, bez zmian w tej aktualizacji:** R-03 (Dark `accent.foreground` na `accent.pressed` 3.79:1), R-04 (granice kontrolek w Light poniżej 3:1), brak tokenów cieni i elewacji (`VB-TBD-05`), krycie `surface.backdrop` i przyciemnienie pod popupem modalnym (`TBD-C04`), powierzchnia odwrócona (`TBD-C05`), opóźnienie dymka; pozostałe R-xx i pozycje TBD.
- **R-08:** tło stanu nadal nie osiąga 3:1 wobec powierzchni (Light 1.21–1.64, Dark 1.38–2.42). Stan selected wyraża dodatkowo pasek `state.indicator`.
- **Kontrola instalacji:** po wprowadzeniu warstw hover w tle przycisków odczyt `background.children[0]` w `install_check.cpp` wskazywał warstwę zamiast wypełnienia (fałszywy FAIL). Poprawiono odczyt na alias `background.fill`; zachowanie stylu bez zmian.

## 7. Zgodność wizualna (D-VC-01)

Kolory wyłącznie z tokenów (0 literałów), czasy animacji z Foundation Tokens, typografia i geometria bez zmian; zmienione wartości i nowa rola wynikają z decyzji D-25. Odstępstw nie wprowadzono.
