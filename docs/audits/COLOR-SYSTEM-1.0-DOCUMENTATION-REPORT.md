# Raport — dokumentacja Tuxon Color System 1.0

**Zadanie:** TuxonUI — Documentation of Color System 1.0
**Data:** 2026-12-18
**Charakter:** zadanie dokumentacyjne — formalizacja decyzji zatwierdzonych przez Project Ownera. Bez implementacji, bez zmian palety, bez nowych kolorów.

## 1. Utworzone i zmodyfikowane pliki

### Utworzone

| Plik | Zawartość |
|---|---|
| `docs/design-language/color/COLOR-SYSTEM.md` | Color System 1.0 — architektura 4 warstw, decyzje D-1…D-13, kontrakt API (propozycja), tryby motywu, zbiorcza lista `TBD` |
| `docs/design-language/color/COLOR-TOKENS.md` | Color Tokens 1.0 — kompletne tabele Modern Light i Dark Elegant |
| `docs/design-language/color/ADAPTIVE-GLASS.md` | Adaptive Glass Specification — zasady G-1…G-6, notacja `#AARRGGBB`, kompozycja alfa, trzy stany powierzchni, reduced transparency |
| `docs/design-language/color/COLOR-ACCESSIBILITY.md` | Color Accessibility & Validation — kryteria WCAG 2.2 AA, zakres V-1…V-10, macierz walidacji, rekomendacje R-01…R-09 |
| `docs/design-language/color/tokens/tuxon-color-tokens-1.0.json` | maszynowo czytelne źródło tokenów |
| `docs/design-language/color/tools/validate_color_tokens.py` | skrypt (tylko biblioteka standardowa, tylko odczyt): kontrola zgodności dokumentacji z JSON + obliczenia kontrastu |
| `docs/audits/COLOR-SYSTEM-1.0-DOCUMENTATION-REPORT.md` | ten raport |

### Zmodyfikowane

| Plik | Zmiana |
|---|---|
| `docs/README.md` | `design-language/` oznaczony jako aktywny; dodany obszar `audits/`; odnośniki do Color System 1.0 i raportu |
| `README.md` | odnośnik do Color System 1.0 w sekcji „Documentation” |

Lokalizacja: obszar `docs/design-language/` był zaplanowany w `docs/README.md` na TDL; Color System jest jego pierwszym dokumentem, umieszczonym w podkatalogu `color/`. Język dokumentów (polski) — zgodnie z istniejącym dokumentem M54.

## 2. Maszynowo czytelne źródło tokenów

**`docs/design-language/color/tokens/tuxon-color-tokens-1.0.json`**

- Format JSON (bez zależności zewnętrznych).
- Struktura: `themes.light` / `themes.dark` → `colors.<grupa>.<klucz>`; pełna nazwa tokenu = `<grupa>.<klucz>` (np. `status` + `success.surface`). Taki układ jest konieczny, bo część tokenów ma jednocześnie wartość i warianty (`status.success` / `status.success.surface`).
- Notacja: `#RRGGBB` dla kolorów nieprzezroczystych, `#AARRGGBB` (Qt) wyłącznie w grupie `glass`.
- Sekcja `pending` wymienia tokenowe `TBD` (C01–C05, G01–G04). Palety nie zawierają wartości `null` ani zastępczych.
- Plik jest odwzorowaniem `COLOR-TOKENS.md` i `ADAPTIVE-GLASS.md`, nie niezależnym źródłem decyzji.

## 3. Zgodność wartości z zatwierdzoną paletą

| Kontrola | Wynik |
|---|---|
| JSON vs wartości z zadania — Modern Light | **IDENTYCZNE** — 40 tokenów (38 nieprzezroczystych + 2 glass) |
| JSON vs wartości z zadania — Dark Elegant | **IDENTYCZNE** — 39 tokenów (37 nieprzezroczystych + 2 glass) |
| `COLOR-TOKENS.md` + `ADAPTIVE-GLASS.md` vs JSON (oba kierunki) | **PASS** (`validate_color_tokens.py`, exit 0) |
| Wszystkie HEX w dokumentach `color/*.md` | wyłącznie wartości zatwierdzone **oraz** jawnie opisane wartości obliczone (kolory wynikowe kompozycji glass, podłoża graniczne `#000000`/`#FFFFFF`, przykład błędnego odczytu CSS `#D1FFFF`). Żadna z wartości obliczonych nie jest tokenem. |
| Dark `accent.foreground` = `#0F1B2C` | zachowane, opisane jako decyzja D-13 |
| Nowe kolory / zmienione wartości | **brak** |

Porównanie z zadaniem wykonano skryptem jednorazowym w katalogu roboczym (poza repozytorium) na podstawie tabel z treści zadania.

## 4. Kwestie oznaczone `TBD`

| ID | Kwestia |
|---|---|
| `TBD-A01` | ostateczna postać kontraktu API `TuxonTheme.colors.*` (w tym konwencja dla tokenów z wariantami potomnymi) |
| `TBD-A02` | osobna, nazwana warstwa prymitywów palety (rampy) czy prymitywami pozostają HEX tokenów |
| `TBD-C01` | `accent.strong` — brak w Dark Elegant |
| `TBD-C02` | `accent.bright` — brak w Dark Elegant |
| `TBD-C03` | `accent.pressed` — brak w Modern Light |
| `TBD-C04` | `surface.backdrop` — krycie i zakres użycia |
| `TBD-C05` | brak tokenu powierzchni sparowanej z `text.inverse` |
| `TBD-G01` | nieprzezroczysty fallback glass; dopuszczalność stanu „tint bez blur” |
| `TBD-G02` | `glass.highlight` |
| `TBD-G03` | `glass.scrim` |
| `TBD-G04` | poziomy intensywności glass (subtle/standard/prominent) i przypisanie do rodzajów powierzchni |
| `TBD-G05` | źródło sygnału reduced transparency i mechanizm przełączenia |
| `TBD-G06` | parametry i wykonawca blur (Wayfire czy scena Qt Quick) |
| `TBD-M01` | źródło preferencji systemowej (tryb System) |
| `TBD-M02` | zachowanie przy braku sygnału systemowego |
| `TBD-M03` | mechanizm zapisu preferencji użytkownika |
| `TBD-V01` | metoda walidacji w renderowanym UI |

