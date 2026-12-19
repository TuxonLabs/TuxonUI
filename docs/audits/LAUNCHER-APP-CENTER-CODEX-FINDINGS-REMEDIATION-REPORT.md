# Launcher A — App Center: korekta dokumentacji po audycie Codexa

**Data:** 2026-12-19
**Zakres:** ograniczona korekta F-01 i F-02; weryfikacja F-03 bez zmian. Bez implementacji, bez zmian koncepcji, bez rozstrzygania pytań otwartych. Nie wykonano commit ani push.
**Dokument główny:** [LAUNCHER-APP-CENTER.md](../design-language/components/LAUNCHER-APP-CENTER.md)

## 1. Audyt

Podstawa: [CODEX-LAUNCHER-APP-CENTER-AUDIT.md](CODEX-LAUNCHER-APP-CENTER-AUDIT.md) z 2026-12-19, wynik **PASS WITH FINDINGS**.

| ID | Waga | Uwaga | Status |
|---|---|---|---|
| F-01 | MEDIUM | §8 wiersz 1: historyczne „Jedna duża powierzchnia z trzema kolumnami” | **naprawiony** |
| F-02 | MEDIUM | D-LA-02 rozszerzone o niezatwierdzone wymaganie czytelności i „struktury trzech kolumn” (`[C]`) | **naprawiony** |
| F-03 | LOW | brak bezpośredniego odnośnika do specyfikacji Launchera w głównym `README.md` | **już rozwiązany, bez zmian** |

**Przebieg prac.** Korekta była wykonana w dwóch przebiegach tego samego dnia. W pierwszym przebiegu wprowadzono zmiany F-01 i F-02 opisane w §2 i §3 oraz dodano wpis Launchera A do głównego `README.md`. Drugi przebieg, zgodnie z poleceniem ograniczonej korekty, sprawdził stan po pierwszym: wymagane zmiany F-01 i F-02 były już w plikach i nie wymagały dalszych edycji. `README.md` nie był w tym przebiegu modyfikowany. Ten raport zastępuje wersję z pierwszego przebiegu.

## 2. F-01 — naprawiony

| Plik | Sekcja | Zmiana |
|---|---|---|
| `docs/design-language/components/LAUNCHER-APP-CENTER.md` | §8, wiersz 1 | „Jedna duża powierzchnia z trzema kolumnami: nawigacja, treść, powitanie i działania” → „Jedna powierzchnia z trzema kolumnami: nawigacja, treść, powitanie i działania”. Zapis zgodny z §1 („jedna powierzchnia”). Status CONFIRMED bez zmian |

Nie zmieniono innych założeń o wyglądzie ani rozmiarze Launchera.

## 3. F-02 — naprawiony

Rozdzielono:

- **Zatwierdzone `D-LA-03`:** proporcje 22% / 55% / 23% obowiązują i zachowują się przy zmianie szerokości Launchera. Decyzja nie została usunięta ani osłabiona.
- **Otwarte `LA-Q39`:** czy zawartość wszystkich kolumn pozostaje czytelna przy szerokości domyślnej 25% i przy innych szerokościach. Czytelność nie jest przedstawiana jako zweryfikowane ani zatwierdzone wymaganie.

