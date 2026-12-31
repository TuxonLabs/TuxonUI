<!--
SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)

SPDX-License-Identifier: CC-BY-4.0
-->

# Kontrolki P0 — mapowanie stanów na tokeny (K-11)

**Wersja:** 0.1 (2026-12-31)
**Status:** **PROJEKT DO OCENY WIZUALNEJ** Project Ownera w Gallery (etap M55.3). Zestawienie tokenów, geometrii i rozróżnialności stanów jest propozycją wykonawczą. Nie jest decyzją Project Ownera.

Powiązane:
- [Color System 1.2](../color/COLOR-SYSTEM.md), [tokeny kolorów](../color/COLOR-TOKENS.md), [dostępność kolorów](../color/COLOR-ACCESSIBILITY.md);
- [Foundation Tokens 1.0](../foundation/FOUNDATION-TOKENS.md), [Typography System 1.0](../typography/TYPOGRAPHY-SYSTEM.md);
- [Visual Surfaces](../VISUAL-SURFACES.md) (§6: stany interakcji);
- [komponenty TuxonUI](../../architecture/COMPONENTS.md) (K-01…K-11).

## 1. Zasady dokumentu

- Dokument jest **niezależny od technologii**. Wystarcza do odtworzenia stanów w stylu Qt Widgets i w motywie GTK bez czytania kodu QML. Styl QML (`Tuxon.UI.Style`) stosuje te tabele, a nie odwrotnie.
- W komórkach są wyłącznie **nazwy tokenów** z plików tokenów:
  - kolory: ścieżki Color System 1.2, np. `text.primary`;
  - wymiary: ścieżki Foundation Tokens 1.0, np. `space.sm`.
- **„brak”** oznacza, że element nie jest rysowany (brak wypełnienia lub obramowania). Nie jest to kolor.
- Rola tokenu nie różni się między Light i Dark, chyba że tabela mówi inaczej. Różnią się tylko wartości tokenów.
- Każdy stan, którego tabela nie wymienia, przyjmuje wartości stanu normal.
- Pierwszeństwo stanów (od najwyższego): disabled → pressed → checked lub selected → hover → normal. Focus klawiatury dodaje się do każdego z nich.
- **Brakujący token:** `TBD` i wpis w §11. W ramach kontrolki nie tworzy się nowych kolorów ani wymiarów.

## 2. Elementy wspólne

| Element | Specyfikacja |
|---|---|
| typografia etykiet | rola `body` (`type.body`, `typeLineHeight.body`, `typeWeight.body`). Rozmiar i interlinia mnożone przez skalę tekstu, z zaokrągleniem do piksela logicznego |
| typografia pomocnicza (ToolTip) | rola `caption` |
| ikona | rozmiar `size.icon`; kolor taki jak etykieta w danym stanie, o ile aplikacja nie poda własnego |
| wysokość minimalna | `size.standard`. Kontrolka rośnie, gdy treść z dopełnieniem jest wyższa (tekst powiększony, wiele wierszy) |
| zaokrąglenie kontrolek | `radius.item` |
| zaokrąglenie powierzchni wyskakujących (Popup) | `radius.card` |
| grubość obramowania | `border.width` |
| wskaźnik fokusu | pierścień grubości `focus.width`, kolor `state.focus`, w odstępie `focus.gap` od krawędzi kontrolki (na zewnątrz). Promień pierścienia = promień kontrolki + `focus.gap` + `focus.width`. Widoczny tylko przy fokusie z klawiatury. Odstęp rozwiązuje R-05 (pierścień nie przylega do wypełnienia akcentowego) |
| fokus wewnątrz listy (ItemDelegate) | ten sam pierścień, wpisany w obszar wiersza (zewnętrzna krawędź pierścienia = krawędź tła wiersza), aby nie zachodził na sąsiednie wiersze |
| ruch | podświetlenie hover: pojawia się w czasie `motion.fast` po wejściu wskaźnika, utrzymuje się bez ograniczenia czasu, dopóki wskaźnik pozostaje nad kontrolką (także przy przesuwaniu nad tekstem, ikoną i tłem), i wygasa w czasie `motion.normal` po opuszczeniu kontrolki; stan pressed pojawia się i znika natychmiast, a po zwolnieniu nad kontrolką widoczny jest od razu stan hover; kontrolki nieaktywne nie reagują na hover ani na naciśnięcie. Pojawienie się Popup i ToolTip: przejście krycia `motion.fast`. Przy ograniczeniu ruchu (reduced motion) wszystkie zmiany są natychmiastowe |
| kursor wskaźnika | bez zmian; styl nie zmienia kursora |

