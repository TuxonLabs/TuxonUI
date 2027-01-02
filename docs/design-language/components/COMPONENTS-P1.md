<!--
SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)

SPDX-License-Identifier: CC-BY-4.0
-->

# Komponenty P1 — specyfikacja i mapowanie stanów na tokeny (K-11)

**Wersja:** 0.1 (2027-01-01)
**Status:** **ODEBRANE** przez Project Ownera (2027-01-02, zamknięcie M55.4, po przeglądzie wizualnym w Gallery i niezależnym audycie). Geometria kontrolek P1 to **wartości robocze** wyprowadzone z Foundation Tokens 1.0 (decyzja M55.4-PO-3, §22), przyjęte przy odbiorze.

Powiązane:
- [komponenty TuxonUI](../../architecture/COMPONENTS.md) (zakres, kryteria K-01…K-11);
- [kontrolki P0](CONTROLS-P0.md) — zasady dokumentu (§1) i elementy wspólne (§2) obowiązują także tutaj;
- [Color System 1.4](../color/COLOR-SYSTEM.md) (D-27: `surface.scrim`), [tokeny kolorów](../color/COLOR-TOKENS.md), [dostępność kolorów](../color/COLOR-ACCESSIBILITY.md);
- [Foundation Tokens 1.0](../foundation/FOUNDATION-TOKENS.md), [Typography System 1.0](../typography/TYPOGRAPHY-SYSTEM.md);
- API QML: [STYLE](../../library/STYLE.md) (kontrolki stylu) i [COMPONENTS-API](../../library/COMPONENTS-API.md) (`Tuxon.UI.Components`).

## 1. Zasady i elementy wspólne

