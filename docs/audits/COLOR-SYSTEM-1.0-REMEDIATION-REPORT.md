# Raport naprawczy — Color System 1.0 (F-01 / F-05)

**Zadanie:** TuxonUI — Color System 1.0 Documentation Remediation (F-01 / F-05)
**Podstawa:** [CODEX-COLOR-SYSTEM-1.0-AUDIT.md](CODEX-COLOR-SYSTEM-1.0-AUDIT.md) — każdą usterkę zweryfikowano bezpośrednio w repozytorium
**Data:** 2026-12-18
**Charakter:** naprawa spójności i narzędzi dokumentacyjnych. Paleta, tokeny, wartości glass, rekomendacje R-01…R-09 i wszystkie decyzje Project Ownera — bez zmian.

## 1. F-01 — synchronizacja manifestu TBD

**Weryfikacja:** potwierdzono. `COLOR-SYSTEM.md §6` wymieniał 17 identyfikatorów, JSON `pending` — 9 (C01–C05, G01–G04). Brakowało A01, A02, G05, G06, M01, M02, M03, V01.

**Naprawa** (`tokens/tuxon-color-tokens-1.0.json`):

- `pending` zawiera teraz **wszystkie 17 identyfikatorów**, w kolejności z §6.
- Każda pozycja: `id`, `status: "TBD"`, `decisionOwner: "Project Owner"`, `title` — **dosłowna kopia** kolumny „Kwestia” z §6 (Markdown), `document` — dokument/sekcja z kolumny „Dokument”.
- Pozycje tokenowe mają dodatkowo `relatedTokens` (wyłącznie istniejące tokeny: C01 `accent.strong`, C02 `accent.bright`, C03 `accent.pressed`, C04 `surface.backdrop`, C05 `text.inverse`) oraz — dla asymetrii — `missingIn` (C01/C02: `dark`, C03: `light`), zgodnie z tabelami `COLOR-TOKENS.md`.
- Dodano pole `pendingNote` opisujące, że `pending` jest odwzorowaniem §6.
- Żadna pozycja nie zmieniła statusu; żadna nie jest oznaczona jako rozwiązana; nie dodano decyzji.

Zmiany względem poprzedniej postaci `pending`, wymagające odnotowania:

- Poprzednie opisy (`reason`, po angielsku, sformułowane przy tworzeniu JSON) zastąpiono dosłownymi tytułami z dokumentacji, aby opis był weryfikowalny maszynowo, a nie parafrazą. Szczegóły każdej kwestii pozostają w dokumencie wskazanym w `document`.
- Usunięto pseudo-nazwę `glass.fallback` (pole `token` przy TBD-G01). Nie występuje ona w dokumentacji i mogłaby sugerować nazwę tokenu, której Project Owner nie zatwierdził.
- `themes`, `name`, `version`, `status`, `description`, `notation` — **bez zmian** (porównanie obiektów JSON przed/po: identyczne).

## 2. F-05 — rozszerzenie walidatora

Plik: `docs/design-language/color/tools/validate_color_tokens.py` (wyłącznie biblioteka standardowa; tylko odczyt).

Każdy wynik ma poziom `PASS` / `WARNING` / `FAIL`, obszar (`input`, `schema`, `tokens`, `tbd`, `paths`, `docs`) i wskazuje plik (z numerem linii, gdy dotyczy), motyw, token lub identyfikator TBD. Na końcu — podsumowanie liczności.

