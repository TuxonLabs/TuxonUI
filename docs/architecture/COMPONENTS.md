# TuxonUI — zakres i kryteria komponentów

**Wersja:** 1.0 (2026-12-31)
**Status:** zakres **ZATWIERDZONY** przez Project Ownera (M55: P0 + P1, razem 37 pozycji). **Stan realizacji (2027-01-02): 37/37 zaimplementowanych i odebranych** — P0 w M55.2 i M55.3, P1 w M55.4; odbiór końcowy M55 i [TuxonUI 0.1.0](../releases/TUXONUI-0.1.0.md). Mapy stan → token: [CONTROLS-P0](../design-language/components/CONTROLS-P0.md), [COMPONENTS-P1](../design-language/components/COMPONENTS-P1.md).

Powiązane: [architektura](ARCHITECTURE.md), [roadmapa](ROADMAP.md), [Typography System 1.0](../design-language/typography/TYPOGRAPHY-SYSTEM.md).

## Priorytety

| Priorytet | Znaczenie |
|---|---|
| **P0** | pierwsze działające MVP: fundament i kontrolki potrzebne każdej aplikacji i Gallery |
| **P1** | komplet dla pierwszej aplikacji na TuxonUI |
| **P2** | integracja powierzchni Tuxon Desktop (po M55) |
| **P3** | później, w tym przyszłe Control Center |

**M55 obejmuje P0 i P1.** Slider należy do P1.

