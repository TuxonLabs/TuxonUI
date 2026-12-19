# TBD-M01 — rozstrzygnięcie sprzężenia zwrotnego XDG Desktop Portal

**Zadanie:** TuxonUI — TBD-M01: Resolution of XDG Portal Feedback Loop
**Data:** 2026-12-18
**Charakter:** wyłącznie dokumentacja i manifest TBD. Bez implementacji TDE Appearance Service, backendu portalu, QML ani C++.
**Poprzedni etap:** [COLOR-SYSTEM-1.0-DOCUMENTATION-CONSOLIDATION-REPORT.md](COLOR-SYSTEM-1.0-DOCUMENTATION-CONSOLIDATION-REPORT.md) (nie modyfikowany)

## 1. Problem sprzężenia zwrotnego

Kontrakt trybów po konsolidacji (D-19) zakładał, że TDE Appearance Service:

- **odczytuje** preferencję środowiska przez XDG Desktop Portal Settings, oraz
- **publikuje** preferencję Tuxona aplikacjom zewnętrznym przez backend tego samego portalu.

Gdy TDE dostarcza backend portalu, oba kierunki dotyczą tego samego klucza `org.freedesktop.appearance` / `color-scheme`. Przy `colorScheme = system` TDE mógłby odczytać jako „preferencję środowiska” wartość, którą sam opublikował. Rozstrzygnięcie zależałoby wtedy od własnego wyjścia: pierwsza wartość utrwalałaby się sama, a zmiany mogłyby oscylować. Ryzyko zgłoszono w raporcie konsolidacji (ryzyko nr 1) i ujęto w zakresie `TBD-M01`.

## 2. Zatwierdzona decyzja (D-23)

| Zasada | Treść |
|---|---|
| Źródło prawdy | TDE Appearance Service jest **jedynym wewnętrznym źródłem prawdy** o `colorScheme`, `environmentPreference` i `resolvedScheme` |
| Rola portalu | XDG Desktop Portal Settings jest **interfejsem publikacji** motywu wynikowego dla aplikacji zewnętrznych; nie jest wewnętrznym źródłem prawdy TDE |
| Zakaz | TDE **nie odczytuje własnej publikacji portalowej** jako preferencji środowiska |
| Niezależne źródło | `environmentPreference` pochodzi ze źródła niezależnego od publikacji TDE; brak dostępu = **No preference**; nie tworzy się dodatkowego mechanizmu, by tego uniknąć |
| Fallback | brak niezależnego źródła, No preference, błąd odczytu, nieznana wartość → `light` |
| Publikacja | `light` → `2`, `dark` → `1`; zawsze konkretny wynik; `0` nigdy nie oznacza trybu `system` |
| Aktualizacja | zmiana wyboru użytkownika lub niezależnej preferencji → ponowne rozstrzygnięcie i aktualizacja publikacji, bez restartu TDE ani aplikacji |
| Zakaz rozszerzania | brak osobnego ustawienia „Desktop Color Scheme”, drugiego systemu preferencji, alternatywnego resolvera, zależności od compositora, KDE Plasma i Wayfire IPC |

## 3. Zmiany w dokumentacji

| Plik | Zmiana |
|---|---|
| `docs/design-language/color/COLOR-SYSTEM.md` | §2: nowa decyzja **D-23**, zaktualizowane odsyłacze w D-20…D-22 i we wstępie; §5 przepisany (szczegóły niżej); §6: wiersz `TBD-M01` (decyzje częściowe `D-19, D-23`, nowy zakres otwarty) |
| `docs/design-language/color/tokens/tuxon-color-tokens-1.0.json` | `pending` → `TBD-M01`: `partialDecisions` = `["D-19", "D-23"]`, nowe `remainingOpen`; pozostałe pola i 16 pozostałych pozycji bez zmian |
| `docs/design-language/color/tools/test_validate_color_tokens.py` | test 14b: oczekiwany komunikat uwzględnia `D-23`; nowy test 14e (`TBD-M01` otwarte, `D-19` + `D-23`) |
| `docs/README.md` | odnośnik do tego raportu |
| `docs/audits/TBD-M01-XDG-PORTAL-FEEDBACK-LOOP-RESOLUTION.md` | **utworzony** — ten raport |

Struktura nowego `COLOR-SYSTEM.md §5`:

| Sekcja | Zawartość |
|---|---|
| §5.1 Odpowiedzialność | TDE Appearance Service jako jedyne wewnętrzne źródło prawdy; portal jako interfejs publikacji (nie wejście, nie źródło prawdy); TuxonUI bez odczytu portalu i bez rozstrzygania trybu System |
| §5.2 Rozdzielenie odczytu od publikacji | **diagram przepływu danych** (niezależne źródło → TDE → kontrakt TDE / publikacja portalowa; brak powrotu publikacji jako wejścia) i 4 zasady |
| §5.3 Tryby i priorytet | `system` / `light` / `dark`; priorytet; rozstrzygnięcie w TDE Appearance Service |
| §5.4 Niezależne źródło | brak źródła = No preference; interpretacja 0/1/2/inne, gdy źródło używa semantyki `color-scheme`; **samodzielne środowisko TDE** → No preference → `light`, publikacja `2` |
| §5.5 Publikacja | tabela `light`→`2`, `dark`→`1`; zakaz `0` jako trybu `system`; publikowany jest wynik, nie wybór; `SettingChanged` dla aplikacji zewnętrznych |
| §5.6 Fallback i diagnostyka | 4 przyczyny z kolumną publikacji; przyczyna robocza `portal-unavailable` zastąpiona przez `source-unavailable` (brak niezależnego źródła) |
| §5.7 Trwałość | bez zmian merytorycznych; dopisano, że wartość publikowana nie jest preferencją |
| §5.8 Aktualizacja | wyzwalacze: wybór użytkownika i niezależna preferencja; `SettingChanged` nie jest wejściem TDE |
| §5.9 Tabela rozstrzygania | dodana kolumna publikowanej wartości `color-scheme` |
| §5.10 Model stanu | `environmentPreference` nigdy z własnej publikacji; `environmentStatus` z `source-unavailable` |
| §5.11 Kwestie otwarte | wiersz `TBD-M01` rozdzielony na część rozstrzygniętą i otwartą |