| Obszar | Kontrole |
|---|---|
| `input` | brak pliku/katalogu, błąd odczytu, niepoprawny JSON (linia/kolumna), **zduplikowane klucze JSON** (standardowy parser je po cichu nadpisuje) |
| `schema` | wymagane sekcje i ich typy; brak nieoczekiwanych sekcji; motywy `light`/`dark` z `id`, `displayName`, `colors`; 8 wymaganych grup i brak grup nieoczekiwanych; wartość tokenu musi być ciągiem HEX (np. `null`/liczba → FAIL); wielkie litery; długość: `#RRGGBB` dla tokenów nieprzezroczystych, `#AARRGGBB` dla `glass`; schemat pozycji `pending` (pola wymagane/opcjonalne, format id, `status` wyłącznie `TBD`, poprawne nazwy motywów w `missingIn`) |
| `tokens` | manifest tokenów z tabel `COLOR-TOKENS.md` (także wiersze `—`): brakujące tokeny, nieoczekiwane tokeny, duplikaty wierszy, wartość w JSON dla tokenu oznaczonego „brak wartości”, komórka `—` bez identyfikatora TBD; token wspólny (wartość w obu motywach) musi być w obu motywach JSON; token jednomotywowy musi być pokryty pozycją `pending` z `relatedTokens`, zgodnym `missingIn` i id cytowanym w tabeli. **Asymetria jest dozwolona — symetria nie jest wymuszana.** |
| `tbd` | §6 ↔ JSON `pending`: brakujące, dodatkowe, zduplikowane (w każdym źródle osobno); zgodność `title` (dosłownie) i `document`; każdy identyfikator `TBD-xxx` użyty w którymkolwiek z 4 dokumentów musi być zdefiniowany w §6 |
| `paths` | składnia nazw (`grupa.klucz[.wariant]`, małe litery), jednoznaczność w motywie; **potencjalne kolizje** (token będący prefiksem innego, np. `status.success` / `status.success.surface`) i klucze z kropką bez tokenu-rodzica (`state.selection.*`) → **WARNING** z odesłaniem do F-02 / `TBD-A01`, nigdy FAIL |
| `docs` | tabele tokenów `COLOR-TOKENS.md` == JSON; tabela `ADAPTIVE-GLASS.md` == JSON (w obu kierunkach, notacja `#AARRGGBB`); lista grup `COLOR-SYSTEM.md §3.2` == schemat walidatora; przykłady API `§3.1` wskazują tokeny istniejące w obu motywach (tylko istnienie — bez mapowania); tabela liczności `COLOR-TOKENS.md §9` == JSON; macierz kontrastu `COLOR-ACCESSIBILITY.md §4.1–4.2`: HEX przy nazwie tokenu == JSON oraz ratio i werdykt == ponowne obliczenie |

Zachowano dotychczasową funkcjonalność: porównanie tabel tokenów i glass z JSON, obliczenia kontrastu i opcję `--matrix` (wynik macierzy porównany z poprzednią wersją: **identyczny**). Macierz drukowana jest tylko przy braku FAIL.

Nowa opcja `--root DIR` (katalog ze źródłami) służy testom na kopiach. Kody wyjścia: `0` — brak FAIL (ostrzeżenia dozwolone), `1` — co najmniej jeden FAIL, `2` — błąd wejścia (brak pliku/katalogu, niepoprawny JSON, nieznany argument). Typowe błędy wejścia nie kończą się tracebackiem.

**Celowo poza zakresem:** walidator nie interpretuje kolorów w swobodnym tekście (kolory analityczne, przykładowe i wynikowe nie są tokenami — test 09e). Tabele kompozycji glass (`COLOR-ACCESSIBILITY.md §4.3`) nie są automatycznie porównywane — zawierają wartości obliczone, nie tokeny; można je odtworzyć opcją `--matrix`.

## 3. Pliki zmienione i utworzone

| Plik | Zmiana |
|---|---|
| `docs/design-language/color/tokens/tuxon-color-tokens-1.0.json` | zmieniony — sekcja `pending` (17 pozycji) i nowe pole `pendingNote`; palety bez zmian |
| `docs/design-language/color/tools/validate_color_tokens.py` | zmieniony — rozszerzony walidator (§2) |
| `docs/design-language/color/tools/test_validate_color_tokens.py` | **utworzony** — testy walidatora |
| `docs/design-language/color/COLOR-SYSTEM.md` | zmieniony — opis narzędzi w tabeli „Dokumenty Color System 1.0” (1 wiersz zmieniony, 1 dodany); bez zmian treści merytorycznej |
| `docs/README.md` | zmieniony — odnośniki do audytu Codexa i do tego raportu w sekcji „Audits” |
| `docs/audits/COLOR-SYSTEM-1.0-REMEDIATION-REPORT.md` | **utworzony** — ten raport |