**Rozróżnialność stanów (K-03).** Stany różnią się nie tylko odcieniem:
- **focus:** kształt (pierścień);
- **disabled:** wyraźnie niższy kontrast etykiety (`text.disabled`) i brak reakcji na wskaźnik;
- **hover i pressed:** zmiana jasności tła, a w kontrolkach z obramowaniem także zmiana obramowania;
- **checked i selected:** wypełnienie albo dodatkowy znacznik (pasek), a nie tylko tło (R-08).

Zmiana jasności tła przy hover i pressed jest jedynym sygnałem tych chwilowych stanów, tak jak w innych systemach. Ocenę wystarczalności zostawiam Project Ownerowi (§11, `M55.3-Q-01`).

## 3. Label

| Stan | Tekst | Tło |
|---|---|---|
| normal | `text.primary` | brak |
| disabled | `text.disabled` | brak |
| odnośnik w tekście | `accent.text` | brak |

Typografia: `body`. Tekst drugorzędny i pomocniczy wybiera aplikacja przez rolę tekstu (`text.secondary`, `text.tertiary`) i rolę typograficzną; kontrolka nie ma osobnych wariantów.

## 4. Button

Wymiary:
- wysokość minimalna `size.standard`;
- dopełnienie poziome `space.lg`, pionowe `space.sm`;
- odstęp ikona–tekst `space.sm`;
- zaokrąglenie `radius.item`.

### 4.1 Wariant standardowy

| Stan | Tło | Tekst i ikona | Obramowanie |
|---|---|---|---|
| normal | `surface.base` | `text.primary` | `border.default` |
| hover | `state.hover` | `text.primary` | `border.strong` |
| pressed | `state.pressed` | `text.primary` | `border.strong` |
| checked (przycisk przełączany) | `accent.primary` | `accent.foreground` | brak |
| checked + hover | `accent.hover` | `accent.foreground` | brak |
| checked + pressed | `accent.pressed` | `accent.foreground` | brak |
| disabled | `state.disabled` | `text.disabled` | `border.subtle` |
| disabled + checked | `state.disabled` | `text.disabled` | `border.default` |
| focus (klawiatura) | jak stan bazowy | jak stan bazowy | jak stan bazowy; pierścień fokusu §2 |

### 4.2 Wariant akcentowy (główna akcja)

| Stan | Tło | Tekst i ikona | Obramowanie |
|---|---|---|---|
| normal | `accent.primary` | `accent.foreground` | brak |
| hover | `accent.hover` | `accent.foreground` | brak |
| pressed | `accent.pressed` | `accent.foreground` | brak |
| disabled | `state.disabled` | `text.disabled` | brak |
| focus (klawiatura) | jak stan bazowy | jak stan bazowy | pierścień fokusu §2 w odstępie od wypełnienia (R-05) |

Uwaga: Dark `accent.foreground` na `accent.pressed` daje 3,79:1 (R-03, otwarte). Stan pressed jest chwilowy, ale WCAG nie przewiduje dla niego wyjątku (§11, `M55.3-Q-02`).

### 4.3 Wariant destrukcyjny

| Stan | Tło | Tekst i ikona | Obramowanie |
|---|---|---|---|
| normal | `surface.base` | `status.error` | `border.default` |
| hover | `status.error.surface` | `status.error` | `border.default` |
| pressed | `status.error.surface` | `status.error` | `status.error` |
| disabled | `state.disabled` | `text.disabled` | `border.subtle` |
| focus (klawiatura) | jak stan bazowy | jak stan bazowy | pierścień fokusu §2 |

Wariant destrukcyjny nie używa `state.hover` i `state.pressed`, bo Dark `status.error` daje na nich 4,40:1 i 3,83:1. Para `status.error` na `status.error.surface` daje 5,93:1 (Light) i 5,56:1 (Dark). Wypełnienie przycisku kolorem `status.error` wymagałoby pary pierwszego planu, której Color System nie definiuje.

### 4.4 Wariant płaski

Wariant płaski to przycisk bez tła w spoczynku, np. w paskach narzędzi.

| Stan | Tło | Tekst i ikona | Obramowanie |
|---|---|---|---|
| normal | brak | `text.primary` | brak |
| hover | `state.hover` | `text.primary` | brak |
| pressed | `state.pressed` | `text.primary` | brak |
| checked | `accent.primary` | `accent.foreground` | brak |
| disabled | brak | `text.disabled` | brak |

## 5. ToolButton

Wymiary:
- wysokość i szerokość minimalna `size.standard` (przycisk z samą ikoną jest kwadratowy);
- dopełnienie `space.sm`;
- zaokrąglenie `radius.item`.

