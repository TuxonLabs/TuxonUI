# Raport — aktualizacja Tuxon Color System 1.1

**Data:** 2026-12-31
**Podstawa:** decyzja Michała Mazura (Project Owner) z 2026-12-31 zatwierdzająca trzy mapowania tokenów akcentu, zapisana jako `D-24`
**Charakter:** kontrolowana aktualizacja dokumentacji i tokenów. Paleta, akcent i pozostałe kolory TDL bez zmian.

## 1. Zakres zmian

Uzupełniono wyłącznie trzy wartości brakujące w wersji 1.0. Każda z nich jest wartością już zatwierdzoną w rampie akcentu.

| Token | Motyw | Wartość 1.1 | Wcześniej | Pochodzenie wartości |
|---|---|---|---|---|
| `accent.strong` | Dark Elegant | `#65B4F5` | brak (`TBD-C01`) | Dark `accent.text` |
| `accent.bright` | Dark Elegant | `#55A9EF` | brak (`TBD-C02`) | Dark `accent.hover` |
| `accent.pressed` | Modern Light | `#185FA8` | brak (`TBD-C03`) | Light `accent.strong` i `accent.text` |

Bez zmian:
- wszystkie pozostałe wartości (79 wpisów wersji 1.0, sprawdzone sumą kontrolną palety);
- struktura semantyczna i format JSON (D-14, D-15);
- pozostałe pozycje TBD.

## 2. Wersjonowanie

| Artefakt | Wersja | Stan |
|---|---|---|
| `tokens/tuxon-color-tokens-1.1.json` | `1.1.0` | **nowe źródło prawdy** (D-15); 41 tokenów w każdym motywie; manifest `pending`: 14 pozycji |
| `tokens/tuxon-color-tokens-1.0.json` | `1.0.0` | **zachowany bajtowo bez zmian** dla dotychczasowych konsumentów; SHA-256 `c0f17aba7da71406cddfce383a0fb8fc8bace82491ad4e0907149c532011c152` przed i po zmianie |

Wersja 1.1 jest nadzbiorem 1.0. Każdy token z 1.0 ma w 1.1 identyczną wartość, co sprawdza walidator (kontrola `legacy`).

**Dotychczasowi konsumenci** (aplikacje, które kopiują lub przypinają plik 1.0) nie zostali przeniesieni na 1.1 i nie muszą zmieniać niczego. Przejście na 1.1 wymaga osobnych zadań w tych projektach.

## 3. Zmienione pliki

| Plik | Zmiana |
|---|---|
| `docs/design-language/color/tokens/tuxon-color-tokens-1.1.json` | nowy: kopia 1.0 i trzy wartości; `version`, `description`, `pendingNote` (14 pozycji); bez `TBD-C01`…`C03` w `pending` |
| `docs/design-language/color/COLOR-SYSTEM.md` | wersja 1.1; tabela dokumentów (oba pliki JSON); decyzja `D-24`; §3.3; §6 bez `TBD-C01`…`C03`; nowa §6.1 „Pozycje zamknięte” |
| `docs/design-language/color/COLOR-TOKENS.md` | wersja 1.1; trzy wartości w tabeli §4; opis rozstrzygnięcia asymetrii; liczności §9 (41/41); tabela TBD bez C01–C03; zalecenie stosowania |
| `docs/design-language/color/COLOR-ACCESSIBILITY.md` | wersja 1.1; trzy nowe wiersze macierzy (kat. C); usunięty wiersz „brak wartości” z §4.4 |
| `docs/design-language/color/ADAPTIVE-GLASS.md` | nagłówek: Color System 1.1 i źródło 1.1 (wartości glass bez zmian) |
| `docs/design-language/color/tools/validate_color_tokens.py` | domyślnie 1.1; pozycje zamknięte §6.1; nowa kontrola `legacy` |
| `docs/design-language/color/tools/test_validate_color_tokens.py` | fixture z oboma plikami; zabezpieczenie palety 1.0 bez zmian; zabezpieczenie palety 1.1; dostosowane i nowe testy |
| `README.md`, `docs/README.md` | indeks: Color System 1.1, oba pliki JSON, ten raport |

Inne dokumenty TDL, które odwołują się do „Color System 1.0” (Visual Baseline, Visual Surfaces, Launcher A, zasada spójności wizualnej), pozostały bez zmian. Wersja 1.1 jest zgodna wstecz, więc ich odwołania nadal są poprawne. Historyczne raporty w `docs/audits/` również bez zmian.

## 4. Walidator i testy

