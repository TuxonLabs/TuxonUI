# Raport — aktualizacja Tuxon Color System 1.3

**Data:** 2027-01-01
**Podstawa:** decyzja Michała Mazura (Project Owner) z 2027-01-01, podjęta po ocenie porównania wizualnego rzeczywistych kontrolek, zapisana jako `D-26`
**Charakter:** kontrolowana aktualizacja dostępności kontrolek: jedna wartość akcentu w Dark, jeden nowy token obramowania i reguła semantyczna tekstu na powierzchniach stanów. Pozostałe wartości, typografia i geometria bez zmian.

## 1. Zakres zmian

| Token | Modern Light | Dark Elegant | Wcześniej (1.2) |
|---|---|---|---|
| `accent.pressed` | `#185FA8` (bez zmian) | `#2984EA` | Dark `#2676D2` |
| `border.control` (nowy) | `#6685A5` | `#748BA2` | — |

- **R-03 — Dark `accent.pressed`:** etykieta przycisku akcentowego w stanie pressed (`accent.foreground` `#0F1B2C`) osiąga 4.60:1 zamiast 3.79:1. `accent.foreground`, pozostałe tokeny akcentu i cała paleta Light bez zmian. Przy ciemnej etykiecie kontrast rośnie z jasnością tła, więc pressed jest jaśniejszy niż w 1.2; pozostaje ciemniejszy od `accent.primary` o 1.22:1 — tyle, ile `accent.hover` jest jaśniejszy. Kolejność hover → normal → pressed i odcień Tuxon Blue są zachowane.
- **R-04 — `border.control`:** funkcjonalna granica kontrolki interaktywnej, którą rozpoznaje się wyłącznie po obramowaniu (WCAG 2.2, 1.4.11). Co najmniej 3:1 wobec każdej z sześciu powierzchni tła. `border.subtle`, `border.default` i `border.strong` zachowują wartości i funkcje; karty, okna, panele, separatory, Popup i ToolTip nie używają `border.control`.
- **R-10 — reguła semantyczna:** zwykły tekst na `state.hover` i `state.pressed` ma kolor `text.primary`; `text.secondary` i słabsze role tekstu są dozwolone na tych powierzchniach tylko po potwierdzeniu ≥ 4.5:1 w teście komponentu. Wartości `text.secondary` bez zmian. Reguła obowiązuje istniejące i przyszłe komponenty ([COLOR-SYSTEM.md §4](../design-language/color/COLOR-SYSTEM.md#4-zasady-stosowania), zasady 8 i 9).

Bez zmian: wszystkie pozostałe wartości 1.2 (sprawdza walidator i suma kontrolna palety), struktura semantyczna i format JSON (D-14, D-15), manifest TBD (14 pozycji otwartych, 3 zamknięte).

## 2. Wersjonowanie

| Artefakt | Wersja | Stan |
|---|---|---|
| `tokens/tuxon-color-tokens-1.3.json` | `1.3.0` | **nowe źródło prawdy** (D-15); 43 tokeny w każdym motywie (41 nieprzezroczystych + 2 glass); SHA-256 `ff10e230b477ad156d7e408389e64aaa209ee4253d68dbddfd50abfc8e777a3b` |
| `tokens/tuxon-color-tokens-1.2.json` | `1.2.0` | **zachowany bajtowo bez zmian**; SHA-256 `3f133f8b549a50686101a1c90a81838c9c74955c392ed294bf093ec599ff192a` |
| `tokens/tuxon-color-tokens-1.1.json` | `1.1.0` | **zachowany bajtowo bez zmian**; SHA-256 `490eba80e659c7b29d829d803bab694374d227bd064c49ee9c27f3333e609d47` |
| `tokens/tuxon-color-tokens-1.0.json` | `1.0.0` | **zachowany bajtowo bez zmian**; SHA-256 `c0f17aba7da71406cddfce383a0fb8fc8bace82491ad4e0907149c532011c152` |

Wersja MINOR: nowy token i jedna zmieniona wartość z uzasadnieniem dostępności. Walidator sprawdza łańcuch 1.0 → 1.1 → 1.2 → 1.3: w każdym kroku dozwolone są wyłącznie zmiany zatwierdzone decyzją danej wersji (1.2: `D-25`, 1.3: `D-26`, stara i nowa wartość), a każda inna zmiana istniejącej wartości jest błędem. Biblioteka TuxonUI używa 1.3. Konsumenci przypięci do 1.2, 1.1 lub 1.0 nie muszą niczego zmieniać.

## 3. Zmienione pliki

- Tokeny i specyfikacja: `tokens/tuxon-color-tokens-1.3.json` (nowy), `COLOR-SYSTEM.md` (D-26, zasady 8–9, grupa `border`), `COLOR-TOKENS.md` (tabele, liczności, uwagi 1.3), `COLOR-ACCESSIBILITY.md` (macierz przeliczona: 182 wiersze, nowa kategoria L; R-03, R-04 i R-10 rozstrzygnięte), `ADAPTIVE-GLASS.md` (nagłówek).
- Walidator i testy: `tools/validate_color_tokens.py` (łańcuch wersji, kategoria L), `tools/test_validate_color_tokens.py` (68 testów; strażnik palety 1.3; test zgodności wartości D-26 z decyzją; zachowanie pliku 1.2).
- Biblioteka: `CMakeLists.txt` (źródło 1.3), testy tokenów i generatora (43 tokeny, `1.3.0`).
- Styl: `src/style/ButtonColors.qml` (przycisk standardowy i destrukcyjny: `border.control` w stanach aktywnych), `src/style/TextField.qml` (granica `border.control`; hover: ta sama granica o grubości `focus.width`, bo granica funkcjonalna nie może się rozjaśniać).
- Kontrakty: `docs/design-language/components/CONTROLS-P0.md` (§2: granica funkcjonalna i tekst na powierzchniach stanów; tabele Button i TextField; `M55.3-Q-02`, `Q-03`, `Q-06` zamknięte), `docs/library/STYLE.md`.
- Testy stylu: `tests/style/tst_style.qml` (nowe `test_12_controlBoundary` i `test_13_textOnStateSurfaces`; usunięty wyjątek R-03), `tests/style/tst_hover.qml` (hover pola tekstowego), `tests/style/tst_state_matrix.qml` (zrzut bez czekania na klatkę, §5), `tests/CMakeLists.txt` (limit macierzy 120 s).
- Gallery: opisy grupy obramowań i pola tekstowego.
- Odwołania do bieżącej wersji: `README.md`, `docs/README.md`, dokumenty architektury, fundamentów, typografii i API.

## 4. Kontrast

| Para | Light | Dark |
|---|---|---|
| `accent.foreground` na `accent.pressed` | 6.48:1 (bez zmian) | **4.60:1** (było 3.79:1) |
| `border.control` na `background.primary` / `background.secondary` | 3.60 / 3.44:1 | 4.91 / 4.44:1 |
| `border.control` na `surface.base` / `surface.overlay` | 3.84 / 3.84:1 | 4.13 / 3.80:1 |
| `border.control` na `surface.raised` / `surface.inset` | 3.37 / **3.26:1** | **3.31** / 4.71:1 |
| dla porównania `border.default` (1.2, bez zmian) | 1.16–1.37:1 | 1.41–2.09:1 |

Pary obliczone z tokenów; te same wartości zmierzono na wyrenderowanych kontrolkach (§5). Obliczony kontrast nie zastępuje walidacji w docelowym środowisku (V-10).

## 5. Testy

| Kontrola | Wynik |
|---|---|
| walidator Color System | PASS=13, WARNING=0, FAIL=0 |
| testy walidatora | 68/68 OK |
| pełny CTest (24 testy) | 24/24 PASS |
| `tst_style`: granice funkcjonalne — przycisk standardowy i destrukcyjny, pole tekstowe; stany aktywne; sześć powierzchni; Light i Dark | 120/120 PASS, minimum 3.26:1 (Light, `surface.inset`) |
| `tst_style`: tekst na `state.hover` / `state.pressed` (Button, przycisk płaski, ToolButton, ItemDelegate; rola `text.primary`) | 16/16 PASS, minimum 5.58:1 |
| `tst_style`: etykieta przycisku akcentowego pressed, Dark | 4.60:1 PASS (wcześniej oczekiwany błąd R-03) |
| trwałość hover `tst_style_hover` | PASS |
| macierz stanów `tst_style_states` | 20/20 przypadków PASS w 0.13 s |
| kontrola instalacji i niezależnej aplikacji | PASS (§5.1) |
| `reuse lint` | zgodne, 149/149 |
| `git diff --check` | czysto |

**Macierz stanów — przyczyna długiego czasu wykonania.** Przed zrzutem stanu test czekał na nową klatkę (`waitForRendering`). W stanach, które poprawnie niczego nie zmieniają (kontrolka nieaktywna pod kursorem), klatka nie powstaje, więc każde wywołanie czekało pełny domyślny limit 5 s; pojedynczy przypadek `test_disabled` trwał około 55 s, a cały test około 5 minut. `grabImage()` renderuje okno synchronicznie, więc test przetwarza teraz tylko oczekujące zdarzenia. Asercje i przypadki bez zmian. Limit czasu testu zmniejszono z 900 s do 120 s.

**Sprostowanie.** Raport 1.2 podawał wynik macierzy jako „22/22”. Liczba 22 to suma QtTest łącznie z funkcjami `initTestCase` i `cleanupTestCase`; przypadków testowych jest **20** (12 macierzy stanów, 2 pierścieni fokusu, 4 zaznaczenia, 2 stanów nieaktywnych).

### 5.1 Instalacja

Kontrola instalacji do prywatnego prefiksu: biblioteka, moduł QML i styl; niezależna aplikacja (`find_package`) importuje `Tuxon.UI`, odczytuje tokeny `1.3.0`, tworzy kontrolki P0 i potwierdza fallback Basic; Gallery budowana wobec prefiksu zapisuje strony w Light i Dark.

## 6. Ograniczenia i kwestie otwarte

- Rozróżnienie pressed / normal przycisku akcentowego w Dark jest mniejsze niż w 1.2 (1.22:1 zamiast 1.47:1; pressed / hover 1.49:1 zamiast 1.80:1). To koszt osiągnięcia 4.5:1 przy zachowanym `accent.foreground`; stan sygnalizuje także natychmiastowość zmiany.
- Strona wewnętrzna granicy przycisku w stanie hover / pressed (wobec własnego wypełnienia) nie osiąga 3:1; granicą kontrolki z otoczeniem pozostaje strona zewnętrzna, a stan sygnalizuje wypełnienie.
- Pozostają otwarte: R-01, R-02, R-06, R-07, R-08 (zasady stosowania), brak tokenów cieni (`VB-TBD-05`), krycie `surface.backdrop` (`TBD-C04`), powierzchnia odwrócona (`TBD-C05`), opóźnienie ToolTip.
- Walidacja w docelowym środowisku graficznym i z czytnikiem ekranu (V-10) nie jest częścią tej aktualizacji.

## 7. Zgodność wizualna (D-VC-01)

Zmiany ocenione na porównaniu rzeczywistych kontrolek (normal, hover, pressed; `surface.base` i `background.secondary`; Light i Dark) przed wprowadzeniem wartości oraz na stronach Gallery po wdrożeniu. Charakter wizualny biblioteki zachowany: paleta akcentu Light bez zmian, Tuxon Blue w Dark, zmiana ogranicza się do etykiety przycisku akcentowego pressed w Dark i granic kontrolek rozpoznawanych po obramowaniu. Odstępstw od standardów TDL i TuxonUI nie wprowadzono.