Kolory jak w wariancie płaskim przycisku (§4.4). Przycisk z samą ikoną pokazuje dymek (ToolTip) z nazwą przycisku po opóźnieniu (§10) i ma tę nazwę jako nazwę dostępności.

## 6. TextField

Pole tekstowe to powierzchnia „wklęsła” (Visual Surfaces §2).

Wymiary:
- wysokość minimalna `size.standard`;
- dopełnienie poziome `space.md`, pionowe `space.sm`;
- zaokrąglenie `radius.item`;
- szerokość domyślna (implicitWidth) `5 × size.standard`. To wartość robocza implementacji, a nie token TDL; aplikacja zwykle ustala szerokość pola w układzie.

| Stan | Tło | Tekst | Obramowanie |
|---|---|---|---|
| normal | `surface.inset` | `text.primary` | `border.default` |
| hover | `surface.inset` | `text.primary` | `border.strong` |
| fokus (edycja, także po kliknięciu) | `surface.base` | `text.primary` | `border.focus`, grubość `focus.width` |
| fokus z klawiatury | jak fokus | jak fokus | jak fokus; dodatkowo pierścień fokusu §2 |
| tylko do odczytu (read-only) | `surface.base` | `text.primary` | `border.subtle` |
| nieprawidłowa wartość (walidator odrzuca tekst) | jak stan bazowy | `text.primary` | `status.error`, grubość `focus.width` |
| disabled | `state.disabled` | `text.disabled` | `border.subtle` |
| tekst podpowiedzi (placeholder) | — | `text.secondary` | — |
| zaznaczenie tekstu | `state.selection.background` | `state.selection.foreground` | — |
| kursor tekstowy | — | `text.primary` | — |

Uwagi:
- Granica pola w Light nie osiąga 3:1 (R-04): `border.default` 1,29:1, `border.strong` 1,84:1 wobec `background.primary`. Pole wyróżnia dodatkowo wypełnienie `surface.inset`. Rozstrzygnięcie R-04 należy do Project Ownera (§11, `M55.3-Q-03`).
- Placeholder używa `text.secondary`, a nie `text.tertiary`. Light `text.tertiary` na `surface.inset` daje 3,85:1 (R-01).
- Stan nieprawidłowej wartości jest sygnalizowany kolorem i grubością obramowania. Komunikat błędu tekstem dostarcza aplikacja (WCAG 1.4.1).

## 7. ScrollBar i ScrollView

Wymiary:
- grubość paska `space.lg`; uchwyt w spoczynku `space.xs`, przy wskazaniu lub przeciąganiu `space.sm`;
- uchwyt ma pełne zaokrąglenie (promień równy połowie grubości);
- minimalna długość uchwytu `size.compact`.

| Stan | Uchwyt | Tor |
|---|---|---|
| normal (treść dłuższa niż widok) | `text.tertiary` | brak |
| hover | `text.secondary` | `surface.inset` |
| pressed (przeciąganie) | `text.secondary` | `surface.inset` |
| disabled | `text.disabled` | brak |

Zachowanie:
- Pasek z polityką „w razie potrzeby” jest widoczny zawsze, gdy treść nie mieści się w widoku. Dzięki temu widać go także przy przewijaniu klawiaturą (kryterium P0).
- Uchwyt w spoczynku jest cienki i nie zasłania treści.
- Uchwyt jest elementem wymagającym 3:1 (WCAG 1.4.11): Light `text.tertiary` na `surface.base` 4,54:1, Dark 7,20:1.

ScrollView: pasek pionowy przy krawędzi końcowej (prawej, lewej przy układzie od prawej do lewej), poziomy przy dolnej. Paski nakładają się na treść.

## 8. ItemDelegate

Wymiary:
- wysokość minimalna `size.standard`;
- tło wiersza wcięte poziomo o `space.xs`, z zaokrągleniem `radius.item`;
- dopełnienie poziome `space.md`, pionowe `space.sm`;
- znacznik zaznaczenia: pasek szerokości `space.xs`, wysokości `typeLineHeight.body` (skalowanej z tekstem), przy krawędzi początkowej tła, z pełnym zaokrągleniem.

| Stan | Tło | Tekst i ikona | Znacznik zaznaczenia |
|---|---|---|---|
| normal | brak | `text.primary` | brak |
| hover | `state.hover` | `text.primary` | brak |
| pressed | `state.pressed` | `text.primary` | brak |
| selected (bieżący element listy, zaznaczony) | `state.selected` | `text.primary` | `state.indicator` |
| selected + hover | `state.hover` | `text.primary` | `state.indicator` |
| selected + pressed | `state.pressed` | `text.primary` | `state.indicator` |
| disabled | brak | `text.disabled` | brak |
| disabled + selected | `state.disabled` | `text.disabled` | `text.disabled` |
| focus (klawiatura) | jak stan bazowy | jak stan bazowy | pierścień fokusu wpisany w tło wiersza (§2) |