- Zasady [CONTROLS-P0 §1](CONTROLS-P0.md#1-zasady-dokumentu) obowiązują bez zmian. W komórkach są wyłącznie nazwy tokenów. „Brak” oznacza, że element nie jest rysowany.
- Elementy wspólne [CONTROLS-P0 §2](CONTROLS-P0.md#2-elementy-wspólne) obowiązują bez zmian: typografia `body`, wysokość minimalna `size.standard`, promień `radius.item`, pierścień fokusu (`state.focus`, `focus.width`, `focus.gap`), ruch hover (wejście `motion.fast`, wyjście `motion.normal`, pressed natychmiast), granica funkcjonalna `border.control` i reguła R-10.
- **Glify** (znacznik, kreska, krzyżyk, szewron, lupa, wykrzyknik, „i”) są rysowane prostokątami o grubości `focus.width` z zaokrąglonymi końcami. Nie zależą od motywu ikon. Kolor podaje tabela stanu.
- **Symbole statusu** mają inny kształt dla każdego typu, więc typ nie jest przekazywany wyłącznie kolorem:

  | Typ | Kształt |
  |---|---|
  | success | koło ze znacznikiem |
  | warning | romb z wykrzyknikiem |
  | error | koło z krzyżykiem |
  | info | koło z „i” |
  | neutral | pusty pierścień |

- **Przyciemnienie modalne** (Color System 1.4, D-27): pod modalnym `Dialog` i modalnym `Popup` warstwa `surface.scrim`. Menu, lista `ComboBox`, `ToolTip` i popupy niemodalne nie przyciemniają treści.
- **Ograniczony ruch** (`Theme.reducedMotion`): przejścia kolorów i przesunięcia są natychmiastowe. Wskaźniki nieokreślone stają się statyczne (§15, §16).
- **Teksty widoczne:** biblioteka nie ma domyślnych tekstów widocznych. Nazwy dostępności wewnętrznych przycisków (np. wyczyszczenie pola, zamknięcie komunikatu, stan sortowania) są właściwościami z domyślną wartością angielską (`qsTr`). Aplikacja je tłumaczy lub podaje.
- **Moduły:**
  - kontrolki §2–§8, §15 i §16 należą do stylu `Tuxon.UI.Style` (import `QtQuick.Controls`);
  - komponenty §6 (ListHeader) i §9–§21 należą do modułu `Tuxon.UI.Components` (D07).

## 2. CheckBox (styl)

Pole `size.icon`, etykieta po stronie końcowej w odstępie `space.sm`; długa etykieta zawija się.

| Stan | Tło pola | Obramowanie pola | Znak | Etykieta |
|---|---|---|---|---|
| unchecked | `surface.base` | `border.control` | brak | `text.primary` |
| unchecked hover | `state.hover` | `border.control` | brak | `text.primary` |
| unchecked pressed | `state.pressed` | `border.control` | brak | `text.primary` |
| checked | `accent.primary` | brak | znacznik `accent.foreground` | `text.primary` |
| checked hover | `accent.hover` | brak | znacznik `accent.foreground` | `text.primary` |
| checked pressed | `accent.pressed` | brak | znacznik `accent.foreground` | `text.primary` |
| indeterminate (i hover, pressed) | jak checked | brak | kreska `accent.foreground` | `text.primary` |
| disabled (każdy stan zaznaczenia) | `state.disabled` | `border.subtle` | znak `text.disabled` | `text.disabled` |
| focus | bez zmian | bez zmian | bez zmian | pierścień wokół całej kontrolki |

**Rozróżnialność:** zaznaczenie pokazuje znak (znacznik, kreska), nie tylko wypełnienie. Kontrast: `accent.foreground` na `accent.primary` / `hover` / `pressed` — Light 4,56 / 5,12 / 6,48:1, Dark 5,60 / 6,85 / 4,60:1. Granica pola niezaznaczonego `border.control` ≥ 3,26:1 na sześciu powierzchniach.
**Klawiatura:** Spacja przełącza (Templates); pole trójstanowe przechodzi kolejno stany według `nextCheckState`.
**Dostępność:** rola `CheckBox`, nazwa z `text`, stan zaznaczenia. Stan częściowy (`checkStateMixed`) styl ustawia jawnie, bo Templates go nie zgłaszają.

## 3. Switch (styl)

Tor 2·`size.icon` × `size.icon` (zaokrąglony), uchwyt `size.icon` − 2·`space.xs`. Położenie uchwytu pokazuje stan: na początku wyłączony, na końcu włączony (lustrzanie w RTL).

| Stan | Tor | Obramowanie toru | Uchwyt |
|---|---|---|---|
| off | brak (przezroczysty) | `border.control` | `border.control`, na początku |
| off hover | `state.hover` | `border.control` | `border.control` |
| off pressed | `state.pressed` | `border.control` | `border.control` |
| on | `accent.primary` | brak | `accent.foreground`, na końcu |
| on hover | `accent.hover` | brak | `accent.foreground` |
| on pressed | `accent.pressed` | brak | `accent.foreground` |
| disabled | `state.disabled` | `border.subtle` | `text.disabled` |
| focus | bez zmian | bez zmian | pierścień wokół całej kontrolki |

**Ruch:** przesunięcie uchwytu `motion.fast`; przy ograniczonym ruchu natychmiast.
**Rozróżnialność:** położenie uchwytu i wypełnienie toru. Kwestia przyjęta przy odbiorze: w stanie off na warstwie hover/pressed uchwyt `border.control` ma wobec tła toru mniej niż 3:1 (§23, `M55.4-Q-01`).
**Dostępność:** Templates zgłaszają przełącznik z rolą `CheckBox` (przełączalny, stan zaznaczenia). Nazwa z `text`.

## 4. Slider (styl)

Tor grubości `space.xs`, uchwyt `size.icon` (koło). Orientacja pozioma i pionowa; wypełnienie od początku (lustrzanie w RTL, w pionie od dołu).

| Stan | Tor | Część wypełniona | Uchwyt | Obrys uchwytu |
|---|---|---|---|---|
| normal | `border.control` | `accent.primary` | `accent.primary` | `surface.base`, grubość `border.width` |
| hover | `border.control` | `accent.primary` | `accent.hover` | `surface.base` |
| pressed (przeciąganie) | `border.control` | `accent.primary` | `accent.pressed` | `surface.base` |
| disabled | `border.subtle` | `text.disabled` | `text.disabled` | `surface.base` |
| focus | bez zmian | bez zmian | bez zmian | pierścień wokół uchwytu |

**Klawiatura:** strzałki (Templates, krok `stepSize`); Home i End do `from` i `to`; PageUp i PageDown o stronę = 10·`stepSize`, a bez kroku o 1/10 zakresu. Każda skuteczna zmiana emituje `moved()`. Nieaktywny suwak nie reaguje.
**Kontrast:** `accent.primary` wobec sześciu powierzchni — Light 3,87–4,56:1, Dark 3,77–5,60:1.
**Dostępność:** rola `Slider`, bieżąca wartość przez interfejs wartości. Zakres (`from`, `to`) nie jest zgłaszany przez Qt Quick 6.8 (§23).

## 5. ComboBox (styl)

Zamknięta lista nieedytowalna wygląda jak przycisk standardowy P0 ([CONTROLS-P0 §4.1](CONTROLS-P0.md)) z szewronem w dół. Wariant edytowalny wygląda jak pole tekstowe P0 ([CONTROLS-P0 §6](CONTROLS-P0.md)). Szerokość domyślna 5·`size.standard`.

| Element | Stan | Token |
|---|---|---|
| zamknięta (nieedytowalna) | normal / hover / pressed / disabled | jak przycisk standardowy P0; pressed również, gdy lista jest otwarta |
| szewron | aktywny / disabled | `text.secondary` / `text.disabled` |
| pole (edytowalna) | normal / edycja / disabled | tło `surface.inset` / `surface.base` / `state.disabled`; obramowanie `border.control` / `border.focus` (grubość `focus.width`) / `border.subtle` |
| pole (edytowalna) | hover | warstwa obramowania `border.control` |
| lista | — | popup `surface.overlay`, obramowanie `border.default`, promień `radius.card`, odstęp `space.xs`, **bez przyciemnienia** |
| pozycja bieżąca | — | wiersz zaznaczony (§6): `state.selected` + pasek `state.indicator` |
| pozycja wskazana (wskaźnik lub klawiatura) | — | warstwa `state.hover`; tekst `text.primary` (R-10) |

**Klawiatura:** Spacja otwiera listę; strzałki przesuwają wskazanie; Enter wybiera; Escape zamyka. W wariancie edytowalnym pisanie wybiera pasującą pozycję.
**Ruch:** pojawienie listy (krycie) `motion.fast`; przy ograniczonym ruchu natychmiast.
**Dostępność:** rola `ComboBox`; nazwę podaje aplikacja (`Accessible.name`).

## 6. Styl delegatu listy i ListHeader

**Delegat listy** to `ItemDelegate` P0 ([CONTROLS-P0 §8](CONTROLS-P0.md)) bez zmian wyglądu. Wewnętrzna właściwość stylu pozwala kontenerom (lista ComboBox, Menu, NavigationSidebar) pokazać wskazanie klawiaturą jako warstwę hover lub pierścień fokusu. Nie jest to API.

**ListHeader** (`Tuxon.UI.Components`) to nagłówki kolumn nad listą użytą jako tabela. Pokazuje i zgłasza kolejność sortowania, ale nie sortuje danych. Wiersze wyrównują kolumny przez `columnX(i)` i `columnWidth(i)`.

| Element | Stan | Token |
|---|---|---|
| nagłówek | — | wysokość max(`size.compact`, wiersz `caption` + 2·`space.xs`); separator u dołu `border.default` |
| podpis kolumny | normal | `text.secondary`, rola `caption` |
| podpis kolumny | posortowana, hover, pressed | `text.primary` (R-10) |
| szewron sortowania | posortowana | w górę (rosnąco) lub w dół (malejąco), kolor podpisu |
| tło komórki (sortowalna) | hover / pressed | `state.hover` / `state.pressed` |
| tło komórki (niesortowalna) | każdy | brak; komórka nie reaguje i nie ma fokusu |
| fokus | focus | pierścień wewnątrz komórki |

**Klawiatura:** Tab przechodzi przez sortowalne kolumny; Spacja, Enter i Return przełączają kolejność.
**Dostępność:** rola `ColumnHeader`, nazwa = tytuł kolumny, opis = stan sortowania (`ascendingText`, `descendingText`).

## 7. Dialog i DialogButtonBox (styl)

| Element | Token |
|---|---|
| tło | `surface.overlay`, obramowanie `border.default` grubości `border.width`, promień `radius.surface`, bez cienia (`VB-TBD-05`) |
| margines | poziomo `space.xl`, pionowo `space.md`; odstęp przycisków `space.sm` |
| tytuł | rola `heading`, `text.primary`, jeden wiersz z wielokropkiem |
| treść | rola `body` (treść aplikacji) |
| przyciemnienie | modalny: `surface.scrim`; niemodalny: brak |
| przycisk akceptacji (`AcceptRole`, `YesRole`) | przycisk akcentowy P0 |
| przycisk roli `DestructiveRole` | przycisk destrukcyjny P0 |
| pozostałe przyciski | przycisk standardowy P0 |

**Fokus:** po otwarciu, jeśli treść nie ustawiła fokusu (np. pole z `focus: true`), fokus z pierścieniem dostaje bezpieczny przycisk (rola `RejectRole` lub `NoRole`: Anuluj, Nie, Zamknij), a bez takiego przycisku — pierwszy przycisk. Dzieje się tak także po ponownym otwarciu. Kolejność przycisków jest kolejnością platformy Qt.
**Klawiatura:** Escape odrzuca okno (`rejected()`). Kliknięcie poza oknem go nie zamyka. Przycisk destrukcyjny emituje `discarded()` (Qt) i zamyka okno.
**Ruch:** pojawienie i zniknięcie (krycie) `motion.fast`; przy ograniczonym ruchu natychmiast.
**Dostępność:** tytuł ma rolę `Heading`.

## 8. Menu, MenuItem, MenuSeparator (styl)

| Element | Stan | Token |
|---|---|---|
| menu | — | `surface.overlay`, obramowanie `border.default`, promień `radius.card`, odstęp `space.xs`, **bez przyciemnienia** |
| pozycja | normal | tekst `text.primary`, wysokość minimalna `size.standard` |
| pozycja | wskazana (wskaźnik lub klawiatura) | warstwa `state.hover`; tekst `text.primary` (R-10) |
| pozycja | pressed | warstwa `state.pressed` |
| pozycja | disabled | tekst, znak i ikona `text.disabled`; bez reakcji |
| znacznik (pozycja zaznaczalna, zaznaczona) | — | glif znacznika w kolorze tekstu, po stronie początkowej |
| szewron podmenu | — | w kolorze tekstu, po stronie końcowej (lustrzany w RTL) |
| skrót klawiszowy | aktywna / disabled | `text.secondary` / `text.disabled` |
| ikona (opcjonalna) | — | `size.icon`, kolor tekstu |
| separator | — | linia `border.default` grubości `border.width`, odstęp pionowy `space.xs` |

**Mnemoniki:** litera po `&` jest podkreślona, a `&&` daje literalny `&`. W otwartym menu litera aktywuje pozycję (mechanizm Qt). Nazwa dostępności jest bez znacznika.
**Klawiatura:** strzałki przesuwają wskazanie z pominięciem separatorów; → otwiera podmenu, ← je zamyka; Enter aktywuje; Escape zamyka.

## 9. Card (komponent)

| Element | Token |
|---|---|
| powierzchnia | `Surface`: Opaque `surface.base` bez obramowania (domyślnie) albo Tinted (`material: Effects.Tinted`) |
| promień, margines, odstęp | `radius.card`, `space.lg`, `space.md` |
| tytuł | rola `heading`, `text.primary`, rola dostępności `Heading` |
| opis | `text.secondary`; na materiale Tinted `text.primary` (R-06) |

API: `title`, `description`, `material`, treść jako dzieci (kolumna, `Layout.*`).

## 10. PageHeader i Section (komponenty)

| Element | PageHeader | Section |
|---|---|---|
| tytuł | rola `title`, `text.primary` | rola `heading`, `text.primary` |
| podtytuł / opis | `text.secondary` | `text.secondary` |
| poziom nagłówka (`level`) | 1 | 2 |
| pozostałe | akcje (dzieci) wyrównane do końca, odstęp `space.sm` | treść w kolumnie, odstęp `space.md`; bez powierzchni |

Tytuł ma rolę dostępności `Heading`. Qt 6.8 nie przekazuje z QML poziomu nagłówka do technologii asystujących. Poziom określa typografię i jest właściwością `level`; zgłoszenie poziomu: **NOT VALIDATED** (§23).

## 11. NavigationItem (komponent)

Wygląd `ItemDelegate` P0: pozycja bieżąca (`current`) ma `state.selected` i pasek `state.indicator` (R-08). Tryb kompaktowy (`compact`): sama ikona, szerokość `size.standard` + 2·`space.xs`, tekst w dymku (opóźnienie systemowe) i zawsze jako nazwa dostępności.
**Dostępność:** rola `PageTab`, stan zaznaczenia (`selected`) dla pozycji bieżącej. Akcja `Press` dla technologii asystujących (AT-SPI) emituje ten sam sygnał `clicked()` co kliknięcie; nie przenosi fokusu; pozycja nieaktywna jej nie wykonuje (M55.5A).

## 12. NavigationSidebar (komponent)

| Element | Token |
|---|---|
| tło | `background.secondary` |
| tytuł (opcjonalny) | `text.secondary`, ukryty w trybie kompaktowym |
| pozycje | NavigationItem (§11), odstęp `space.xs`, margines pionowy `space.sm` |
| wskazanie klawiaturą | pierścień fokusu na wskazanej pozycji (`state.indicator`, jak w P0) |
| długa lista | przewijanie, `ScrollBar` P0 |

**Model:** lista obiektów `{ title, iconName }` (tablica JavaScript albo `ListModel` z tymi rolami); brakujące pole jest puste.
**Tryb kompaktowy:** `compact` albo szerokość okna poniżej `compactBelowWidth` (0 = nigdy; próg ustala aplikacja).
**Klawiatura:** pasek jest jednym przystankiem Tab. ↑/↓, Home i End przesuwają wskazanie, nie zmieniając strony. Enter, Return i Spacja aktywują wskazaną pozycję (`activated(index)`, `currentIndex`). Kliknięcie aktywuje pozycję.
**Dostępność:** rola `PageTabList`, pozycje `PageTab`.

## 13. SearchField (komponent)

`TextField` P0 bez zmian wyglądu ([CONTROLS-P0 §6](CONTROLS-P0.md)), z glifem lupy i przyciskiem wyczyszczenia.

| Element | Stan | Token |
|---|---|---|
| lupa | aktywne / disabled | `text.secondary` / `text.disabled`, po stronie początkowej |
| przycisk wyczyszczenia | widoczny, gdy pole ma tekst i nie jest tylko do odczytu | `ToolButton` P0 `size.compact`, glif krzyżyka `text.secondary`; bez własnego przystanku Tab |

**Klawiatura:** Escape czyści tekst (`cleared()`), gdy jest tekst; bez tekstu klawisz przechodzi dalej (np. do zamknięcia popupu). ↓ emituje `moveToResults()`.
**Dostępność:** rola `EditableText`, nazwa z `placeholderText` albo `Accessible.name`; przycisk wyczyszczenia ma nazwę `clearButtonText`.

## 14. SegmentedControl (komponent)

| Element | Stan | Token |
|---|---|---|
| kontener | aktywny | tło `surface.inset`, obramowanie `border.control`, promień `radius.item`, odstęp `space.xs` |
| kontener | disabled | tło `state.disabled`, obramowanie `border.subtle` |
| segment | normal / hover / pressed | płaski przycisk P0: brak / `state.hover` / `state.pressed`, tekst `text.primary` |
| segment wybrany | normal / hover / pressed | `accent.primary` / `accent.hover` / `accent.pressed`, tekst `accent.foreground` (jak przełączony przycisk P0) |
| segment wybrany | disabled | tło `state.disabled`, obramowanie `border.default` (jak nieaktywny przełączony przycisk P0), tekst `text.disabled` |
| fokus | focus | pierścień wokół wybranego segmentu |

**Model:** lista tekstów albo obiektów `{ title, iconName }`.
**Klawiatura:** jeden przystanek Tab. ←/→ (lustrzane w RTL), Home i End zmieniają wybór od razu (`activated(index)` tylko przy zmianie).
**Dostępność:** kontener ma rolę `Grouping`, segmenty rolę `RadioButton` ze stanem zaznaczenia. Kontrast granicy kontenera jest mierzony na sześciu powierzchniach (≥ 3:1, R-04).

## 15. ProgressBar (styl)

| Stan | Tor | Wypełnienie |
|---|---|---|
| określony | `border.control` | `accent.primary` od początku (lustrzanie w RTL) |
| nieokreślony | `border.control` | odcinek 1/3 toru przesuwany cyklicznie w czasie 10·`motion.normal` |
| nieokreślony, ograniczony ruch | `border.control` | statyczny wzór przerywany na całym torze: odcinki `space.md`, przerwy `space.sm` |
| disabled | `border.subtle` | `text.disabled` |

Tor grubości `space.xs`, szerokość domyślna 5·`size.standard`. Wzór statyczny sięga końca toru, więc nie da się go pomylić z wartością określoną. Ukryty pasek i pasek określony nie animują się.
**Dostępność:** rola `ProgressBar` (styl ustawia ją jawnie). Qt Quick 6.8 nie daje paskowi postępu interfejsu wartości, więc wartość nie trafia do technologii asystujących (§23). Nazwę podaje aplikacja.

## 16. BusyIndicator (styl)

| Stan | Wygląd |
|---|---|
| działa | 8 kropek o średnicy `space.sm` na okręgu o średnicy `size.standard`, `accent.primary`, krycie stopniowane od pełnego (czoło) w dół; obrót skokowo o 1/8, pełny w czasie 8·`motion.normal` |
| działa, ograniczony ruch | te same kropki, bez obrotu |
| disabled | kropki `text.disabled` |
| nie działa (`running: false`) | niewidoczny, bez animacji w tle |

**Dostępność:** rola `Animation`; nazwę podaje aplikacja albo `LoadingState`.

## 17. InfoBanner (komponent)

| Element | Info | Success | Warning | Error |
|---|---|---|---|---|
| tło | `status.info.surface` | `status.success.surface` | `status.warning.surface` | `status.error.surface` |
| pasek na krawędzi początkowej (`space.xs`) i symbol (`size.icon`) | `status.info.value` | `status.success.value` | `status.warning.value` | `status.error.value` |
| tytuł i treść | `text.primary`, rola `body`; tytuł w osobnym wierszu | ← | ← | ← |
| rola dostępności | `StaticText` | `StaticText` | `AlertMessage` | `AlertMessage` |

Promień `radius.item`, odstępy `space.md`; długie teksty się zawijają. Działanie (`actionText`, `actionTriggered()`) to przycisk standardowy P0. Zamknięcie (`closable`, `closed()`, nazwa `closeButtonText`) to `ToolButton` P0 z glifem krzyżyka w `text.primary`.
**Kontrast:** `text.primary` na `status.*.surface` — Light 12,83–13,61:1, Dark 10,34–12,09:1. Symbol i pasek na `status.*.surface` — Light 5,65–5,96:1, Dark 5,56–6,94:1.
**Dostępność:** nazwa = tytuł i treść. **Ogłaszanie (M55.5A):** Warning i Error są ogłaszane (`Accessible.announce()`, Qt 6.8) treścią „tytuł. treść”: Warning z pierwszeństwem `Polite`, Error `Assertive`. Ogłoszenie następuje, gdy baner rzeczywiście się pojawia (widoczny, także przez rodzica, w pokazanym oknie) albo gdy przy widocznym banerze zmienia się typ lub komunikat; zmiany wykonane razem dają jedno ogłoszenie. Zmiana motywu, skali i układu nie powtarza ogłoszenia; baner ukryty i pokazany ponownie jest ogłaszany ponownie; Info i Success nie są ogłaszane. Ogłoszenie nie przenosi fokusu. Sprawdzone zdarzeniami AT-SPI; odczyt przez czytnik ekranu: NOT VALIDATED (§23).

## 18. EmptyState (komponent)

Wyśrodkowana kolumna, odstęp `space.md`:
- opcjonalna ikona motywu (`iconName`) `size.large` w `text.secondary`;
- tytuł w roli `heading` (`Heading`);
- opis w `text.secondary`;
- opcjonalny przycisk standardowy P0 (`actionText`, `actionTriggered()`).

Teksty zawijają się w szerokości komponentu.

## 19. ErrorState (komponent)

`EmptyState` z symbolem błędu (koło z krzyżykiem) `size.large` w `status.error.value` zamiast ikony. Działanie (np. ponów) podaje aplikacja. Kontrast symbolu na `surface.base` — Light 6,93:1, Dark 6,21:1.

## 20. LoadingState (komponent)

`BusyIndicator` (§16) i tekst `text.secondary` pod nim, wyśrodkowane. `running` pokazuje i ukrywa stan. Przy ograniczonym ruchu wskaźnik stoi, a informację niesie tekst.
**Dostępność:** rola `StaticText`, nazwa = tekst; wskaźnik ma tę samą nazwę.

## 21. StatusIndicator (komponent)

| Typ | Symbol (`space.lg`) | Tekst |
|---|---|---|
| Success | koło ze znacznikiem, `status.success.value` | `text.primary` |
| Warning | romb z wykrzyknikiem, `status.warning.value` | `text.primary` |
| Error | koło z krzyżykiem, `status.error.value` | `text.primary` |
| Info | koło z „i”, `status.info.value` | `text.primary` |
| Neutral | pusty pierścień, `text.secondary` | `text.primary` |

**Dostępność:** rola `StaticText`, nazwa = tekst. Kontrast symboli na `surface.base` ≥ 3:1 (mierzony w testach na renderze).

## 22. Wartości robocze (M55.4-PO-3)

Wartości wyprowadzone z Foundation Tokens 1.0, bez nowych tokenów. Do drugiego przeglądu wizualnego Project Ownera.

| Element | Wartość | Pochodzenie |
|---|---|---|
| pole CheckBox | 20 × 20 | `size.icon` |
| tor / uchwyt Switch | 40 × 20 / 12 | 2·`size.icon` × `size.icon` / `size.icon` − 2·`space.xs` |
| tor / uchwyt Slider | 4 / 20 | `space.xs` / `size.icon` |
| tor ProgressBar | 4 | `space.xs` |
| BusyIndicator / kropki | 36 / 8 | `size.standard` / `space.sm` |
| okres ProgressBar nieokreślonego | 1800 ms | 10·`motion.normal` |
| obrót BusyIndicator | 1440 ms | 8·`motion.normal` |
| grubość linii glifów | 2 | `focus.width` |
| szerokość domyślna ComboBox, ProgressBar, Menu | 180 | 5·`size.standard` (jak TextField P0) |
| symbol StatusIndicator / EmptyState, ErrorState | 16 / 44 | `space.lg` / `size.large` |

## 23. Ograniczenia i kwestie otwarte

| ID | Kwestia | Stan |
|---|---|---|
| `M55.4-Q-01` | Switch off: uchwyt `border.control` na warstwie hover / pressed — Light 2,75 / 2,35:1, Dark 2,08 / 1,70:1 wobec tła toru (stan chwilowy; granica toru ≥ 3:1 bez zmian) | przyjęte przy odbiorze M55.4 |
| `M55.4-Q-02` | SegmentedControl nieaktywny: wybrany segment rozpoznawalny tylko po obramowaniu `border.default` (Light 1,17:1, Dark 1,50:1 wobec `state.disabled`). Kontrolki nieaktywne nie podlegają wymogowi kontrastu WCAG | przyjęte przy odbiorze M55.4 |
| `M55.4-Q-03` | Qt Quick 6.8: brak interfejsu wartości dla ProgressBar; zakres Slidera (`from`, `to`) nie jest zgłaszany | ograniczenie Qt; test oznacza je jawnie |
| `M55.4-Q-04` | Poziom nagłówka (PageHeader 1, Section 2) nie trafia do technologii asystujących | **potwierdzone w M55.5** (Wayfire 0.11, AT-SPI): rola `heading` bez atrybutu poziomu; QML w Qt 6.8 nie udostępnia poziomu. Czytnik ekranu: NOT VALIDATED (brak Orca) |
| `M55.4-Q-05` | Ogłaszanie InfoBanner (Warning, Error) przez czytnik ekranu | **rozwiązane w M55.5A** (§17): zdarzenie AT-SPI `Announcement` przy pojawieniu się banera, potwierdzone na Wayfire 0.11 (Polite dla Warning, Assertive dla Error, bez powtórzeń przy zmianie układu). Odczyt przez czytnik ekranu: NOT VALIDATED (brak Orca) |
| `M55.4-Q-06` | Geometria §22 | wartości robocze przyjęte przy odbiorze M55.4 |
| `M55.5-Q-01` | NavigationSidebar: wpis (`page tab`) udostępniał przez AT-SPI tylko akcję `SetFocus` | **rozwiązane w M55.5A** (§11): akcja `Press` w NavigationItem, ta sama logika co mysz i klawiatura; potwierdzone wywołaniem AT-SPI na Wayfire 0.11 |

## 24. Weryfikacja

Testy Qt Quick mierzą kolory na wyrenderowanych kontrolkach (renderer programowy, offscreen) w Light i Dark. Oczekiwane wartości pochodzą z tabel tego dokumentu, zapisanych w testach niezależnie od kodu stylu:
- `tests/style/tst_p1_controls.qml` — CheckBox, Switch, Slider, ComboBox;
- `tests/style/tst_p1_overlays.qml` — Dialog, Menu, przyciemnienie modalne;
- `tests/style/tst_p1_progress.qml` — ProgressBar, BusyIndicator;
- `tests/components/tst_components.qml` — komponenty `Tuxon.UI.Components`;
- `tests/style/tst_style_accessible.cpp` — role, nazwy, stany i wartości przez `QAccessibleInterface`.

Regresję wizualną Gallery sprawdza test `gallery_visual_regression` ([STYLE §4](../../library/STYLE.md#4-tuxonui-gallery)).
