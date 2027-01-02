<!--
SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)

SPDX-License-Identifier: CC-BY-4.0
-->

# TuxonUI 0.1 — komponenty P1 (M55.4): `Tuxon.UI.Components`

Status: **odebrane przez Project Ownera** (M55.4, 2027-01-02, po przeglądzie wizualnym i niezależnym audycie). Wersja biblioteki 0.x: API nie jest stabilne ([architektura §5.3](../architecture/ARCHITECTURE.md#53-wersjonowanie)).

Mapy stan → token i zachowanie: [COMPONENTS-P1](../design-language/components/COMPONENTS-P1.md). Kontrolki stylu P1 (CheckBox, Switch, Slider, ComboBox, Dialog, Menu, ProgressBar, BusyIndicator): [STYLE](STYLE.md). Fundamenty: [FOUNDATION-API](FOUNDATION-API.md).

## 1. Import

```qml
import QtQuick
import QtQuick.Controls          // kontrolki stylu Tuxon.UI.Style
import Tuxon.UI                  // Theme, Typography, Effects, Surface…
import Tuxon.UI.Components       // komponenty złożone
```

- Nazwy komponentów nie mają prefiksu (decyzja M55.4-PO-1). Moduł zapewnia przestrzeń nazw; przy konflikcie nazw aplikacja używa kwalifikatora importu (`import Tuxon.UI.Components as TC`).
- Komponenty są zbudowane z kontrolek stylu `Tuxon.UI.Style`, a styl musi być włączony ([STYLE §1](STYLE.md#1-włączenie-stylu)).
- Moduł pomocniczy `Tuxon.UI.impl` (C++) jest wewnętrzny i nie należy do API. Właściwości i funkcje z prefiksem `_tuxon` też nie.
- Widoczne teksty podaje aplikacja. Nazwy dostępności wewnętrznych przycisków mają domyślne wartości angielskie (`qsTr`) i są właściwościami do przetłumaczenia.

## 2. Kontenery

| Komponent | Bazuje na | Właściwości | Sygnały i funkcje |
|---|---|---|---|
| `Card` | `Surface` | `title`, `description`, `material` (z `Surface`: `Effects.Opaque` albo `Effects.Tinted`); dzieci trafiają do kolumny (`Layout.*`) | — |
| `PageHeader` | `Item` | `title`, `subtitle`, `level` (1, tylko odczyt); dzieci to akcje wyrównane do końca | — |
| `Section` | `Item` | `title`, `description`, `level` (2, tylko odczyt); dzieci trafiają do kolumny | — |

## 3. Nawigacja

| Komponent | Bazuje na | Właściwości | Sygnały i funkcje |
|---|---|---|---|
| `NavigationItem` | `ItemDelegate` | `current`, `compact` oraz właściwości `ItemDelegate` (`text`, `icon.name`) | `clicked()` |
| `NavigationSidebar` | `Control` | `model` (tablica lub `ListModel` z rolami `title`, `iconName`), `currentIndex`, `title`, `compact`, `compactBelowWidth`, `effectiveCompact` (tylko odczyt), `count` (tylko odczyt) | `activated(int index)`, `activate(int index)` |
| `SearchField` | `TextField` | `clearButtonText` oraz właściwości `TextField` | `cleared()`, `moveToResults()`, `clear()` |
| `SegmentedControl` | `Control` | `model` (lista tekstów albo obiektów lub `ListModel` z rolami `title`, `iconName`), `currentIndex`, `count` (tylko odczyt) | `activated(int index)` |

`currentIndex` paska nawigacji i kontrolki segmentowej zmienia się po aktywacji. Aplikacja, która trzyma bieżącą stronę we własnym stanie, reaguje na `activated` i wiąże `currentIndex` (np. `Binding`).

```qml
NavigationSidebar {
    model: [{ title: qsTr("Pliki"), iconName: "folder-symbolic" },
            { title: qsTr("Ustawienia"), iconName: "emblem-system-symbolic" }]
    compactBelowWidth: 960
    onActivated: index => stack.currentIndex = index
}
```

## 4. Dane

| Komponent | Bazuje na | Właściwości | Sygnały i funkcje |
|---|---|---|---|
| `ListHeader` | `Item` | kolumny `ListHeaderColumn` jako dzieci; `sortColumn` (−1 = brak), `sortOrder` (`Qt.AscendingOrder`, `Qt.DescendingOrder`), `ascendingText`, `descendingText`, `mirrored` (tylko odczyt) | `sortRequested(int column, int order)`, `columnX(int)`, `columnWidth(int)`, `activate(int)` |
| `ListHeaderColumn` | `QtObject` | `title`, `preferredWidth` (0 = dzieli resztę szerokości), `sortable` | — |

Nagłówek nie sortuje danych. Aplikacja sortuje model po `sortRequested` i ustawia `sortColumn` oraz `sortOrder`.

## 5. Komunikaty i stany

| Komponent | Bazuje na | Właściwości | Sygnały |
|---|---|---|---|
| `InfoBanner` | `Rectangle` | `type` (`InfoBanner.Info`, `Success`, `Warning`, `Error`), `title`, `text`, `actionText`, `closable`, `closeButtonText` | `actionTriggered()`, `closed()` |
| `EmptyState` | `Item` | `iconName`, `title`, `description`, `actionText` | `actionTriggered()` |
| `ErrorState` | `EmptyState` | jak `EmptyState` (symbol błędu zamiast ikony) | `actionTriggered()` |
| `LoadingState` | `Item` | `text`, `running` | — |
| `StatusIndicator` | `Item` | `type` (`StatusIndicator.Success`, `Warning`, `Error`, `Info`, `Neutral`), `text` | — |

`InfoBanner` nie ukrywa się sam. Po `closed()` aplikacja ustawia `visible: false` albo usuwa komunikat z modelu. Komunikaty `Warning` i `Error` są ogłaszane technologiom asystującym, gdy się pojawiają lub zmieniają treść ([COMPONENTS-P1 §17](../design-language/components/COMPONENTS-P1.md#17-infobanner-komponent)); aplikacja nie wywołuje `Accessible.announce()` sama, żeby nie dublować ogłoszenia. `NavigationItem` obsługuje akcję `Press` technologii asystujących (emituje `clicked()`).

## 6. Przykład

Pełną kompozycję aplikacji pokazuje strona „Przykładowa aplikacja” w Gallery ([`gallery/qml/ExamplePage.qml`](../../gallery/qml/ExamplePage.qml)): pasek nawigacji, nagłówek strony z akcjami i menu, komunikat, wyszukiwanie z filtrem segmentowym, tabela z `ListHeader`, karta szczegółów, okno potwierdzenia działania destrukcyjnego oraz stany pusty, ładowania i błędu.