Nie zmieniano: `COLOR-TOKENS.md`, `ADAPTIVE-GLASS.md`, `COLOR-ACCESSIBILITY.md`, walidatora, wcześniejszych raportów.

Uwaga terminologiczna: nazwa robocza `source-unavailable` zastępuje `portal-unavailable`, bo po D-23 źródłem preferencji środowiska nie jest portal TDE. Treść D-20 (fallback `light` z rozróżnieniem diagnostycznym) i pozycja `TBD-M02` są bez zmian.

## 4. Zaktualizowany zakres TBD-M01

**Status:** `TBD` — pozycja **nie jest zamknięta**.

| | Zakres |
|---|---|
| **Decyzje zatwierdzone** (D-19, D-23) | TDE Appearance Service jako właściciel preferencji i jedyne wewnętrzne źródło prawdy; XDG Portal jako mechanizm publikacji dla aplikacji zewnętrznych; zakaz odczytu własnej publikacji; niezależne źródło preferencji środowiskowej; fallback `light`; publikowanie wynikowego schematu `1` lub `2` |
| **Pozostaje otwarte** (dosłownie w §6 i JSON) | Dokładny kontrakt techniczny TDE Appearance Service → TuxonUI; konkretny mechanizm dostarczania niezależnej preferencji środowiskowej; sposób reprezentacji stanów i błędów w kontrakcie; szczegóły integracji i aktualizacji |

## 5. Pozostałe kwestie techniczne

1. **Kontrakt TDE → TuxonUI:** interfejs i transport, z zachowaniem izolacji D-16 (bez Wayfire IPC, KDE Plasma i backendów TDE w TuxonUI).
2. **Mechanizm niezależnego źródła preferencji środowiska:** jakie źródło spełnia warunek niezależności od publikacji TDE. W samodzielnym środowisku TDE takiego źródła może nie być — wtedy obowiązuje No preference → `light` (bez tworzenia dodatkowego mechanizmu).
3. **Reprezentacja stanów i błędów:** ostateczna forma `environmentStatus` (nazwy robocze: `ok`, `no-preference`, `source-unavailable`, `read-error`, `unknown-value`).
4. **Integracja i aktualizacja:** kolejność aktualizacji stanu dla TuxonUI i publikacji portalowej, emisja `SettingChanged`.
5. Poza `TBD-M01`, bez zmian: `TBD-M02` (do formalnego zamknięcia), `TBD-M03` (nośnik zapisu), F-04, F-07.

## 6. Wyniki walidacji

| Kontrola | Wynik |
|---|---|
| `validate_color_tokens.py` | **PASS=13, WARNING=0, FAIL=0**, exit 0 |
| `test_validate_color_tokens.py` | **Ran 52 tests — OK**. Pierwsze uruchomienie: 1 niepowodzenie (test 14b miał zakodowaną starą listę `['D-19']`); po poprawie oczekiwania i dodaniu testu 14e — 52/52 OK |
| Spójność `TBD-M01` Markdown ↔ JSON | PASS — tytuł, decyzje częściowe i zakres otwarty identyczne (kontrola `[tbd]` walidatora + test 14e) |
| Pozostałe 16 pozycji TBD | bez zmian — porównanie JSON przed/po: zmieniona wyłącznie pozycja `TBD-M01`; diff §6: zmieniony wyłącznie wiersz `TBD-M01` |
| Wartości HEX i palety | bez zmian — `themes` w JSON identyczne przed/po; test 13 (SHA-256 palety) PASS |
| Odnośniki | walidator: 41 odnośników między dokumentami koloru — PASS; pełne sprawdzenie `README.md` + `docs/**/*.md` z kotwicami — 0 zerwanych |
| Składnia JSON | PASS |
| `git diff` / zakres | zmiany wyłącznie w plikach z §3; brak zmian poza `docs/`; brak commitów i push |

## 7. Potwierdzenie zakresu

- Nie implementowano TDE Appearance Service, backendu portalu, QML ani C++; nie modyfikowano repozytorium TDE.
- Nie zmieniono palet, tokenów ani wartości HEX.
- `TBD-M01` pozostaje otwarte; pozostałe 16 pozycji bez zmian.
- F-04 i F-07 nierozstrzygnięte.
- Nie dodano ustawienia „Desktop Color Scheme”, drugiego systemu preferencji, alternatywnego resolvera ani zależności od compositora, KDE Plasma lub Wayfire IPC.
