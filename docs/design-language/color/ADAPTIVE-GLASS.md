# Adaptive Glass — specyfikacja 1.0

**Część:** [Tuxon Color System 1.4](COLOR-SYSTEM.md)
**Status:** zasady i kontrakt wariantów **ZATWIERDZONE** (D-17, D-18); wartości `glass.surface` i `glass.border` **WSTĘPNIE ZATWIERDZONE** (baza); pozostałe parametry `TBD`
**Data dokumentu:** 2026-12-18 (konsolidacja F-03: 2026-12-18)
**Źródło wartości:** [tokens/tuxon-color-tokens-1.4.json](tokens/tuxon-color-tokens-1.4.json) — grupa `glass` (D-15); wartości glass są identyczne w wersjach 1.0–1.4

## 1. Czym jest Adaptive Glass

Adaptive Glass to element języka wizualnego Tuxon (kierunek Soft Glass): półprzezroczysta, opcjonalnie rozmyta powierzchnia, przez którą prześwituje to, co znajduje się pod nią. „Adaptive” oznacza, że intensywność efektu zależy od aktywnego motywu i rodzaju powierzchni.

## 2. Zasady (ZATWIERDZONE)

| # | Zasada |
|---|---|
| G-1 | Intensywność przezroczystości zależy od **aktywnego motywu** i **rodzaju powierzchni**. |
| G-2 | Glass jest **opcjonalnym** efektem wizualnym. |
| G-3 | **Blur nie może być warunkiem** czytelności tekstu ani poprawnego działania interfejsu. |
| G-4 | Każda powierzchnia glass ma **czytelny wariant zastępczy bez blur**. |
| G-5 | **Kolejność projektowania:** najpierw nieprzezroczysty fallback, dopiero potem opcjonalny blur i tint. |
| G-6 | System musi uwzględniać **reduced transparency**. |

Konsekwencja G-3…G-5: każda powierzchnia glass jest projektowana i walidowana w wariantach Opaque Surface / Tinted Surface / Full Glass (§5). Full Glass nie jest wariantem referencyjnym czytelności — jest nim Opaque Surface.

## 3. Wartości (WSTĘPNIE ZATWIERDZONE)

| Token | Modern Light | Dark Elegant |
|---|---|---|
| `glass.surface` | `#D1FFFFFF` | `#D1182A40` |
| `glass.border` | `#A6FFFFFF` | `#1FFFFFFF` |

Wartości są zatwierdzoną bazą. Nie wolno ich zmieniać bez decyzji Project Ownera.

### 3.1 Notacja: `#AARRGGBB`

Wartości glass są kolorami **RGBA z kanałem alfa**, zapisanymi w notacji **`#AARRGGBB`** — alfa jako **pierwszy** bajt. Jest to notacja ciągów kolorów Qt (`QColor` / typ `color` w QML).

**Nie jest to notacja CSS `#RRGGBBAA`.** Odczytanie wartości w notacji CSS dałoby zupełnie inne kolory (np. `#D1FFFFFF` jako CSS = kolor `#D1FFFF` z pełnym kryciem). Narzędzia projektowe i eksportery muszą jawnie konwertować kolejność kanałów.

Za interpretacją `#AARRGGBB` przemawia też to, że składowe RGB obu wartości `glass.surface` są identyczne z `surface.base` danego motywu (`#FFFFFF` w Light, `#182A40` w Dark).

### 3.2 Rozkład wartości (obliczony z wartości zatwierdzonych)

| Token | Motyw | Alfa (hex) | Alfa (0–255) | Krycie | RGB | Uwagi |
|---|---|---|---:|---:|---|---|
| `glass.surface` | Light | `D1` | 209 | ≈ 82,0% | `#FFFFFF` | RGB = Light `surface.base` |
| `glass.surface` | Dark | `D1` | 209 | ≈ 82,0% | `#182A40` | RGB = Dark `surface.base` |
| `glass.border` | Light | `A6` | 166 | ≈ 65,1% | `#FFFFFF` | biała krawędź (highlight) |
| `glass.border` | Dark | `1F` | 31 | ≈ 12,2% | `#FFFFFF` | delikatna jasna krawędź |