Standardowe kontrolki Qt spoza P0 i P1 (np. RadioButton, SpinBox, TabBar) korzystają z udokumentowanego i przetestowanego stylu zapasowego. Nie przedstawia się ich jako w pełni wystylizowanych komponentów TuxonUI ([architektura §6](ARCHITECTURE.md#6-qt-quick-controls-2--zatwierdzone)).

Moduły:
- **UI** = `Tuxon.UI`;
- **St** = styl QQC2 `Tuxon.UI.Style`;
- **C** = `Tuxon.UI.Components`.

## 1. Wspólne kryteria odbioru (każdy komponent)

| ID | Kryterium |
|---|---|
| K-01 | Wyłącznie tokeny semantyczne: brak literałów kolorów, `Qt.rgba`, `Qt.lighter` i podobnych (Color System D-5, D-6); sprawdza test statyczny. Jedyny wyjątek: `"transparent"` jako techniczne oznaczenie braku wypełnienia ([FOUNDATION-API §5](../library/FOUNDATION-API.md#5-rozstrzygnięcia-project-ownera-2026-12-31-odbiór-m552), decyzja PO z 2026-12-31) |
| K-02 | Poprawny wygląd w Light i Dark; przełączenie w locie bez ostrzeżeń i `undefined` |
| K-03 | Stany disabled, hovered, pressed, focused (i checked lub selected, jeśli dotyczy) są rozróżnialne nie tylko kolorem |
| K-04 | Obsługa klawiaturą zgodna z semantyką Templates; `FocusIndicator` przy `visualFocus` |
| K-05 | `Accessible.role` i `Accessible.name` ustawione lub dziedziczone z Templates |
| K-06 | Rozmiary pochodne od rozmiaru fontu. Poprawny układ przy skali ekranu 1,0×, 1,5× i 2,0× oraz przy powiększeniu samego tekstu (`Theme.textScale`) do 2,0 ([Typography System §5](../design-language/typography/TYPOGRAPHY-SYSTEM.md#5-skalowanie--zatwierdzone)) |
| K-07 | Polskie znaki w Selawiku i Noto Sans bez obcięć |
| K-08 | Działa offscreen i poza Tuxon Desktop; bez zależności od kompozytora |
| K-09 | Strona w Gallery ze wszystkimi stanami |
| K-10 | Test Qt Quick (tworzenie, stany, klawiatura, przełączenie motywu) i `qmllint` bez ostrzeżeń |
| K-11 | Nagłówek SPDX LGPL-3.0-or-later; dokumentacja publicznych właściwości; **udokumentowane mapowanie stan komponentu → token semantyczny** (§1.1) |

### 1.1 Wymaganie dokumentacyjne K-11: mapowanie stanów na tokeny

Dla każdego komponentu z widocznymi stanami dokumentacja zawiera tabelę **stan komponentu → token semantyczny**. Wymaganie wynika z [zasady spójności wizualnej](../design-language/VISUAL-CONSISTENCY-PRINCIPLE.md) i umożliwia przyszłą integrację innych technologii ([architektura §12](ARCHITECTURE.md#12-spójność-wizualna-i-przyszła-integracja-cross-toolkit)).

| Element wymagania | Treść |
|---|---|
| stany obowiązkowe | normal, hover, pressed, focus (fokus klawiatury, `visualFocus`), disabled |
| stany zależne od komponentu | wszystkie, które komponent ma, np. checked, unchecked, indeterminate, selected, current, open lub expanded, read-only, error lub invalid, placeholder, dragging, busy; kombinacje wymagające osobnych wartości (np. checked + hover, selected + disabled) |
| właściwości wizualne | tło, tekst lub pierwszy plan, ikona, obramowanie, wskaźnik fokusu, powierzchnia lub efekt, jeśli zmieniają się ze stanem |
| wartość w komórce | wyłącznie nazwa tokenu semantycznego ze ścieżki pliku tokenów (np. `text.primary`), nigdy wartość koloru ani wyrażenie QML |
| różnice Light i Dark | tylko wtedy, gdy rola tokenu różni się między motywami |
| rozróżnialność | opis, czym poza kolorem różni się stan (K-03) |
| miejsce dokumentu | dokumentacja komponentów TDL w formacie niezależnym od technologii (Markdown). Styl QML stosuje tabelę, a nie odwrotnie |
| użycie poza QML | tabela musi wystarczać do odtworzenia stanów w stylu Qt Widgets i w motywie GTK bez czytania kodu QML |
| brakujący token | oznaczenie `TBD` i zgłoszenie do decyzji Project Ownera; w ramach komponentu nie tworzy się nowych tokenów ani wartości |

## 2. Fundamenty

| Komponent | Prio | Moduł | Kryteria szczególne |
|---|---|---|---|
| Theme (tryb, wynik, status) | **P0** | UI | tabela [Color System §5.9](../design-language/color/COLOR-SYSTEM.md#59-tabela-rozstrzygania-motywu) w testach; hierarchia jawny wybór → źródło wstrzyknięte → portal → Qt → Light; brak portalu daje Light z właściwym statusem |
| Tokens (kolory) | **P0** | UI | ścieżki zgodne z D-14; walidator PASS; każdy publiczny token ma wartość w obu motywach; źródło: Color System 1.4 |
| Tokens (typografia, odstępy, promienie, wysokości, fokus, ruch) | **P0** | UI | [Foundation Tokens](../design-language/foundation/FOUNDATION-TOKENS.md); ruch jako wartość robocza; reduced motion wyłącza animacje niekonieczne |
| Typography | **P0** | UI | Selawik → Noto Sans → font systemowy Qt z diagnostyką; rozmiary, wagi i interlinie z tokenów; `Theme.textScale` |
| Effects (Resolved Effects) | **P0** | UI | reguła [ADAPTIVE-GLASS §6.1](../design-language/color/ADAPTIVE-GLASS.md); domyślnie Opaque |
| Surface (Opaque / Tinted) | **P0** | UI | Opaque zawsze; Tinted warunkowo, jako osobny materiał, tylko z `text.primary` (R-06); Full Glass poza M55 |
| FocusIndicator | **P0** | UI | widoczny na każdej powierzchni (R-05) |
| Separator | **P0** | UI | `border.default` |
| Icon | **P0** | UI | ikona z nazwy motywu, kolor z tokenów; zestaw ikon nierozstrzygnięty (`VB-TBD-03`), więc tylko wyświetlanie |

## 3. Kontrolki (styl QQC2)

| Komponent | Prio | Kryteria szczególne |
|---|---|---|
| Label | **P0** | kolory `text.*`, Typography |
| Button (w tym wariant akcentowy i destrukcyjny) | **P0** | Enter i Spacja; wariant destrukcyjny `status.error` |
| ToolButton | **P0** | ToolTip z nazwą przy samej ikonie |
| TextField | **P0** | zaznaczenie `state.selection.*`; fokus przez obramowanie i `FocusIndicator` |
| ScrollBar, ScrollView | **P0** | widoczny przy przewijaniu klawiaturą |
| ItemDelegate | **P0** | wskaźnik zaznaczenia nie tylko tłem (R-08) |
| ToolTip | **P0** | opóźnienie; dostępna nazwa |
| Popup (baza) | **P0** | podstawa Menu, Dialog i ComboBox; `surface.overlay`; przyciemnienie modalne `surface.scrim` (D-27, `TBD-C04` zamknięte); Escape |
| Dialog (przyciski standardowe) | **P1** | fokus na pierwszym polu albo bezpiecznym przycisku; Escape anuluje |
| Menu, MenuItem, MenuSeparator | **P1** | strzałki, Escape, mnemoniki |
| ComboBox | **P1** | otwieranie klawiaturą; lista jako Popup |
| Switch | **P1** | stan widoczny nie tylko kolorem |
| CheckBox | **P1** | stan nieokreślony |
| ProgressBar | **P1** | stan nieokreślony; wartość w `Accessible` |
| BusyIndicator | **P1** | reduced motion daje statyczny wskaźnik |
| Slider | **P1** | krok klawiaturą, PageUp i PageDown, Home i End; wartość w `Accessible` |
| RadioButton | P3 | grupa i strzałki |
| TextArea | P3 | — |
| SpinBox | P3 | — |
| TabBar, TabButton | P3 | — |
| Drawer | P3 | — |

## 4. Kontenery i nawigacja (komponenty złożone)

| Komponent | Prio | Kryteria szczególne |
|---|---|---|
| Card | **P1** | tytuł jako nagłówek dla `Accessible`; `surface.base` |
| Section, PageHeader | **P1** | poziom nagłówka |
| NavigationItem | **P1** | tryb kompaktowy z ToolTip; R-08 |
| NavigationSidebar | **P1** | strzałki w liście; tryb kompaktowy poniżej progu |
| SearchField | **P1** | Escape czyści; strzałka w dół przechodzi do wyników |
| SegmentedControl | **P1** | rola grupy przycisków opcji |
| Frame | P3 | — |
| GroupBox | P3 | — |
| Breadcrumbs | P3 | rola nawigacji |
| SettingsItem (wiersz ustawienia) | P3 | etykieta, opis i kontrolka jako jedna jednostka dostępności |

## 5. Komunikaty i stany

| Komponent | Prio | Kryteria szczególne |
|---|---|---|
| InfoBanner | **P1** | warianty `status.*`; ikona i tekst, nie tylko kolor; rola alertu |
| EmptyState | **P1** | tekst i opcjonalne działanie |
| LoadingState | **P1** | BusyIndicator i tekst |
| ErrorState | **P1** | wariant EmptyState z `status.error` |
| StatusIndicator | **P1** | kształt lub tekst, nie tylko kolor |
| Badge | P2 | — |

## 6. Dane

| Element | Prio | Kryteria szczególne |
|---|---|---|
| styl delegatu listy (ItemDelegate) i nagłówek listy | **P1** | zaznaczenie, hover i fokus wiersza; sortowanie kolumn ogłaszane w `Accessible` |
| styl `TableView` i `HorizontalHeaderView` | P3 | — |

**Poza biblioteką:** wykresy, modele danych i całe powierzchnie powłoki (np. panel, launcher, ustawienia szybkie). Biblioteka daje im tylko tokeny i kontrolki. Komponenty powłoki Tuxon Desktop to osobny etap po M55 (P2).

## 7. Podsumowanie zakresu M55

| Priorytet | Liczba | W M55 |
|---|---|---|
| P0 | 17 (9 fundamentów, 8 kontrolek) | tak |
| P1 | 20 (8 kontrolek ze Sliderem, 6 kontenerów i elementów nawigacji, 5 stanów, styl list) | tak |
| **P0 + P1** | **37** | **zakres M55** |
| P2 | 1 (Badge) oraz komponenty powłoki | nie (etap po M55) |
| P3 | 10 | nie |