Nie zmieniono: `COLOR-TOKENS.md`, `ADAPTIVE-GLASS.md`, `COLOR-ACCESSIBILITY.md`, `COLOR-SYSTEM-1.0-DOCUMENTATION-REPORT.md`, `CODEX-COLOR-SYSTEM-1.0-AUDIT.md`. Nieśledzone pliki M54 Task 2 (`docs/M54-TASK-2-RESULT.md`, `docs/TUXON-UI-*.md`) — nietknięte.

## 4. Wyniki testów

### 4.1 Walidator na rzeczywistych plikach repozytorium

```
JSON tokens: light=40 dark=39
PASS    [input]  tokens/tuxon-color-tokens-1.0.json parsed (no duplicate keys); 4 Markdown sources read
PASS    [schema] structure, types, groups and HEX notation valid
PASS    [tokens] COLOR-TOKENS.md: 39 tokens; JSON complete for both themes
PASS    [tokens] one-theme tokens covered by TBD entries (asymmetry allowed): accent.strong (missing in dark); accent.pressed (missing in light); accent.bright (missing in dark)
PASS    [tbd]    17 TBD ids — COLOR-SYSTEM.md §6 == JSON pending (complete, unique, titles verbatim, all references defined)
WARNING [paths]  ×5 (§6 niżej)
PASS    [paths]  41 token names: syntax valid, unique per theme
PASS    [docs]   COLOR-TOKENS.md: all token table values == JSON
PASS    [docs]   ADAPTIVE-GLASS.md: glass table == JSON (2 tokens)
PASS    [docs]   COLOR-SYSTEM.md §3.2: 8 groups == validator schema
PASS    [docs]   COLOR-SYSTEM.md §3.1: 12 API examples refer to tokens defined in both themes
PASS    [docs]   COLOR-TOKENS.md §9: token counts == JSON
PASS    [docs]   COLOR-ACCESSIBILITY.md §4.1–4.2: 157 matrix rows — token HEX, ratio and verdict == recalculation
SUMMARY: PASS=12 WARNING=5 FAIL=0          exit 0
```

(Wiersze skrócono w tym raporcie; pełny wynik — uruchomienie polecenia.)

### 4.2 Testy walidatora

`python3 docs/design-language/color/tools/test_validate_color_tokens.py -v` → **Ran 38 tests — OK.**

Każdy test działa na tymczasowej kopii dokumentacji. Suita haszuje (SHA-256) produkcyjne źródła przed i po uruchomieniu i kończy się błędem, gdyby którekolwiek się zmieniło.

| # (zadanie) | Przypadek | Testy | Oczekiwany wynik | Wynik |
|---|---|---|---|---|
| 1 | poprawny zestaw danych | 01, 01b (pliki rzeczywiste), 01c (`--matrix`) | exit 0, FAIL=0, 5 WARNING | OK |
| 2 | niepoprawny JSON | 02 (obcięty), 02b (duplikat klucza), 02c (zły typ sekcji), 02d (brak sekcji) | exit 2 / exit 1, komunikat, brak tracebacku | OK |
| 3 | brak wymaganego tokenu | 03; też 03b (token nieoczekiwany), 03c (asymetria bez TBD), 03d (duplikat wiersza w dokumentacji) | exit 1, FAIL wskazujący token | OK |
| 4 | nieprawidłowy HEX | 04 (długość), 04b (znaki), 04c (małe litery), 04d (glass bez alfy), 04e (alfa w tokenie nieprzezroczystym), 04f (`null`) | exit 1, FAIL | OK |
| 5 | brak wymaganej grupy | 05; też 05b (grupa nieoczekiwana) | exit 1, FAIL wskazujący grupę | OK |
| 6 | brak identyfikatora TBD | 06 (brak w JSON), 06b (brak w §6) | exit 1, FAIL z id | OK |
| 7 | dodatkowy identyfikator TBD | 07; też 07b (niezdefiniowane id użyte w dokumencie) | exit 1, FAIL z id | OK |
| 8 | powtórzony identyfikator TBD | 08 (JSON), 08b (§6); też 08c (zmieniony tytuł, status `resolved`) | exit 1, FAIL z id | OK |
| 9 | rozbieżność JSON ↔ dokumentacja | 09 (tabela tokenów), 09b (glass), 09c (macierz kontrastu), 09d (tabela liczności); 09e — kolor w prozie **nie** jest tokenem | exit 1 / exit 0 dla 09e | OK |
| 10 | potencjalna kolizja nazw | 10 (istniejące kolizje = WARNING, exit 0), 10b (nowa kolizja wykryta), 10c (zła składnia klucza) | WARNING / FAIL | OK |
| 11 | brak pliku wejściowego | 11 (JSON), 11b (Markdown), 11c (katalog) | exit 2, komunikat, brak tracebacku | OK |
| 12 | kod wyjścia przy błędzie | 12 | 0 / 1 / 2 zgodnie z rodzajem wyniku | OK |