| Plik | Sekcja | Zmiana |
|---|---|---|
| `LAUNCHER-APP-CENTER.md` | §2.4 | usunięto wiersz `[C] — D-LA-02` „Zmiana szerokości nie może naruszać czytelności ani struktury trzech kolumn”. Dodano wiersz `[O] LA-Q39`: czytelność niezweryfikowana, decyzje `D-LA-01`…`D-LA-03` nie zawierają wymagania czytelności. Wiersz „Wymaganie czytelności przy stałych proporcjach…” przeformułowano jako warunkową konsekwencję do późniejszej decyzji, bez wyboru rozwiązania. Wiersz 25% uzupełniono: „wartość domyślna, a nie sztywne ograniczenie”. Wiersz proporcji uzupełniono: obowiązują przy szerokości domyślnej i ustawionej przez użytkownika |
| `LAUNCHER-APP-CENTER.md` | §2.6 | opis `D-LA-02`: usunięto zdanie o czytelności i strukturze; dodano „25% nie jest sztywnym ograniczeniem” i wskazanie otwartych parametrów (`LA-Q33`, `LA-Q35`, `LA-Q37`, `LA-Q38`). Opis `D-LA-03`: dodano „Proporcje są niezmienne, niezależnie od szerokości Launchera” |
| `LAUNCHER-APP-CENTER.md` | §8 | wiersz 31: bez odwołania do czytelności i struktury, z dopiskiem „25% nie jest sztywnym ograniczeniem”. Wiersz 32: czytelność przy 25% i przy innych szerokościach, „nie jest zatwierdzonym wymaganiem”, OPEN |
| `LAUNCHER-APP-CENTER.md` | §9, `LA-Q02` | „`D-LA-02` wymaga zachowania struktury trzech kolumn…” → „`D-LA-03` ustala niezmienne proporcje trzech kolumn…; nie rozstrzygnięto, czy na małych i pionowych ekranach obowiązuje ten sam układ trzech kolumn”. Status OPEN |
| `LAUNCHER-APP-CENTER.md` | §9, `LA-Q39` | pytanie: „czy zawartość wszystkich kolumn pozostaje czytelna przy 25% i przy innych szerokościach”; dopasowanie elementów opisane warunkowo; uzasadnienie: decyzje nie zawierają wymagania czytelności. Status OPEN |
| `LAUNCHER-APP-CENTER.md` | §2.2 | „…jak zawartość … zachowuje czytelność” → „…czy zawartość … pozostaje czytelna” (usunięte założenie, że czytelność jest zachowana; zdanie wskazane pośrednio przez F-02) |
| `LAUNCHER-APP-CENTER.md` | §9.1 | wpis historii o korekcie zapisu `D-LA-02` po F-02; `LA-Q39` OPEN, treść decyzji bez zmian |
| `docs/audits/LAUNCHER-APP-CENTER-UPDATE-REPORT.md` | nagłówek; §3 (wiersze „§2.4” i „§9”); §5 (`LA-Q02`); §6 | nota o korekcie z odnośnikiem do tego raportu; usunięto przedstawianie czytelności i „struktury trzech kolumn” jako wymagania `D-LA-02`; §6 stwierdza, że decyzje nie zawierają wymagania czytelności, a kwestia jest otwarta (`LA-Q39`) |

Nie zaprojektowano mechanizmu adaptacji zawartości.

**Uwaga dla Project Ownera (bez rozstrzygnięcia).** Usunięte zdanie „Zmiana szerokości nie może naruszać czytelności ani struktury trzech kolumn” pochodziło z polecenia aktualizacji z 2026-12-19 (sekcja „Szerokość”). Zgodnie z audytem i poleceniem korekty nie jest częścią `D-LA-02`. Jeśli wymaganie czytelności ma być decyzją, wymaga osobnego, jawnego zatwierdzenia.

## 4. F-03 — już rozwiązany, bez zmian

Zweryfikowano aktualny `README.md`, sekcja Documentation, lista „Completed so far”. Zawiera wpis:

> **Launcher A — App Center** (odnośnik do `docs/design-language/components/LAUNCHER-APP-CENTER.md`) — concept document for the Tuxon Launcher, variant A (App Center), with approved decisions on placement, default width and column proportions and a list of open questions. Not yet an approved component specification (in Polish)

- Odnośnik prowadzi do `docs/design-language/components/LAUNCHER-APP-CENTER.md` i działa.
- Opis wskazuje, że to dokument koncepcji, a nie zatwierdzona specyfikacja komponentu.
- Wpis dodano w pierwszym przebiegu tej korekty (§1), po dacie audytu. W drugim przebiegu `README.md` nie był modyfikowany.

## 5. Zachowanie zatwierdzonych decyzji

| Decyzja | Treść po korekcie (§2.6) | Wynik |
|---|---|---|
| `D-LA-01` | po lewej stronie ekranu; odstęp od lewej krawędzi i od dolnego panelu; nie wyśrodkowany, nie przyklejony; wartości odstępów OPEN (`LA-Q36`) | bez zmian |
| `D-LA-02` | domyślnie 25% szerokości ekranu; użytkownik może zmieniać szerokość; 25% nie jest sztywnym ograniczeniem; zakres, min/max, sposób zmiany, wiele monitorów OPEN | znaczenie bez zmian; usunięto wyłącznie niezatwierdzone zdanie (F-02) |
| `D-LA-03` | lewa 22%, środkowa 55%, prawa 23%; niezmienne, niezależnie od szerokości Launchera | bez zmian |