Kontrola: każdy identyfikator `TBD` użyty w dokumentach i JSON jest zdefiniowany w `COLOR-SYSTEM.md §6` (17/17).

## 5. Wyniki wykonanych testów

| Test | Wynik |
|---|---|
| Składnia JSON (`python3 -m json.tool`) | **PASS** |
| Zgodność dokumentacja ↔ JSON (`validate_color_tokens.py`) | **PASS** |
| Zgodność JSON ↔ wartości z zadania | **PASS** (identyczne) |
| Brak niezatwierdzonych HEX w dokumentacji | **PASS** |
| Spójność identyfikatorów `TBD` i `R-xx` | **PASS** |
| Obliczenia kontrastu WCAG 2.x | wykonane — szczegóły w `COLOR-ACCESSIBILITY.md §4` |
| Walidacja w renderowanym UI | **NOT VALIDATED** (brak implementacji — poza zakresem) |
| Zachowanie przy wyłączonym blur / reduced transparency | **NOT VALIDATED** (brak wartości fallbacku, `TBD-G01`/`TBD-G05`) |

Podsumowanie obliczeń kontrastu (bez zmian palety):

- **PASS:** cały tekst `text.primary` i `text.secondary` na tłach, powierzchniach, stanach i `accent.subtle` w obu motywach; wszystkie pary statusów (kolor na powierzchni statusu, tekst na powierzchni statusu, kolor statusu na `surface.base`/`background.primary`); `accent.text` na powierzchniach; `accent.foreground` na `accent.primary` i `accent.hover` w obu motywach oraz na `accent.strong` (Light); wskaźnik fokusu na tłach (≥ 3:1); Dark `text.tertiary` wszędzie.
- **FAIL (wobec progu dla danej kategorii):** Light `text.tertiary` poza białymi powierzchniami (3.85–4.26:1); Light `accent.foreground` na `accent.bright` (3.09:1); Dark `accent.foreground` na `accent.pressed` (3.79:1); obramowania wobec 3:1 (Light — wszystkie, Dark — poza `border.strong` na `background.primary`/`surface.base`); tła stanów wobec `surface.base` (1.14–1.62:1); glass — granice najgorszego przypadku dla `text.secondary` (Light) i `text.tertiary` (oba motywy).
- Wyniki FAIL **nie oznaczają automatycznie naruszenia WCAG** — zależą od roli elementu (np. obramowanie dekoracyjne, tekst duży, stan hover). Opisano je jako rekomendacje R-01…R-08.

Odtworzenie: `python3 docs/design-language/color/tools/validate_color_tokens.py --matrix`

## 6. Kwestie wymagające decyzji Project Ownera

1. Wszystkie pozycje `TBD` z §4.
2. Rekomendacje dostępności (propozycje, nie zmiany):

| ID | Skrót |
|---|---|
| R-01 | Light `text.tertiary` — zakres użycia lub korekta wartości |
| R-02 | Light `accent.bright` — nie jako tło dla zwykłego tekstu `accent.foreground` |
| R-03 | Dark `accent.pressed` + `accent.foreground` = 3.79:1 — korekta, osobny foreground lub świadoma akceptacja |
| R-04 | który token obramowania wyznacza granice kontrolek interaktywnych (1.4.11) |
| R-05 | Light: pierścień fokusu ma kolor `accent.primary` — wymagany odstęp przy elementach akcentowych |
| R-06 | glass Light — tylko `text.primary` ma gwarantowany kontrast niezależnie od podłoża |
| R-07 | glass Dark — `text.tertiary` bez gwarancji AA |
| R-08 | stan selected wymaga wskaźnika poza samym tłem |
| R-09 | `text.disabled` — informacyjnie, bez działania |

3. Potwierdzenie interpretacji notacji `#AARRGGBB` dla wartości glass (zapis Qt, alfa jako pierwszy bajt). Interpretację wsparto tym, że RGB `glass.surface` = `surface.base` w obu motywach; zapis CSS `#RRGGBBAA` dawałby inne kolory.

## 7. Potwierdzenie zakresu

- **Nie zmodyfikowano ani nie utworzono implementacji QML**, singletonów ani klas C++ (repozytorium nie zawiera kodu QML/C++).
- **Nie modyfikowano repozytorium TDE** ani komponentów TDE.
- Nie instalowano pakietów; skrypt walidacyjny korzysta wyłącznie z biblioteki standardowej Pythona.
- Nie zmieniono żadnej zatwierdzonej wartości i nie dodano nowych kolorów.
- Nie rozpoczęto implementacji M54 ani kolejnych milestone'ów.
- Zmiany ograniczają się do `docs/` oraz jednej linii odnośnika w `README.md`.
- W drzewie roboczym istniały wcześniej nieśledzone pliki M54 Task 2 (`docs/M54-TASK-2-RESULT.md`, `docs/TUXON-UI-*.md`). Nie są częścią tego zadania i nie zostały zmienione.