### 4.3 Pozostałe kontrole jakości

| Kontrola | Wynik |
|---|---|
| Składnia JSON (`python3 -m json.tool`) | PASS |
| Palety JSON vs zatwierdzone tabele z zadania Color System 1.0 | identyczne — Light 40, Dark 39 tokenów |
| `themes` przed vs po naprawie | identyczne |
| Wynik `--matrix` przed vs po | identyczny |
| 17 identyfikatorów TBD w §6 i w JSON | PASS (walidator + test 01) |

## 5. Zgodność palety

Nie zmieniono żadnej wartości HEX, tokenu, wartości Adaptive Glass ani rekomendacji R-01…R-09. Nie dodano i nie usunięto tokenów.

**Uwaga do audytu Codexa (bez zmian w jego pliku):** sekcja C audytu podaje jako „potwierdzone” wartości, których nie ma w repozytorium ani w zatwierdzonej palecie: Light `accent.hover = #2F86D8`, Light `accent.pressed = #1F68BD`, Dark `accent.hover = #49A8F0`. Zatwierdzone i zapisane w repozytorium są: Light `accent.hover = #1F6FC1`, Dark `accent.hover = #55A9EF`; Light `accent.pressed` nie ma wartości (`TBD-C03`). Wniosek audytu („PASS — brak rozbieżności”) jest prawidłowy dla repozytorium, ale te trzy wartości w tekście audytu są błędne i nie powinny być nigdzie przenoszone. Pozostawiono to do oceny Project Ownera.

## 6. Ostrzeżenia walidatora (WARNING)

Wszystkie dotyczą F-02 (otwarta decyzja architektoniczna, `TBD-A01`), nie są błędami danych:

1. `status.error` jest tokenem i prefiksem `status.error.surface`.
2. `status.info` jest tokenem i prefiksem `status.info.surface`.
3. `status.success` jest tokenem i prefiksem `status.success.surface`.
4. `status.warning` jest tokenem i prefiksem `status.warning.surface`.
5. `state.selection.background`, `state.selection.foreground` — klucze z kropką bez tokenu `state.selection`; nie ustalono, czy kropka jest częścią nazwy czy separatorem ścieżki.

## 7. Kwestie nierozstrzygnięte

- **F-02** (struktura JSON vs API QML) — **nierozstrzygnięte.** Konwencja kluczy JSON bez zmian, brak struktury zagnieżdżonej, brak generowania API, brak wyboru mapowania na `TuxonTheme.colors.*`. Walidator jedynie raportuje kolizje jako WARNING.
- **F-03** (kontrakt fallbacku Adaptive Glass) — **nierozstrzygnięte** (`TBD-G01`, `TBD-G05`, `TBD-G06` otwarte).
- **F-06** (źródło trybu System) — **nierozstrzygnięte** (`TBD-M01`…`TBD-M03` otwarte).
- F-04 i F-07 nie były przedmiotem tego zadania i pozostają bez zmian.
- Wszystkie 17 pozycji TBD pozostają otwarte (`status: "TBD"`).

## 8. Potwierdzenie zakresu

- Nie utworzono ani nie zmieniono kodu QML, singletonów ani klas C++.
- Nie modyfikowano repozytorium TDE.
- Nie instalowano pakietów (Python — wyłącznie biblioteka standardowa).
- Nie rozpoczęto M54 Foundation.
- Zmiany ograniczają się do plików wymienionych w §3, wszystkie w `docs/`.
