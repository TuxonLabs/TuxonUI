# Visual Surfaces 1.0 — system powierzchni Tuxon

**Część:** [Visual Baseline 1.0](VISUAL-BASELINE.md)
**Status:** PROPOZYCJA do akceptacji Project Ownera (Visual Baseline 1.0)
**Data:** 2026-12-18
**Źródło kolorów:** [Color System 1.0](color/COLOR-SYSTEM.md) — wszystkie kolory pochodzą z tokenów semantycznych zdefiniowanych w [tokens/tuxon-color-tokens-1.0.json](color/tokens/tuxon-color-tokens-1.0.json). Ten dokument **nie definiuje wartości kolorów** i nie powtarza tabel tokenów — odsyła do nich.

## 1. Cel

Ten dokument ustala, **jakie rodzaje powierzchni** istnieją w interfejsie Tuxona, jak się na siebie nakładają i kiedy wolno użyć którego materiału. Jest wspólną podstawą dla dziewięciu powierzchni opisanych w [VISUAL-BASELINE.md §6](VISUAL-BASELINE.md#6-dziewięć-powierzchni-interfejsu) i dla przyszłych komponentów `Tuxon*`.

Rozróżniane są dwie osie:

- **rola powierzchni** (background, base, raised, overlay, inset, backdrop) — *gdzie* powierzchnia leży w hierarchii;
- **materiał** (Opaque Surface, Tinted Surface, Full Glass) — *z czego* jest wykonana powierzchnia, która może korzystać z Adaptive Glass.

## 2. Role powierzchni

| Rola | Token semantyczny | Przeznaczenie | Leży na | Typowe treści |
|---|---|---|---|---|
| **Background** | `background.primary`, `background.secondary` | najniższy poziom: tło okna aplikacji, kanwa robocza; tło pulpitu, gdy brak tapety (§5) | — | obszar roboczy, kanwa układu monitorów |
| **Base surface** | `surface.base` | podstawowa powierzchnia komponentu powłoki lub karty | background, tapeta | pasek panelu, ciało popupu, karta powiadomienia, karta OSD |
| **Raised surface** | `surface.raised` | element wyróżniony **wewnątrz** base: wiersz kontrolki, kafel, przycisk drugorzędny | base | wiersze Quick Settings, kafle przełączników, przyciski akcji |
| **Overlay** | `surface.overlay` | powierzchnia tymczasowa ponad zawartością: menu, popup, dialog | dowolna (zwykle tapeta lub okna) | Launcher, Quick Settings, Overview, menu kontekstowe |
| **Inset** | `surface.inset` | powierzchnia „wklęsła” w obrębie base/overlay: pole edycji, rozwinięta lista, osadzony podgląd | base, overlay | pole wyszukiwania, rozwinięta lista Wi-Fi, miniatura obszaru roboczego |
| **Backdrop** | `surface.backdrop`; warstwa: `surface.scrim` | warstwa przyciemniająca pod powierzchnią modalną | cała zawartość pod modalem | tło pod modalnym dialogiem lub Overview — **krycie: `surface.scrim`, Light 40%, Dark 56% (Color System 1.4, D-27)** |

Obramowania i separatory: `border.subtle` (dekoracyjne), `border.default`, `border.strong`, `border.focus`. Na glass — `glass.border`. Zasady kontrastu obramowań: [COLOR-ACCESSIBILITY.md](color/COLOR-ACCESSIBILITY.md#5-rekomendacje-dla-project-ownera), R-04.

### 2.1 Zasady ról

1. **Jedna rola — jeden token.** Rola powierzchni wybiera token; komponent nie wybiera odcienia. Nowa rola wymaga decyzji Project Ownera i zmiany Color System, nie lokalnego koloru.
2. **Raised i inset są względne.** Raised i inset istnieją wyłącznie wewnątrz base lub overlay. Nie zagnieżdża się raised w raised ani inset w inset — głębsza hierarchia jest sygnałem, że układ trzeba uprościć.
3. **Overlay jest jeden na raz w danym kontekście.** Popup nie otwiera kolejnego popupu nad sobą. Szczegóły rozwija się w miejscu (inset pod wierszem), a nie w nowej warstwie. Zgodne z obecnym kontraktem TDE: QML zgłasza tylko `closeRequested()`, o zamykaniu innych popupów decyduje C++.
4. **Background nie jest powierzchnią interaktywną.** Kontrolki leżą na base, raised lub overlay.
5. **Kierunek głębi zależy od motywu, nie od roli.** W Dark Elegant `surface.raised` jest jaśniejsze od `surface.base` (głębia przez rozjaśnienie). W Modern Light `surface.raised` jest lekko zabarwione na tle białego `surface.base` (głębia przez ton i obramowanie). Komponent używa tej samej roli w obu motywach i nie rozgałęzia logiki (Color System, §4 p. 3).

## 3. Model głębi

Głębia w Tuxonie jest **kontrolowana**: kilka wyraźnych poziomów zamiast płynnej skali.

| Poziom | Nazwa | Powierzchnie | Relacja z warstwą compositora (stan TDE, informacyjnie) |
|---|---|---|---|
| L0 | Pulpit | tapeta lub `background.primary` | warstwa tła — właściciel: `VB-TBD-01` |
| L1 | Okna i panel | okna aplikacji (background + base), panel (base) | okna: zwykłe powierzchnie; panel: layer-shell z exclusive zone |
| L2 | Elementy w obrębie L1/L3 | raised, inset | ta sama powierzchnia co rodzic |
| L3 | Overlay | Launcher, Quick Settings, Overview; opcjonalnie backdrop pod spodem | layer-shell Overlay |
| L4 | Komunikaty przejściowe | powiadomienia, Audio OSD | layer-shell Overlay, bez fokusu |
| L5 | Blokada sesji | Lock Screen | ext-session-lock — oddzielna granica bezpieczeństwa |

Zasady:

1. **Wyższy poziom nigdy nie jest mniej czytelny niż niższy.** Overlay i komunikaty muszą odcinać się od tego, co pod nimi, niezależnie od tapety i okien (stąd obowiązkowy Opaque Surface — §4).
2. **Głębię wyrażają kolor roli i obramowanie.** Cienie nie są jeszcze zdefiniowane — brak tokenów elewacji i cieni (`VB-TBD-05`, następny etap TDL). Do czasu ich zdefiniowania głębia musi być czytelna bez cieni.
3. **L4 nie przesłania L3 w sposób blokujący.** Powiadomienia i OSD nie przyjmują fokusu ani wejścia wskaźnika (OSD) — kontrakt TDE bez zmian.
4. **L5 jest odrębny.** Lock Screen nie dziedziczy materiałów glass pokazujących zawartość sesji (§6.7 w [VISUAL-BASELINE.md](VISUAL-BASELINE.md#67-lock-screen)).

Mapowanie na warstwy layer-shell opisuje **obecny stan TDE** i nie jest zmieniane przez TuxonUI. TuxonUI dostarcza wygląd; umiejscowienie powierzchni należy do TDE.

## 4. Materiały (Adaptive Glass)

Materiały i ich kontrakt są zdefiniowane w [ADAPTIVE-GLASS.md](color/ADAPTIVE-GLASS.md#5-kontrakt-wariantów-powierzchni) (D-17, D-18). Tutaj — jak stosować je w rolach.

| Materiał | Definicja (Color System) | Status w Tuxonie | Stosowanie w rolach |
|---|---|---|---|
| **Opaque Surface** | nieprzezroczysty wariant bazowy; kolor: `TBD-G01` | **obowiązkowy** dla każdej powierzchni z glass | base, overlay, karty L4 — zawsze dostępny |
| **Tinted Surface** | `glass.surface` bez blur | opcjonalny per powierzchnia | base (panel), overlay, karty L4 — wg tabeli §4.2 |
| **Full Glass** | `glass.surface` + blur | opcjonalny per powierzchnia | j.w. |

Role **raised**, **inset**, **background** i **backdrop** nie mają wariantów glass. Raised i inset leżą na powierzchni glass jako nieprzezroczyste elementy swoich tokenów, dzięki czemu kontrolki i pola tekstowe mają przewidywalny kontrast.

### 4.1 Zasady materiałów

1. **Najpierw Opaque.** Każda powierzchnia jest projektowana i oceniana najpierw w Opaque Surface (G-5). Wariant glass jest dodatkiem.
2. **Glass tylko tam, gdzie pod spodem jest coś, co warto pokazać.** Glass ma sens na powierzchniach unoszących się nad tapetą lub oknami (panel, overlay, komunikaty), nie w treści aplikacji.
3. **Tekst na glass jest ograniczony.** Do czasu decyzji w sprawie R-06/R-07 na Tinted Surface i Full Glass gwarancję kontrastu niezależnie od podłoża ma tylko `text.primary`. `text.secondary` (Light) i `text.tertiary` (oba motywy) wymagają raised/inset pod spodem albo pozostania przy Opaque ([COLOR-ACCESSIBILITY.md §4.3](color/COLOR-ACCESSIBILITY.md#43-glass--kompozycja-alfa)).
4. **Jedna powierzchnia — jeden materiał.** Nie łączy się Full Glass i Opaque w obrębie tej samej powierzchni (np. pół panelu szklane, pół nie). Wyjątek: raised/inset na glass (zasada wyżej).
5. **Spójność między powierzchniami jednego poziomu.** Jeżeli Resolved Effects pozwala na Full Glass, wszystkie powierzchnie L3, które definiują Full Glass, używają go jednocześnie. Rozstrzyga resolver, nie komponent ([ADAPTIVE-GLASS.md §6.1](color/ADAPTIVE-GLASS.md#61-reguła-rozstrzygania)).
6. **Glass nie przenosi informacji.** Żaden stan (aktywny, zaznaczony, błąd) nie jest wyrażany przez zmianę przezroczystości lub blur.

### 4.2 Dopuszczalne materiały per powierzchnia (propozycja)

| Powierzchnia | Opaque Surface | Tinted Surface | Full Glass | Uzasadnienie |
|---|---|---|---|---|
| Panel / Taskbar | obowiązkowy | dopuszczalny | dopuszczalny | stała, wąska powierzchnia nad tapetą i oknami; mało tekstu (`text.primary`, ikony) |
| Launcher / Start | obowiązkowy | dopuszczalny | dopuszczalny | overlay nad pulpitem; tekst etykiet na raised/inset albo `text.primary` |
| Overview | obowiązkowy | — | — | duża powierzchnia z miniaturami okien; glass utrudniałby odczyt miniatur — 1.0 bez glass |
| Quick Settings | obowiązkowy | dopuszczalny | dopuszczalny | overlay; kontrolki na raised, listy na inset |
| Notification Popup | obowiązkowy | dopuszczalny | dopuszczalny | tekst treści na glass tylko po rozstrzygnięciu R-06/R-07; do tego czasu treść drugorzędna wymaga Opaque |
| Audio OSD | obowiązkowy | dopuszczalny | dopuszczalny | mało tekstu, krótki czas wyświetlania |
| Lock Screen | obowiązkowy | tylko w scenie (§6.7 VB) | tylko w scenie (§6.7 VB) | nie może odsłaniać zawartości sesji |
| Display Settings | obowiązkowy | — | — | okno aplikacji z treścią roboczą; 1.0 bez glass |
| Desktop / Wallpaper | n/d | n/d | n/d | to podłoże, a nie powierzchnia z materiałem |

Intensywność (alfa) jest w 1.0 jedna na motyw (`glass.surface`). Zróżnicowanie per rodzaj powierzchni wymaga decyzji `TBD-G04`.

## 5. Tapeta jako podłoże

- Tapeta jest **podłożem** dla glass i najczęstszym tłem L1–L4. Jej jasność bezpośrednio wpływa na kontrast Tinted i Full Glass. Analityczne granice najgorszego przypadku (podłoże czarne/białe) opisuje [COLOR-ACCESSIBILITY.md §4.3](color/COLOR-ACCESSIBILITY.md#43-glass--kompozycja-alfa). Dowolna tapeta mieści się w tych granicach, więc reguły §4.1 p. 3 obowiązują niezależnie od wyboru tapety.
- Gdy tapeta jest niedostępna, pulpit wypełnia `background.primary` aktywnego motywu.
- Właściciel renderowania tapety, domyślna tapeta i jej warianty Light/Dark — `VB-TBD-01`, `VB-TBD-02`.

## 6. Stany interakcji na powierzchniach

Stany korzystają z tokenów `state.*` (Color System, §5 COLOR-TOKENS). Zasady wspólne dla wszystkich powierzchni:

| Stan | Prezentacja | Uwagi |
|---|---|---|
| Hover | tło `state.hover` | tylko elementy aktywne |
| Pressed | tło `state.pressed` | obecnie brak w TDE (Guidelines 0.1 §12) — Visual Baseline wymaga stanu pressed |
| Selected | tło `state.selected` **oraz** wskaźnik niezależny od koloru tła (pasek, ikona, pogrubienie) | R-08 |
| Focus (klawiatura) | obrys `state.focus` / `border.focus` z odstępem od wypełnienia | R-05; parametry geometryczne — tokeny Geometry (`VB-TBD-05`) |
| Disabled | tło `state.disabled`, tekst `text.disabled`; przyczyna w tekście drugorzędnym, gdy istnieje | bez wymogu kontrastu WCAG, ale musi być odróżnialny od aktywnego |
| Aktywny / włączony | wypełnienie `accent.primary` + `accent.foreground` (przełączniki, wybrane opcje) | |
| Błąd / ostrzeżenie / sukces / informacja | `status.*` (`.value` dla tekstu/ikony, `.surface` dla tła komunikatu) | nigdy wyłącznie kolorem (WCAG 1.4.1) |

Tokeny `accent.strong`, `accent.bright` i `accent.pressed` nie są używane do czasu rozstrzygnięcia `TBD-C01`…`TBD-C03` (rekomendacja w COLOR-TOKENS §9).

## 7. Kwestie otwarte (dotyczące powierzchni)

| ID | Kwestia | Dlaczego wymaga osobnej decyzji |
|---|---|---|
| `TBD-G01` | kolor Opaque Surface | Color System — bez niego żadna powierzchnia glass nie spełnia kontraktu D-17 |
| ~~`TBD-C04`~~ | krycie `surface.backdrop` — **zamknięte** w Color System 1.4 (D-27): `surface.scrim` | Color System |
| `TBD-G04` | poziomy intensywności glass per rodzaj powierzchni | Color System |
| `VB-TBD-01` | właściciel renderowania tapety (L0) | TDE nie ma obecnie powierzchni tapety (`autostart_wf_shell = false`); decyzja architektoniczna TDE |
| `VB-TBD-05` | tokeny Geometry / Elevation (promienie, cienie, grubość obrysów, odstępy) | następny etap TDL; poza zakresem Visual Baseline |

Pełna lista kwestii otwartych Visual Baseline: [VISUAL-BASELINE.md §9](VISUAL-BASELINE.md#9-kwestie-otwarte).
