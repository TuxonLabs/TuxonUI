# TuxonUI 0.1 — fundamenty (M55.2): API i mapowanie tokenów

Status: **odebrane przez Project Ownera** (M55.2 ACCEPTED, 2026-12-31). Wersja biblioteki 0.x: API nie jest stabilne ([architektura §5.3](../architecture/ARCHITECTURE.md#53-wersjonowanie)).

Dokument opisuje publiczne API modułu `Tuxon.UI` i biblioteki `libTuxonUI` w zakresie M55.2. Styl Qt Quick Controls (M55.3) opisuje [STYLE](STYLE.md). Komponenty P1 powstaną w kolejnych etapach.

## 1. Budowanie i instalacja

```sh
cmake -S . -B build -DCMAKE_INSTALL_PREFIX="$HOME/tuxonui-prefix"
cmake --build build
ctest --test-dir build --output-on-failure
cmake --install build
```

- Wymagania: Qt 6.8 (Core, Gui, Qml, Quick, QuickControls2, QuickTemplates2, DBus), CMake 3.21, Python 3.11 (biblioteka standardowa), kompilator C++20.
- Biblioteka jest wyłącznie współdzielona (`libTuxonUI.so.0`).
- `TUXONUI_QML_INSTALL_DIR` ustala katalog importu QML względem prefiksu: domyślnie `lib/qml`, w Debianie `lib/<multiarch>/qt6/qml`.
- Aplikacja QML potrzebuje tylko ścieżki importu (`QML_IMPORT_PATH`). Aplikacja C++ używa `find_package(TuxonUI)` i celu `TuxonUI::TuxonUI`.
- Demo: [`examples/foundation-demo`](../../examples/foundation-demo/). Pełna procedura z prywatnym prefiksem: `tests/install/run_install_check.sh KATALOG`.

## 2. QML: `import Tuxon.UI`

### 2.1 `Theme` (singleton)

| Właściwość | Typ | Dostęp | Znaczenie |
|---|---|---|---|
| `colors.<ścieżka>` | `color` | odczyt | 41 tokenów Color System 1.1, ścieżki jak w JSON, np. `Theme.colors.border.default` |
| `foundation.<grupa>.<rola>` | `int`, `string` | odczyt | 34 tokeny Foundation Tokens 1.0, np. `Theme.foundation.space.md` |
| `mode` | `Theme.Mode.System` / `Light` / `Dark` | zapis | wybór aplikacji; domyślnie `System`. Biblioteka niczego nie zapisuje |
| `resolvedScheme` | `Theme.Scheme.Light` / `Dark` | odczyt | wynik hierarchii z [architektury §4.2](../architecture/ARCHITECTURE.md#42-hierarchia-źródeł) |
| `environmentStatus` | `string` | odczyt | `ok`, `no-preference`, `source-unavailable`, `read-error`, `unknown-value` |
| `source` | `string` | odczyt | `explicit`, `injected`, `portal`, `qt` albo `fallback` |
| `diagnostics` | `list<string>` | odczyt | stan każdego źródła i powód wyniku |
| `textScale` | `real` | zapis | mnożnik rozmiaru tekstu; domyślnie 1,0. Przyjmowany zakres 0,5–4,0 to wartość robocza implementacji; wizualnie sprawdzono 1,0–2,0 |
| `reducedMotion` | `bool` | zapis | ograniczenie ruchu; domyślnie `false` |
| `tokensVersion`, `foundationTokensVersion`, `libraryVersion` | `string` | odczyt | wersje plików tokenów i biblioteki |

Zapis do tokenu z QML kończy się błędem `TypeError`. Zmiana motywu emituje jeden sygnał na grupę i przelicza wszystkie wiązania.

### 2.2 `Typography` (singleton)

| Właściwość | Znaczenie |
|---|---|
| `caption`, `body`, `bodyLarge`, `heading`, `title` | role z `pixelSize`, `lineHeight`, `weight` i `font`; rozmiar i interlinia = `round(token × Theme.textScale)` |
| `family` | wybrana rodzina: Selawik → Noto Sans → font systemowy Qt |
| `familyStatus` | `primary` (rodzina z `type.family`), `fallback` (Noto Sans) albo `system` |
| `requestedFamily`, `diagnostics` | rodzina z tokenu i opis wyboru |

Wartości są w pikselach logicznych, a skalę HiDPI stosuje Qt. Zalecane użycie:

```qml
Text { font: Typography.body.font; lineHeight: Typography.body.lineHeight; lineHeightMode: Text.FixedHeight }
```

### 2.3 `Effects` (singleton)

| Właściwość | Znaczenie |
|---|---|
| `transparencyAllowed`, `blurAllowed` | wynik reguły [ADAPTIVE-GLASS §6.1](../design-language/color/ADAPTIVE-GLASS.md#61-reguła-rozstrzygania) |
| `reducedTransparency` | zapis: prośba aplikacji. Odczyt: stan łączny aplikacji i adaptera |
| `diagnostics` | preferencje i możliwości (`unknown` dla nieznanych) |
| `Effects.Opaque`, `Effects.Tinted` | materiały M55. Full Glass nie jest materiałem M55 |

Bez adaptera wszystkie możliwości są nieznane, więc wynik to Opaque.

### 2.4 Elementy

| Element | Właściwości | Uwagi |
|---|---|---|
| `Surface` | `material` (żądany), `resolvedMaterial`, `tinted` | Tinted tylko przy `Effects.transparencyAllowed`; każda inna wartość daje Opaque |
| `FocusIndicator` | `active`, `target` (domyślnie rodzic), `targetRadius` | pierścień `focus.width` w odstępie `focus.gap` od krawędzi celu; zwykle `active: control.visualFocus` |
| `Separator` | `orientation` (`Qt.Horizontal`, `Qt.Vertical`) | grubość `border.width` |
| `Icon` | `name`, `color` (reset przez `undefined`), `valid` | ikona z motywu systemowego, rysowana jednym kolorem; rozmiar `size.icon`. Motyw ikon wybiera aplikacja, nie biblioteka |

## 3. Mapowanie stanów na tokeny (K-11)

| Element | Stan lub wariant | Właściwość | Token |
|---|---|---|---|
| `Surface` | Opaque | tło | `surface.base` |
| `Surface` | Opaque | obramowanie | brak (zob. §5) |
| `Surface` | Tinted | tło | `glass.surface` |
| `Surface` | Tinted | obramowanie | `glass.border`, grubość `border.width` |
| `Surface` | Tinted | dopuszczony tekst | wyłącznie `text.primary` (R-06) |
| `Surface` | dowolny | promień | `radius.surface` |
| `FocusIndicator` | aktywny | pierścień | `state.focus`, grubość `focus.width`, odstęp `focus.gap` |
| `FocusIndicator` | nieaktywny | — | niewidoczny |
| `Separator` | normalny | linia | `border.default`, grubość `border.width` |
| `Icon` | bez jawnego koloru | kolor | `text.primary` |
| `Icon` | rozmiar | szerokość i wysokość | `size.icon` |

Elementy nie mają stanów hover, pressed ani disabled. Różnice między Light i Dark wynikają wyłącznie z wartości tokenów.

## 4. C++ (`include/TuxonUI/`)

| Nagłówek | Zawartość |
|---|---|
| `runtime.h` | `initializeStyle`, `styleName` ([STYLE](STYLE.md)), `setColorMode`, `colorMode`, `setAppearanceSource`, `setEffectsSource`, `setTextScale`, `setReducedMotion`, `resolvedScheme`, `environmentStatus` |
| `appearancesource.h` | `ColorScheme`, `ColorMode`, `EnvironmentStatus`, interfejs `AppearanceSource` (wstrzyknięte, autorytatywne źródło), `statusName` |
| `effectssource.h` | `EffectsPreferences`, `EffectsCapabilities` (`std::optional`: brak = nieznane), interfejs `EffectsSource` |
| `version.h` | `TUXONUI_VERSION_STRING`, `libraryVersion`, `colorTokensVersion`, `foundationTokensVersion` |

Wszystko poza `include/TuxonUI/` jest wewnętrzne. Symbole wewnętrzne są eksportowane tylko na potrzeby testów biblioteki i nie należą do API.

**Odczyt portalu** (`org.freedesktop.portal.Settings`):
- najpierw `NameHasOwner`; wywołania mają wyłączone automatyczne uruchamianie usługi;
- asynchroniczne `ReadOne`; przy `UnknownMethod` następuje `Read`, który akceptuje dokładnie jeden dodatkowy poziom wariantu;
- tylko `uint32` 0, 1 lub 2; inna wartość, inny typ albo zagnieżdżony wariant dają `unknown-value`;
- obsługiwane są `SettingChanged` i zmiana właściciela usługi;
- licznik generacji odrzuca spóźnione odpowiedzi.

## 5. Rozstrzygnięcia Project Ownera (2026-12-31, odbiór M55.2)

| Sprawa | Rozstrzygnięcie |
|---|---|
| `org.freedesktop.portal.Error.NotFound` | **zaakceptowane:** `environmentStatus = source-unavailable`. Portal bez źródła klucza oznacza brak źródła (Color System §5.6) |
| obramowanie Opaque Surface | **zaakceptowane:** Opaque Surface domyślnie nie ma obramowania. Tinted używa `glass.border` |
| `Metrics` | osobne API `Metrics` pozostaje **poza bieżącym zakresem**. Wymiary są dostępne jako `Theme.foundation.*` |
| `"transparent"` w `FocusIndicator` | **dopuszczony wyjątek od K-01**, opisany niżej |
| zakres `textScale` 0,5–4,0 | **wartość robocza implementacji**. Wizualnie sprawdzono tylko 1,0–2,0 (Typography System §5) |

**Wyjątek od K-01.** Literał `"transparent"` jest dozwolony wyłącznie jako techniczne oznaczenie braku wypełnienia. Oznacza zerowe krycie i nie wprowadza wartości koloru.
- Dziś używa go tylko `FocusIndicator` (wypełnienie pierścienia).
- Test `tools/check_color_literals.py` dopuszcza tylko ten jeden ciąg.
- Każdy inny literał koloru, w tym nazwy SVG i zapis HEX, pozostaje błędem.
- Nowe użycie wymaga tego samego uzasadnienia (brak wypełnienia) i opisu w dokumentacji komponentu.