Wartość 25% i proporcje 22/55/23 nie zostały zmienione.

## 6. Statusy pytań

| Pytanie | Status |
|---|---|
| `LA-Q03` | RESOLVED → `D-LA-01` |
| `LA-Q33`, `LA-Q34`, `LA-Q35`, `LA-Q36`, `LA-Q37`, `LA-Q38` | OPEN |
| `LA-Q39` | **OPEN — nie została rozstrzygnięta** |

Pozostałe pytania zachowały statusy. W `LA-Q02` zmieniono tylko odwołanie (`D-LA-02` → `D-LA-03`); status OPEN.

## 7. Walidacja

| Kontrola | Metoda | Wynik |
|---|---|---|
| F-01 | wyszukanie „duża powierzchnia” | PASS — tylko cytat historyczny w §3 raportu aktualizacji (opis wcześniejszej zmiany §1) |
| F-02 | wyszukanie „nie może naruszać”, „wymaga czytelności”, „wymaga zachowania”, „wymaganie zachowania”, „Wymaganie czytelności” w specyfikacji i raporcie aktualizacji | PASS — tylko cytat w §9.1 specyfikacji, opisujący usunięcie zdania |
| Wystąpienia „czytelność” w specyfikacji | przegląd | PASS — czytelność zawartości przy szerokości występuje wyłącznie jako OPEN (`LA-Q39`); pozostałe wystąpienia dotyczą Adaptive Glass (§5.2), głębi bez cieni (`LA-Q28`) i oceny hierarchii (§10) |
| Spójność §2, §7, §8, §9, §10 | przegląd | PASS — §7 nie zawiera wymagań czytelności; §10 wskazuje `LA-Q02`, `LA-Q39` jako nieopisane |
| `D-LA-01`…`D-LA-03` | §2.6 i odwołania w §2, §7, §8, §9 | PASS |
| `LA-Q03`, `LA-Q33`…`LA-Q39` | statusy w §9 | PASS |
| Tabela §9 | liczba kolumn | PASS — jednakowa we wszystkich 41 wierszach |
| Odnośniki i anchory | skrypt pomocniczy poza repozytorium dla: specyfikacji, raportu specyfikacji, raportu aktualizacji, tego raportu, `docs/README.md`, `README.md` | PASS |
| Wartości kolorów i tokeny | brak HEX; nazwy tokenów zgodne z JSON | PASS |
| Color System 1.0 | `docs/design-language/color/tools/validate_color_tokens.py` | PASS — `SUMMARY: PASS=13 WARNING=0 FAIL=0` |

W repozytorium nie ma innego walidatora dokumentacji.

## 8. Zakres zmian w Git

| Plik | Stan w git | Zmiana w ramach korekty |
|---|---|---|
| `docs/design-language/components/LAUNCHER-APP-CENTER.md` | nieśledzony | F-01, F-02 |
| `docs/audits/LAUNCHER-APP-CENTER-UPDATE-REPORT.md` | nieśledzony | F-02 + nota |
| `docs/audits/LAUNCHER-APP-CENTER-CODEX-FINDINGS-REMEDIATION-REPORT.md` | nieśledzony, nowy | ten raport |
| `README.md` | śledzony, zmodyfikowany (1 wiersz) | wpis F-03 z pierwszego przebiegu; w drugim przebiegu bez zmian |

`docs/README.md` ma zmiany z wcześniejszych etapów prac nad Launcherem (sprzed audytu) i nie był edytowany w ramach korekty. `CODEX-LAUNCHER-APP-CENTER-AUDIT.md` i `LAUNCHER-APP-CENTER-SPECIFICATION-REPORT.md` nie były edytowane.

## 9. Brak zmian poza zakresem

- **Kod:** brak zmian; repozytorium nie zawiera plików `.qml`, `.cpp` ani `.h`.
- **Color System 1.0:** brak zmian w `docs/design-language/color/` (git diff pusty; walidator PASS).
- **Visual Baseline 1.0:** `VISUAL-BASELINE.md`, `VISUAL-SURFACES.md`, `VISUAL-REFERENCE-MAPPING.md` nieedytowane (data modyfikacji 2026-12-18).
- **Koncepcja Launchera, katalogi, pytania otwarte:** bez zmian, bez reorganizacji, bez rozstrzygnięć.
