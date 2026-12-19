# Color System 1.0 — poprawki po audycie Codexa (C-01, C-02, C-03)

**Data:** 2026-12-18
**Podstawa:** [CODEX-COLOR-SYSTEM-1.0-FINAL-AUDIT.md](CODEX-COLOR-SYSTEM-1.0-FINAL-AUDIT.md) — findingi C-01 (HIGH), C-02 (MEDIUM), C-03 (HIGH)
**Charakter:** dokumentacja. Bez kodu, bez zmian wartości, struktury JSON ani modeli. Nie wykonano commitów ani push.

## 1. Zakres wykonanych zmian

Zmieniono wyłącznie miejsca potrzebne do usunięcia trzech niejednoznaczności. Pozostałe findingi audytu (C-04…C-08) nie były przedmiotem zadania (§7).

## 2. Zmodyfikowane pliki

| Plik | Zmiana |
|---|---|
| `docs/design-language/color/COLOR-SYSTEM.md` | §2: nota o znaczeniu terminu „publikacja” w D-23 (tekst decyzji bez zmian); §5: blok „Status specyfikacji” z tabelą *zatwierdzone ↔ otwarte* i warunkiem rozpoczęcia implementacji; §5.1: rozdzielenie interfejsu backendu i interfejsu klienta portalu; §5.2: zaktualizowany diagram; §5.4: doprecyzowanie samodzielnego TDE; §5.5: sześciopunktowy przepływ publikacji; §5.8: zdanie o `SettingChanged`; §5.11 i §6: zakres otwarty `TBD-M01` |
| `docs/design-language/color/ADAPTIVE-GLASS.md` | §5.1 p. 2: deklaracja zgodności z WCAG zastąpiona obowiązkowym kryterium akceptacji, które nie zostało jeszcze zweryfikowane |
| `docs/design-language/color/tokens/tuxon-color-tokens-1.0.json` | wyłącznie `pending` → `TBD-M01.remainingOpen`: synchronizacja z §6 (status, decyzje częściowe i pozostałe pola bez zmian) |
| `docs/design-language/color/tools/test_validate_color_tokens.py` | test 14e: zaktualizowany fragment oczekiwanego tekstu `remainingOpen` |
| `docs/README.md` | odnośnik do tego raportu |
| `docs/audits/COLOR-SYSTEM-1.0-CODEX-REMEDIATION.md` | **utworzony** — ten raport |

## 3. Rozwiązanie findingów

### C-01 — TBD-M01: status specyfikacji i granice kontraktu

- Na początku `COLOR-SYSTEM.md §5` dodano blok **„Status specyfikacji”**: F-06 i D-19…D-23 określają **zasady i granice architektoniczne**, a nie kompletną specyfikację implementacyjną. `TBD-M01` pozostaje otwarte.
- Tabela dwóch kolumn oddziela to, co zatwierdzone na poziomie architektury, od tego, co otwarte przed implementacją: właściciel i mechanizm niezależnego źródła `environmentPreference`, sposób zapewnienia jego niezależności od publikacji portalowej TDE (z zastrzeżeniem, że samo określenie „niezależne” nie jest gwarancją techniczną), kontrakt TDE Appearance Service → TuxonUI, reprezentacja stanów, błędów i braku dostępności źródła, szczegóły integracji.
- Dopisano **warunek rozpoczęcia implementacji trybu System**: osobne rozstrzygnięcie wszystkich otwartych pozycji. Dokument nie wybiera mechanizmu i nie projektuje API.
- §5.4 „Samodzielne środowisko TDE” — trzy jawne punkty: brak źródła = No preference; No preference → fallback `light` (backend udostępnia `2`); zakaz użycia własnej publikacji portalowej, w tym odczytu `color-scheme` przez `org.freedesktop.portal.Settings`, jako źródła `environmentPreference`.
- **Synchronizacja TBD-M01:** zakres otwarty w §6, §5.11 i JSON uzupełniono o „właściciela” źródła, „sposób zapewnienia jego niezależności” i „brak dostępności źródła”, czyli elementy, których finding wymaga przed implementacją. Status `TBD` i decyzje częściowe `D-19, D-23` — bez zmian.

### C-02 — klient XDG Portal Settings a implementacja backendu

- §5.1: dawny wiersz „XDG Desktop Portal Settings” rozdzielono na dwa:
  - **implementacja backendu** `org.freedesktop.impl.portal.Settings` — przez nią TDE dostarcza i aktualizuje wynikową wartość `color-scheme`;
  - **interfejs klienta** `org.freedesktop.portal.Settings` — read-only, odczyt i `SettingChanged` dla aplikacji zewnętrznych; jawnie „nie jest interfejsem zapisu”.
