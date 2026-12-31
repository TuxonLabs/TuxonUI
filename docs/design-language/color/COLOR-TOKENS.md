# Tuxon Color Tokens 1.1

**Część:** [Tuxon Color System 1.1](COLOR-SYSTEM.md)
**Status:** wartości **ZATWIERDZONE** przez Project Ownera; wszystkie tokeny nieprzezroczyste mają wartość w obu motywach (D-24)
**Data dokumentu:** 2026-12-18 (konsolidacja F-02: 2026-12-18); wersja 1.1: 2026-12-31 (D-24)
**Źródło prawdy:** [tokens/tuxon-color-tokens-1.1.json](tokens/tuxon-color-tokens-1.1.json) (D-15). Wersja 1.0 pozostaje dostępna bez zmian: [tokens/tuxon-color-tokens-1.0.json](tokens/tuxon-color-tokens-1.0.json). Tabele poniżej przedstawiają wartości z JSON; walidator sprawdza ich zgodność.

## Konwencje

- Nazwa tokenu (nazwa semantyczna): `<grupa>.<rola>[.<wariant>]`, np. `status.success.surface`.
- Ścieżka JSON/QML jest identyczna z nazwą semantyczną, z wyjątkiem ról mających własny kolor i warianty: ich własny kolor leży pod kluczem `value` (np. `status.success` → `status.success.value`). Reguły: [COLOR-SYSTEM.md §3.3](COLOR-SYSTEM.md#33-format-json-i-mapowanie-na-qml-d-14-d-15).
- Kolory w tym dokumencie są **nieprzezroczyste**, zapis `#RRGGBB` (sRGB).
- Tokeny z kanałem alfa (`glass.*`) są opisane w [ADAPTIVE-GLASS.md](ADAPTIVE-GLASS.md).
- `—` oznacza, że token **nie ma zatwierdzonej wartości** w danym motywie. Brak nie jest uzupełniany żadną wartością; numer `TBD` wskazuje decyzję do podjęcia (§9).
- Kolumna „Rola” opisuje przeznaczenie wynikające z nazwy tokenu. Ma charakter informacyjny; szczegółowe reguły użycia w komponentach zostaną określone w specyfikacjach komponentów.

## 1. Background

| Token | Modern Light | Dark Elegant | Rola |
|---|---|---|---|
| `background.primary` | `#F4F8FC` | `#0F1B2C` | podstawowe tło najniższego poziomu |
| `background.secondary` | `#EDF3F9` | `#14243A` | drugorzędne tło najniższego poziomu |

## 2. Surface

| Token | Modern Light | Dark Elegant | Rola |
|---|---|---|---|
| `surface.base` | `#FFFFFF` | `#182A40` | podstawowa powierzchnia komponentu |
| `surface.raised` | `#EAF1F8` | `#223A54` | powierzchnia wyróżniona / uniesiona |
| `surface.inset` | `#E6EDF5` | `#101F32` | powierzchnia wklęsła (np. pole, obszar osadzony) |
| `surface.overlay` | `#FFFFFF` | `#1B304A` | powierzchnia nakładki (menu, popup, dialog) |
| `surface.backdrop` | `#17283A` | `#050B14` | kolor warstwy zaciemniającej pod nakładką — sposób użycia `TBD-C04` |

## 3. Text

| Token | Modern Light | Dark Elegant | Rola |
|---|---|---|---|
| `text.primary` | `#17283A` | `#F3F7FC` | tekst podstawowy |
| `text.secondary` | `#52657A` | `#C0CDDC` | tekst drugorzędny |
| `text.tertiary` | `#65788D` | `#A8B8CC` | tekst trzeciorzędny — zob. ograniczenie kontrastu w Light, [COLOR-ACCESSIBILITY.md](COLOR-ACCESSIBILITY.md) R-01 |
| `text.disabled` | `#8796A7` | `#77899F` | tekst elementów nieaktywnych |
| `text.inverse` | `#F3F7FC` | `#17283A` | tekst na powierzchni o odwróconej jasności — sparowana powierzchnia `TBD-C05` |

## 4. Accent (Tuxon Blue)

| Token | Modern Light | Dark Elegant | Rola |
|---|---|---|---|
| `accent.strong` | `#185FA8` | `#65B4F5` | akcent o najwyższej sile |
| `accent.primary` | `#2676D2` | `#3698E6` | podstawowy kolor akcentu |
| `accent.hover` | `#1F6FC1` | `#55A9EF` | akcent w stanie hover |
| `accent.pressed` | `#185FA8` | `#2676D2` | akcent w stanie pressed |
| `accent.bright` | `#3698E6` | `#55A9EF` | jasny wariant akcentu |
| `accent.subtle` | `#E3F0FF` | `#183957` | subtelne tło akcentowe |
| `accent.foreground` | `#FFFFFF` | `#0F1B2C` | tekst/ikona na wypełnieniu akcentowym |
| `accent.text` | `#185FA8` | `#65B4F5` | tekst w kolorze akcentu (np. link) na zwykłych powierzchniach |

**Decyzja D-13:** Dark `accent.foreground` = `#0F1B2C` (ciemny), a nie biały — celowo, dla kontrastu z jasnym akcentem `#3698E6` (obliczony kontrast 5.60:1; biały na `#3698E6` daje 3.09:1).

**Asymetria akcentu rozstrzygnięta (D-24, wersja 1.1):** trzy brakujące wartości uzupełniono wartościami już zatwierdzonymi w rampie akcentu. Dark `accent.strong` = `accent.text` (`#65B4F5`), Dark `accent.bright` = stopień jaśniejszy od `accent.primary` (`#55A9EF`), Light `accent.pressed` = `accent.strong` (`#185FA8`). Pozostałe wartości są identyczne z wersją 1.0. Dawne pozycje `TBD-C01`…`TBD-C03`: [COLOR-SYSTEM.md §6.1](COLOR-SYSTEM.md#61-pozycje-zamknięte).

## 5. State

| Token | Modern Light | Dark Elegant | Rola |
|---|---|---|---|
| `state.hover` | `#E8F1FA` | `#29425F` | tło elementu w stanie hover |
| `state.pressed` | `#DCEAF8` | `#304B6A` | tło elementu w stanie pressed |
| `state.selected` | `#DCEBFC` | `#1D4164` | tło elementu zaznaczonego |
| `state.focus` | `#2676D2` | `#55A9EF` | kolor wskaźnika fokusu |
| `state.disabled` | `#E9EDF2` | `#263548` | tło elementu nieaktywnego |
| `state.selection.background` | `#D5E8FC` | `#244A70` | tło zaznaczenia tekstu |
| `state.selection.foreground` | `#17283A` | `#FFFFFF` | tekst zaznaczony |

## 6. Status

Tokeny `status.<rodzaj>` mają warianty `.surface`, dlatego w JSON i QML ich własny kolor ma ścieżkę `status.<rodzaj>.value` (D-14).

| Token | Modern Light | Dark Elegant | Rola |
|---|---|---|---|
| `status.success` | `#176B3A` | `#65D69A` | kolor statusu „sukces” (tekst, ikona) |
| `status.success.surface` | `#E7F5EC` | `#173C32` | powierzchnia komunikatu „sukces” |
| `status.warning` | `#815400` | `#F3C66D` | kolor statusu „ostrzeżenie” |
| `status.warning.surface` | `#FFF3D9` | `#49391F` | powierzchnia komunikatu „ostrzeżenie” |
| `status.error` | `#A52D36` | `#FF858A` | kolor statusu „błąd” |
| `status.error.surface` | `#FCE9E9` | `#49272F` | powierzchnia komunikatu „błąd” |
| `status.info` | `#185FA8` | `#75B9F5` | kolor statusu „informacja” |
| `status.info.surface` | `#E5F1FC` | `#193956` | powierzchnia komunikatu „informacja” |

## 7. Border

| Token | Modern Light | Dark Elegant | Rola |
|---|---|---|---|
| `border.subtle` | `#E5EBF2` | `#293B50` | delikatny separator / obramowanie dekoracyjne |
| `border.default` | `#D3DDE8` | `#3A506A` | domyślne obramowanie |
| `border.strong` | `#AABBCD` | `#617991` | wyraźne obramowanie |
| `border.focus` | `#2676D2` | `#55A9EF` | obramowanie elementu z fokusem |

## 8. Glass (odsyłacz)

Tokeny `glass.surface` i `glass.border` mają kanał alfa i są zdefiniowane w [ADAPTIVE-GLASS.md](ADAPTIVE-GLASS.md).

## 9. Liczności i kwestie otwarte

| Motyw | Tokeny nieprzezroczyste | Tokeny glass | Razem |
|---|---:|---:|---:|
| Modern Light | 39 | 2 | 41 |
| Dark Elegant | 39 | 2 | 41 |

W wersji 1.1 oba motywy mają ten sam zestaw tokenów (D-24). Wersja 1.0: Light 38 + 2, Dark 37 + 2.

| ID | Token | Motyw bez wartości | Potrzebna decyzja |
|---|---|---|---|
| `TBD-C04` | `surface.backdrop` | — (wartości są) | krycie warstwy zaciemniającej i zakres zastosowań; wartość koloru pozostaje bez zmian |
| `TBD-C05` | powierzchnia dla `text.inverse` | oba | czy potrzebny jest token powierzchni odwróconej (np. dla tooltipów) i jakie ma wartości |

**Stosowanie tokenów uzupełnionych w 1.1:** zalecenia R-02 i R-03 ([COLOR-ACCESSIBILITY.md §5](COLOR-ACCESSIBILITY.md#5-rekomendacje-dla-project-ownera)) nadal obowiązują: Light `accent.bright` i Dark `accent.pressed` nie spełniają 4.5:1 z `accent.foreground`. Kontrast obliczony dla pary tokenów nie dowodzi zgodności renderowanej kontrolki z WCAG.