| Zmiana w walidatorze | Opis |
|---|---|
| plik źródłowy | `tokens/tuxon-color-tokens-1.1.json`; wersja oczekiwana `1.1.0` |
| §6.1 pozycje zamknięte | identyfikatory unikalne; nieobecne w §6 ani w JSON `pending`; decyzja zamykająca zdefiniowana w §2; odwołania do zamkniętych identyfikatorów w dokumentach są dozwolone |
| `legacy` (nowa) | plik 1.0 istnieje, przechodzi kontrolę schematu i ma wersję `1.0.0`; każda wartość 1.0 jest identyczna w 1.1; pozycja usunięta z `pending` musi być zamknięta w §6.1; nowa pozycja `pending` w 1.1 jest błędem |
| obecność tokenów w obu motywach | istniejąca kontrola `tokens`: 39 tokenów nieprzezroczystych, komplet w obu motywach, brak tokenów jednego motywu |

| Test | Zmiana |
|---|---|
| zabezpieczenie palety 1.0 (79 wpisów, SHA-256 `3cbdb655…3740793`) | **bez zmian**, sprawdzane na pliku 1.0 |
| zabezpieczenie palety 1.1 (82 wpisy, SHA-256 `c6f15874…e8e2ebb1`) | nowe; sprawdza też, że dodano dokładnie trzy wartości D-24 |
| test 01, 03b, 03c, 08, 09d, 13b, 14 | dostosowane do 1.1 (14 pozycji, 41/41, pozycje zamknięte) |
| 03b2, 15–15f | nowe: token spoza dokumentacji; brak pliku 1.0; zmiana istniejącej wartości; zamknięta pozycja nadal w `pending`; pozycja usunięta bez zamknięcia; brak decyzji zamykającej; etykieta wersji |

## 5. Wyniki kontroli

| Kontrola | Wynik |
|---|---|
| `python3 tools/validate_color_tokens.py` | **PASS=13 WARNING=0 FAIL=0**; `legacy` PASS z listą trzech dodanych wartości |
| `python3 -B -m unittest test_validate_color_tokens` (z katalogu `tools/`) | **60 testów, OK** (wcześniej 52) |
| SHA-256 pliku 1.0 przed i po | identyczny |
| `reuse lint` | zgodny z REUSE 3.3 (nowy plik JSON objęty istniejącą regułą `tokens/*.json`, MIT) |
| `git diff --check` | czysty |

## 6. Kontrast

Obliczone z JSON, WCAG 2.x; macierz w `COLOR-ACCESSIBILITY.md` §4.

| Para | Kontrast | Próg | Wynik |
|---|---|---|---|
| Dark `accent.foreground` `#0F1B2C` na `accent.strong` `#65B4F5` | 7.75:1 | 4.5:1 | PASS |
| Dark `accent.foreground` `#0F1B2C` na `accent.bright` `#55A9EF` | 6.85:1 | 4.5:1 | PASS |
| Light `accent.foreground` `#FFFFFF` na `accent.pressed` `#185FA8` | 6.48:1 | 4.5:1 | PASS |

Wobec powierzchni motywu (`surface.base`, `raised`, `overlay`, `inset`), kryterium 3:1 dla elementów interfejsu:

| Token | Zakres kontrastu | Najsłabsza powierzchnia |
|---|---|---|
| Dark `accent.strong` | 5.22–7.44 | `surface.raised` |
| Dark `accent.bright` | 4.61–6.57 | `surface.raised` |
| Light `accent.pressed` | 5.49–6.48 | `surface.inset` |

Wszystkie PASS. Wyniki potwierdziła niezależna weryfikacja.

**Ograniczenie.** Kontrast pary tokenów nie jest dowodem zgodności renderowanej kontrolki z WCAG. Weryfikacja kontrastu rzeczywistych komponentów należy do implementacji kontrolek. Rekomendacje R-02 (Light `accent.bright`) i R-03 (Dark `accent.pressed`) pozostają otwarte.

## 7. Otwarte i poza zakresem

- `TBD-A01` pozostaje otwarte. Jego treść w §6 jest kopiowana dosłownie do JSON i nie została zmieniona. Wzmianka o `TBD-C01`…`C03` w zakresie otwartym dotyczy już tylko przyszłych tokenów jednego motywu.
- Migracja konsumentów na 1.1: poza zakresem.
- Publikacja: zmiany są w lokalnej gałęzi `docs/color-system-1.1`, niescommitowane. Commit i publikacja wymagają osobnej zgody.