Krycie = alfa / 255. Wartości procentowe są zaokrągleniem do celów opisowych; wiążący jest zapis hex.

Odpowiednik w QML (informacyjnie, bez implementacji): `Qt.rgba(1, 1, 1, 209/255)` ≡ `"#D1FFFFFF"`.

## 4. Kompozycja alfa

Kolor widoczny na ekranie to wynik kompozycji *source-over* tokenu glass na tym, co znajduje się pod nim:

```
wynik = α · kolor_glass + (1 − α) · kolor_podłoża       (dla każdego kanału R, G, B)
```

Wnioski dla projektowania i walidacji:

- Kontrast tekstu na glass **nie jest stały** — zależy od podłoża (tapeta, okna, inne powierzchnie).
- Ponieważ kompozycja jest liniowa w każdym kanale, a luminancja rośnie monotonicznie z każdym kanałem, jasność koloru wynikowego mieści się między kompozycją na czarnym (`#000000`) a na białym (`#FFFFFF`) podłożu. Te dwa przypadki wyznaczają **analityczne granice** najgorszego kontrastu bez blur. Blur uśrednia podłoże, więc nie wychodzi poza te granice (przy kompozycji w przestrzeni sRGB-gamma, jak domyślnie w Qt Quick; inna przestrzeń kompozycji wymaga ponownego obliczenia).
- Wyniki obliczeń dla obu motywów: [COLOR-ACCESSIBILITY.md §4.3](COLOR-ACCESSIBILITY.md#43-glass--kompozycja-alfa). Skrót: przy alfie `D1` tekst `text.primary` zachowuje kontrast ≥ 4.5:1 nawet w granicach skrajnych, natomiast `text.secondary` (Light, podłoże czarne) i `text.tertiary` (oba motywy) — nie.

## 5. Kontrakt wariantów powierzchni

Status: **ZATWIERDZONE** (D-17). Każda powierzchnia TuxonUI wykorzystująca Adaptive Glass jest definiowana w maksymalnie trzech wariantach:

| Poziom | Wariant | Obowiązkowość | Kolor powierzchni | Przezroczystość | Blur |
|---|---|---|---|---|---|
| 1 | **Opaque Surface** | **obowiązkowy** — wariant bazowy i fallback | nieprzezroczysty kolor Opaque Surface (wartość: `TBD-G01`) | nie | nie |
| 2 | **Tinted Surface** | opcjonalny | `glass.surface` (alfa), bez rozmycia | tak | nie |
| 3 | **Full Glass** | opcjonalny | `glass.surface` (alfa) + rozmycie podłoża | tak | tak (parametry: `TBD-G06`) |

### 5.1 Zasady dostępności wariantów

1. **Opaque Surface istnieje zawsze.** Powierzchnia glass bez zdefiniowanego Opaque Surface nie spełnia kontraktu.
2. **Opaque Surface jest projektowany jako pierwszy** (G-5). **Obowiązkowe kryterium akceptacji:** Opaque Surface musi umożliwiać spełnienie WCAG 2.2 AA dla właściwych elementów interfejsu powierzchni (tekst, ikony, stany, statusy, focus), bez udziału przezroczystości i blur. **Zgodność nie została jeszcze potwierdzona** — kolor Opaque Surface jest nieustalony (`TBD-G01`). Weryfikacja (V-8, V-9 w [COLOR-ACCESSIBILITY.md](COLOR-ACCESSIBILITY.md#3-zakres-walidacji)) musi nastąpić po zatwierdzeniu koloru; do tego czasu żadna powierzchnia glass nie może być uznana za spełniającą kontrakt D-17.
3. **Tinted Surface i Full Glass są opcjonalne** i definiowane per powierzchnia. Wariant może zostać zdefiniowany tylko wtedy, gdy nie obniża czytelności poniżej wymagań — należy to wykazać obliczeniem granicznym (§4) lub ograniczyć zestaw tokenów tekstu dopuszczonych na tym wariancie (zob. R-06, R-07 w [COLOR-ACCESSIBILITY.md](COLOR-ACCESSIBILITY.md#5-rekomendacje-dla-project-ownera)).
4. **Warianty różnią się wyłącznie wyglądem powierzchni.** Układ, treść, rozmiary, stany interakcji, fokus i funkcje komponentu są identyczne we wszystkich wariantach.
5. Blur i przezroczystość **nie mogą wpływać na czytelność ani funkcjonalność** komponentu.

### 5.2 Bezpieczny fallback

Opaque Surface jest **obowiązkowym fallbackiem** w każdej z sytuacji:

| Sytuacja | Wariant |
|---|---|
| blur niedostępny | Opaque Surface lub — jeśli przezroczystość jest dostępna i dozwolona, a powierzchnia go definiuje — Tinted Surface |
| przezroczystość wyłączona (przez użytkownika lub niedostępna) | Opaque Surface |
| aktywne reduced transparency | Opaque Surface |
| brak gwarancji poprawnego compositingu | Opaque Surface |
| informacja o możliwościach systemu nieznana lub niekompletna | Opaque Surface (brak gwarancji = brak możliwości) |
| żądany wariant nie jest zdefiniowany dla powierzchni | najbliższy niższy zdefiniowany wariant, ostatecznie Opaque Surface |

Fallback zawsze prowadzi „w dół” (Full Glass → Tinted Surface → Opaque Surface), nigdy w górę.

**Obserwacja (nie decyzja):** ponieważ RGB `glass.surface` jest równe `surface.base` danego motywu, naturalnym kandydatem na kolor Opaque Surface jest `surface.base` (ten sam kolor przy kryciu 100%). Wybór koloru — `surface.base`, `surface.overlay` lub inna wartość, także zależnie od rodzaju powierzchni — należy do Project Ownera (`TBD-G01`).

## 6. Architektura odpowiedzialności i rozstrzyganie efektów

Status: **ZATWIERDZONE** (D-16, D-18).

| Pojęcie | Znaczenie | Dostarcza |
|---|---|---|
| **User Preferences** | jakie efekty użytkownik **chce** włączyć (globalny przełącznik efektów, przezroczystość, blur; reduced transparency jako preferencja dostępności) | TDE lub jawny adapter |
| **System Capabilities** | jakie efekty są **faktycznie dostępne i bezpieczne** (np. przezroczystość z gwarancją poprawnego compositingu, blur) | TDE lub jawny adapter |
| **Resolved Effects** | jakie efekty **można ostatecznie zastosować** | resolver |

- **TuxonUI** definiuje wygląd i warianty komponentów (§5) oraz stosuje Resolved Effects.
- **TDE lub jawny adapter** dostarcza User Preferences i System Capabilities. TuxonUI nie odpytuje Wayfire IPC, KDE Plasma ani backendów TDE (D-16).
- **Resolver** wybiera bezpieczny wariant. Jego umiejscowienie i forma techniczna kontraktu należą do `TBD-G05` / `TBD-G06`; reguła poniżej jest niezależna od umiejscowienia.

### 6.1 Reguła rozstrzygania

Efekt jest stosowany tylko wtedy, gdy **jednocześnie** chce go użytkownik, system go zapewnia, a powierzchnia definiuje odpowiedni wariant:

```
transparencyAllowed = effectsEnabled ∧ transparencyEnabled ∧ ¬reducedTransparency
                      ∧ capability.transparency
blurAllowed         = transparencyAllowed ∧ blurEnabled ∧ capability.blur

wariant = Full Glass      jeśli blurAllowed         ∧ powierzchnia definiuje Full Glass
        = Tinted Surface  jeśli transparencyAllowed ∧ powierzchnia definiuje Tinted Surface
        = Opaque Surface  w pozostałych przypadkach
```

- Brakująca lub nieznana wartość którejkolwiek możliwości (`capability.*`) jest traktowana jako `false`.
- Preferencje i możliwości mogą zmieniać się w czasie działania; zmiana prowadzi do ponownego rozstrzygnięcia **bez restartu** (spójnie z D-7).
- Nazwy w regule są robocze i opisują logikę, nie API.

## 7. Reduced transparency i wyłączenie efektów przez użytkownika

| Sytuacja | Zachowanie |
|---|---|
| aktywne reduced transparency | Opaque Surface na wszystkich powierzchniach glass, niezależnie od pozostałych ustawień |
| użytkownik wyłącza globalny przełącznik efektów | Opaque Surface |
| użytkownik wyłącza przezroczystość | Opaque Surface |
| użytkownik wyłącza tylko blur | Tinted Surface tam, gdzie zdefiniowany i dozwolony; w pozostałych miejscach Opaque Surface |
| użytkownik ponownie włącza efekty | ponowne rozstrzygnięcie wg §6.1 — efekty wracają tylko tam, gdzie pozwalają System Capabilities |

- Przełączenie wariantu nie zmienia układu ani funkcji (§5.1 p. 4) i działa bez restartu.
- Źródło sygnału reduced transparency i jego relacja do przełącznika przezroczystości — `TBD-G05`. Niezależnie od tej decyzji każdy z sygnałów prowadzi do Opaque Surface.

## 8. Panel sterowania Tuxon — koncepcja grupowania ustawień

Status: **KONCEPCJA** (nie zatwierdzony projekt kontrolek ani implementacja).

Ustawienia wpływające na User Preferences są koncepcyjnie grupowane w:

**Appearance → Visual Effects**

Rozważane ustawienia:

- globalny przełącznik efektów wizualnych;
- przezroczystość;
- blur;
- animacje interfejsu;
- cienie i głębia.

Animacje oraz cienie i głębia wykraczają poza Color System; wymieniono je wyłącznie jako część tej samej grupy ustawień. Ten dokument nie definiuje kontrolek, wartości domyślnych, układu panelu ani sposobu zapisu tych ustawień.

## 9. Kwestie otwarte

Status: **TBD — wymaga decyzji Project Ownera.** Nie wprowadzono żadnych wartości zastępczych.

| ID | Kwestia | Rozstrzygnięte | Potrzebna decyzja |
|---|---|---|---|
| `TBD-G01` | Kolor Opaque Surface | D-17: Opaque Surface jest obowiązkowy; Tinted Surface jest dopuszczalnym wariantem opcjonalnym | kolor Opaque Surface dla Light i Dark (jeden dla wszystkich powierzchni czy per rodzaj powierzchni) |
| `TBD-G02` | `glass.highlight` | — | czy token jest potrzebny; jeśli tak — wartości |
| `TBD-G03` | `glass.scrim` | — | czy token jest potrzebny (i relacja do `surface.backdrop`, `TBD-C04`); jeśli tak — wartości. Od 1.4 przyciemnienie pod modalnym dialogiem i popupem to `surface.scrim` (D-27, zamyka `TBD-C04`); nie jest materiałem glass i nie zależy od trybu Opaque |
| `TBD-G04` | Poziomy intensywności | — | czy wprowadzić poziomy subtle / standard / prominent; jeśli tak — wartości alfa oraz przypisanie poziomów do rodzajów powierzchni (G-1). Obecnie istnieje jedna wartość `glass.surface` na motyw |
| `TBD-G05` | Reduced transparency | D-16, D-18: sygnał dostarcza TDE lub adapter; skutek — Opaque Surface | konkretny sygnał, relacja do przełącznika przezroczystości, forma kontraktu, umiejscowienie resolvera |
| `TBD-G06` | Blur | D-16, D-18: dostępność blur jest System Capability; brak zależności od Wayfire IPC | promień/siła rozmycia oraz wykonawca (kompozytor czy scena Qt Quick); wpływ na wydajność i poziomy jakości efektów |

Na glass powierzchnie i liczbę dopuszczalnych tokenów tekstu wpływają też rekomendacje dostępności `R-06` i `R-07` w [COLOR-ACCESSIBILITY.md](COLOR-ACCESSIBILITY.md#5-rekomendacje-dla-project-ownera).