Zaznaczenie nie jest przekazywane wyłącznie tłem (R-08). Pasek zaznaczenia i pierścień fokusu rysowany wewnątrz wiersza mają kolor `state.indicator` (Color System 1.2, D-25), bo leżą na wypełnieniu wiersza: na `state.selected` / `state.hover` / `state.pressed` daje to 5,35 / 4,64 / 3,96:1 (Light) i 6,13 / 4,27 / 3,49:1 (Dark). `state.indicator` nie jest używany na wypełnieniach akcentowych ani destrukcyjnych (tam < 3:1); pierścień fokusu wokół kontrolki (na powierzchni) pozostaje `state.focus`. Geometria paska i pierścienia bez zmian.

## 9. Popup (baza)

Popup jest bazą Menu, Dialog i ComboBox (P1).

Wymiary:
- dopełnienie `space.md`;
- zaokrąglenie `radius.card`.

| Element | Token |
|---|---|
| tło | `surface.overlay` |
| obramowanie | `border.default`, grubość `border.width` |
| tekst | `text.primary` |
| warstwa pod popupem modalnym | **brak (TBD)**: krycie `surface.backdrop` nie jest zdefiniowane (`TBD-C04`). Popup modalny blokuje wejście, ale nie przyciemnia treści |

Zachowanie:
- Escape zamyka popup;
- kliknięcie poza popupem zamyka go zgodnie z polityką zamykania kontrolki;
- przejście krycia `motion.fast`, przy ograniczeniu ruchu natychmiastowe.

Głębię wyraża tylko kolor roli i obramowanie. Tokenów cieni jeszcze nie ma (`VB-TBD-05`). W Light `surface.overlay` ma tę samą wartość co `surface.base`, więc popup nad białą powierzchnią oddziela wyłącznie obramowanie (§11, `M55.3-Q-04`).

## 10. ToolTip

Wymiary:
- dopełnienie poziome `space.sm`, pionowe `space.xs`;
- zaokrąglenie `radius.item`.

| Element | Token |
|---|---|
| tło | `surface.overlay` |
| obramowanie | `border.default` |
| tekst | `text.primary`, rola `caption` |

Zachowanie:
- pojawia się po opóźnieniu i znika po opuszczeniu kontrolki;
- tekst dymka jest jego nazwą dostępności;
- opóźnienie: **TBD**, bo Foundation Tokens nie mają tokenu opóźnienia dymka. Wartość robocza to systemowe opóźnienie interakcji Qt (`QStyleHints::mousePressAndHoldInterval`), a nie nowa stała (§11, `M55.3-Q-05`).

Dymek nie używa powierzchni odwróconej, bo Color System jej nie definiuje (`TBD-C05`).

## 11. Otwarte kwestie (do decyzji Project Ownera)

| ID | Kwestia | Stan w M55.3 |
|---|---|---|
| `M55.3-Q-01` | Czy zmiana jasności tła wystarcza do rozróżnienia hover i pressed (K-03), czy potrzebny jest dodatkowy sygnał | **zamknięte (Color System 1.2, D-25):** wyraźniejsze `state.hover` i `state.pressed` zatwierdzone po ocenie w Gallery; w kontrolkach z obramowaniem także zmiana obramowania |
| `M55.3-Q-02` | R-03: Dark `accent.foreground` na `accent.pressed` 3,79:1 w przycisku akcentowym (pressed) | tokeny bez zmian; wynik pomiaru w raporcie |
| `M55.3-Q-03` | R-04: granica pól i przycisków w Light poniżej 3:1 | dodatkowe wypełnienie `surface.inset` w polu tekstowym |
| `M55.3-Q-04` | Brak tokenów cieni i elewacji (`VB-TBD-05`); w Light popup na `surface.base` oddziela tylko obramowanie | `border.default` |
| `M55.3-Q-05` | Brak tokenu opóźnienia ToolTip | systemowe opóźnienie interakcji Qt |
| `M55.3-Q-06` | R-10: `text.secondary` na `state.hover` / `state.pressed` poniżej 4,5:1 (Light 4,29 / 3,67; Dark pressed 3,72) | kontrolki P0 używają na tych stanach `text.primary` (≥ 5,58:1) |
| `TBD-C04` | Krycie `surface.backdrop` | popup modalny bez przyciemnienia |
| `TBD-C05` | Powierzchnia odwrócona (np. dla dymków) | dymek na `surface.overlay` |