- Wiersz TDE Appearance Service mówi teraz o dostarczaniu wartości do implementacji backendu i wymienia zapis przez interfejs klienta w kolumnie „Nie odpowiada za”.
- §5.5: sześć kroków przepływu dokładnie wg zadania (rozstrzygnięcie → backend `impl` → odczyt przez klienta → `SettingChanged` → brak zapisu przez klienta → brak odczytu własnej publikacji). Komponent TDE realizujący backend należy do szczegółów integracji (`TBD-M01`) i nie został wybrany.
- §5.2: diagram rozdziela implementację backendu po stronie TDE, frontend `xdg-desktop-portal` z read-only `org.freedesktop.portal.Settings` i aplikacje.
- §2: nota, że „publikacja” w D-23 oznacza udostępnienie przez backend. Treść decyzji D-23 nie została zmieniona.
- Semantyka bez zmian: `light` → `2`, `dark` → `1`, brak publikacji `0` jako trybu System.

### C-03 — Opaque Surface a WCAG 2.2 AA

- `ADAPTIVE-GLASS.md §5.1 p. 2`: zdanie „samodzielnie spełnia wymagania WCAG 2.2 AA” zastąpiono **obowiązkowym kryterium akceptacji**. Opaque Surface musi umożliwiać spełnienie WCAG 2.2 AA dla właściwych elementów powierzchni (tekst, ikony, stany, statusy, focus) bez przezroczystości i blur.
- Dopisano wprost: **zgodność nie została jeszcze potwierdzona**, bo kolor jest nieustalony (`TBD-G01`). Weryfikacja (V-8, V-9) ma nastąpić po zatwierdzeniu koloru, a do tego czasu żadna powierzchnia glass nie spełnia kontraktu D-17.
- Model Opaque / Tinted / Full Glass, obowiązkowość Opaque Surface i wymóg dostępności — bez zmian i bez osłabienia. Innych deklaracji osiągniętej zgodności w dokumentach koloru nie znaleziono (przeszukano `spełnia`/`spełni`).

## 4. Wyniki walidatora i testów

| Kontrola | Wynik |
|---|---|
| `validate_color_tokens.py` | **PASS=13, WARNING=0, FAIL=0**, exit 0; `[links]` 42 odnośniki i kotwice między dokumentami koloru |
| `test_validate_color_tokens.py` | **Ran 52 tests — OK** |
| Składnia JSON | PASS |
| Odnośniki `README.md` + `docs/**/*.md` (z kotwicami) | 0 zerwanych |
| Spójność `TBD-M01` Markdown ↔ JSON | PASS (kontrola `[tbd]` + test 14e) |

## 5. Zachowanie decyzji i wartości

- `themes` w JSON identyczne przed i po zmianie: 79 wartości HEX, struktura zagnieżdżona, hierarchia tokenów bez zmian. Test 13 (SHA-256 palety) PASS.
- Pozostałe pola JSON bez zmian; w `pending` zmieniono wyłącznie `TBD-M01.remainingOpen`. 17 pozycji.
- `TBD-M01` i `TBD-G01` — `status: "TBD"`, otwarte.
- Bez zmian: JSON jako źródło prawdy, cztery warstwy, model Light/Dark/System, D-19…D-23 (treść decyzji), zasady Adaptive Glass i poziomy wariantów, API tokenów semantycznych, R-01…R-09.

## 6. Kwestie nadal otwarte

- `TBD-M01` — właściciel, mechanizm i gwarancja niezależności źródła `environmentPreference`; kontrakt TDE → TuxonUI; reprezentacja stanów, błędów i braku dostępności źródła; integracja (w tym komponent realizujący backend `impl`).
- `TBD-G01` — kolor Opaque Surface; po decyzji weryfikacja V-8/V-9.
- `TBD-M02` (formalne zamknięcie), pozostałe pozycje TBD, F-04, F-07 — bez zmian.

## 7. Problemy poza zakresem (nienaprawione)

1. **C-04 / F-07:** `"status": "approved"` w JSON obejmuje wstępnie zatwierdzone wartości glass. Wymaga decyzji Project Ownera o semantyce statusu.
2. **C-07:** dokumentacja Color System i raporty w `docs/audits/` są nieśledzone w Git, więc pełnego zakresu zmian nie da się odtworzyć z `git diff`. Wymaga decyzji o procesie wersjonowania. Nie wykonano żadnej operacji Git.
3. **Raporty historyczne** (`COLOR-SYSTEM-1.0-DOCUMENTATION-CONSOLIDATION-REPORT.md`, `TBD-M01-XDG-PORTAL-FEEDBACK-LOOP-RESOLUTION.md`) zawierają sformułowania sprzed tych poprawek, np. „Opaque istnieje zawsze i samodzielnie spełnia WCAG 2.2 AA” oraz „publikacja przez portal” bez rozróżnienia backend/klient. Zgodnie z zasadą niemodyfikowania raportów historycznych pozostawiono je bez zmian. Obowiązujący jest stan dokumentów w `docs/design-language/color/`.
4. Nieaktualne audyty `TDL-COLOR-SYSTEM-AUDIT.md` i `TDL-FOUNDATION-AUDIT-RESULT.md` — bez zmian (zgłoszone wcześniej).
