# PO-2 — raport z wdrożenia polityki licencyjnej

Data: 2026-12-30. Wykonawca: Claude Code
Status: **CLOSED / ACCEPTED** (§13)

## 1. Cel i zakres

Wdrożenie zatwierdzonej polityki licencyjnej w repozytorium TuxonUI według REUSE 3.3 i SPDX, dokumentacja oraz analiza LGPL dla M55. Komponentów, stylu, licencji komercyjnej, CLA ani polityki marki nie tworzono. **M55 nie rozpoczęto.**

## 2. Decyzje Project Ownera

Macierz PO-2 i zasady są w [polityce, §1](LICENSING-POLICY.md#1-macierz-licencji). W trakcie zadania PO rozstrzygnął sprawy, których macierz nie obejmowała:

| Sprawa | Decyzja |
|---|---|
| walidator, jego testy i `.gitignore` | `MIT` |
| teksty LGPL i GPL, gdy nie ma jeszcze biblioteki | dodać dopiero w M55 |
| obraz koncepcyjny Launchera (PNG) | usunąć |
| audyt zewnętrznej biblioteki UI z M54 Task 1 | usunąć z odnośnikami; był tylko rozpoznaniem, a według PO niczego z tej biblioteki nie przejęto |
| przykłady kodu w dokumentach | P-03: dokument na CC-BY-4.0, własne przykłady także na MIT; cudze materiały i fragmenty implementacji biblioteki zachowują swoje licencje. **Formalnie zatwierdzone** 2026-12-30 |
| kryterium AC-01 | P-02: wymagane są teksty licencji używanych przez istniejące pliki; teksty dla przyszłych komponentów dochodzą z ich implementacją |
| właściciel praw | P-04: **Michał Mazur (TuxonLabs)**; TuxonLabs jest marką, nie podmiotem prawnym |
| narzędzie REUSE | P-01: zgoda na stałą instalację przez `pipx` dla użytkownika |

## 3. Stan przed zmianami

- Gałąź `main`, commit `43415c0`, zgodna z `origin/main`. Repozytorium jest **publiczne**.
- `LICENSE` stwierdzał, że licencji nie wybrano, i zawierał notę TuxonLabs z 2026 r. z zastrzeżeniem wszystkich praw. Oznaczeń SPDX nie było.
- 30 plików w Git: 25 dokumentów Markdown, `LICENSE`, `.gitignore`, jeden plik tokenów i dwa skrypty Pythona.
- Poza Git: 8 dokumentów wewnętrznych i jeden PNG. Treści dokumentów nie zmieniono; później je przeniesiono (§10, P-05).
- Biblioteki QML, kodu C++, stylu, osobnych przykładów i aplikacji demonstracyjnych nie ma.

## 4. Zmiany

| Plik | Zmiana |
|---|---|
| `LICENSES/MIT.txt`, `LICENSES/CC-BY-4.0.txt` | nowe, oficjalne teksty bez zmian |
| `REUSE.toml` | nowy |
| `docs/LICENSING-POLICY.md` | nowy; zawiera też rejestr decyzji licencyjnych |
| `docs/PO-2-IMPLEMENTATION-REPORT.md` | nowy |
| `LICENSE` | „nie wybrano” zastąpione zestawieniem licencji; nota: Michał Mazur (TuxonLabs) |
| `README.md`, `docs/README.md` | sekcja o licencjach i odnośniki; w głównym README także właściciel praw i informacja o wstrzymaniu przyjmowania zewnętrznego kodu |
| `docs/research/M54/` | usunięty jedyny dokument, audyt z M54 Task 1, razem z odnośnikami w README. Pozostaje w historii Git od commita `9b9fa71` |
| `validate_color_tokens.py`, `test_validate_color_tokens.py` | tylko trzy wiersze nagłówka |

Oznaczenia właściciela zmieniono we wszystkich nowych notach. Audyty historyczne i oficjalne teksty licencji są nietknięte.

Tokeny, specyfikacje i pozostałe raporty historyczne są bez zmian.

**Obraz PNG.** Gdy Claude Code przystąpił do usunięcia, pliku już nie było w repozytorium; leżał w koszu systemowym. Claude Code niczego nie usuwał i kosza nie zmieniał. Dokumenty `LAUNCHER-APP-CENTER.md` i dwa raporty nadal wymieniają go jako materiał źródłowy „nieśledzony”. Nie poprawiano ich, bo są to zatwierdzone opisy i zapisy historyczne.

## 5. Pokrycie licencyjne

| Materiał | Pliki | Licencja | Sposób |
|---|---|---|---|
| Dokumenty w Git, razem z dwoma nowymi | 26 | `CC-BY-4.0` | `REUSE.toml` |
| Tokeny JSON | 1 | `MIT` | `REUSE.toml` |
| Narzędzia | 2 | `MIT` | nagłówek |
| `.gitignore` | 1 | `MIT` | `REUSE.toml` |
| `LICENSE`, `LICENSES/`, `REUSE.toml` | 4 | zwolnione przez specyfikację | — |

Razem 30 plików objętych i 30 oznaczonych. Przed wyniesieniem ośmiu dokumentów wewnętrznych (§10, P-05) było ich 38.

## 6. Materiały zewnętrzne

| Materiał | Wynik |
|---|---|
| Fonty, ikony, logotypy, grafiki | brak w repozytorium |
| Cudzy kod | nie znaleziono; skrypty używają tylko biblioteki standardowej Pythona |
| Dokumenty typografii | tylko nazwy i odnośniki do fontów |
| PNG launchera | metadane C2PA wskazują ChatGPT (`gpt-image`); usunięty, nigdy nie był w Git |

Ocena opiera się na treści plików, historii Git i metadanych. Nie porównywano tekstów z zasobami internetu.

## 7. Konfiguracja REUSE

- **Wąskie reguły.** Nie ma reguły dla całego repozytorium, więc nowy, nieopisany plik zostanie zgłoszony, zamiast po cichu dostać naszą licencję. Wyjątek: każdy nowy `docs/**/*.md` dostaje CC-BY-4.0, chyba że ma własne oznaczenie.
- **JSON** jest opisany z zewnątrz, więc jego treść i schemat się nie zmieniają.
- **CC-BY-4.0** pochodzi z creativecommons.org i jest identyczny z kopią w Debianie. **MIT** pochodzi z listy SPDX; jest wzorem z polami na rok i właściciela, a właściwa nota jest w `LICENSE` i oznaczeniach plików.

## 8. Walidacja

| Nr | Sprawdzenie | Wynik |
|---|---|---|
| 1 | Oznaczenia SPDX: poprawne identyfikatory z aktualnej listy, zgodne z macierzą | **PASS**, 30 z 30 plików |
| 2 | Teksty: każda użyta licencja ma plik, żaden plik nie jest zbędny | **PASS** dla używanych; LGPL i GPL odłożone |
| 3 | Pokrycie plików, także poza Git | **PASS**, 30 z 30 |
| 4 | `reuse lint`, wersja 6.3.0 | **PASS**: 30 z 30 plików z prawami i licencją; 0 brakujących, zbędnych i błędnych licencji; zgodność z REUSE 3.3 |
| 5 | `REUSE.toml`: składnia, klucze, wartości i kolejność reguł według specyfikacji 3.3 | **PASS**, potwierdzone przez `reuse lint` |
| 6 | Tokeny JSON | **PASS**, plik identyczny z `43415c0`; walidator 13 PASS, 0 FAIL |
| 7 | Testy walidatora | **PASS**, 52 z 52, tak samo przed zmianami |
| 8 | `git diff` | **PASS**: zmienione tylko pliki z §4; poza nagłówkami skrypty są identyczne |
| 9 | Informacje o materiałach zewnętrznych | **PASS**, w repozytorium nie ma takich plików ani cudzych not |
| 10 | Zgodność z decyzjami PO-2 | **PASS** |

`reuse spdx` podaje dla wszystkich 30 plików jednego właściciela: 2026 Michał Mazur (TuxonLabs). Wcześniejszy własny skrypt kontrolny dał ten sam wynik; rozstrzyga narzędzie oficjalne.

## 9. Konsekwencje LGPL dla M55

Analiza techniczna, **nie opinia prawna**. Numery paragrafów dotyczą [LGPL 3.0](https://www.gnu.org/licenses/lgpl-3.0.html).

### 9.1 Potwierdzone wymagania

| Temat | Wymaganie |
|---|---|
| Aplikacja korzystająca z biblioteki | może mieć własną licencję, także zamkniętą (§4), jeśli nie ogranicza modyfikowania biblioteki i inżynierii wstecznej do debugowania tych zmian |
| Informowanie odbiorców | widoczna informacja o bibliotece i jej licencji oraz teksty LGPL i GPL (§4a, §4b). Jeśli aplikacja pokazuje noty copyright, także nota biblioteki (§4c) |
| Możliwość podmiany | jedna z dwóch dróg: materiały do ponownego połączenia (§4d0) albo mechanizm współdzielonej biblioteki, która jest już w systemie użytkownika i działa po podmianie na zgodną wersję (§4d1) |
| Łączenie statyczne | dozwolone, ale pozostaje droga §4d0: trzeba dać kod lub pliki obiektowe aplikacji pozwalające ją ponownie złożyć |
| Źródła biblioteki | kto przekazuje jej postać binarną, zapewnia odpowiadające źródła na zasadach GPL §6 |
| Publiczne nagłówki C++ | duże funkcje inline, makra i szablony (ponad 10 wierszy) rodzą dodatkowe obowiązki (§3) |
| Urządzenia konsumenckie | mogą wymagać informacji instalacyjnych (§4e) |

**Qt.** Według pliku copyright pakietu Debiana 6.8.2 główna część `qt6-declarative` ma licencję LGPL-3 lub GPL-2, a kompilator QML (`src/qmlcompiler`) GPL-3 z wyjątkiem Qt 1.0. Obowiązki Qt istnieją niezależnie od licencji TuxonUI, a każdy użyty moduł trzeba sprawdzić osobno.

### 9.2 Rekomendacje techniczne

| Temat | Rekomendacja |
|---|---|
| Postać biblioteki | współdzielony moduł QML i biblioteka `.so` w pakiecie systemowym; dynamiczne Qt z Debiana. To najprostsza droga do §4d1 |
| Zgodność | stabilny SONAME i wersjonowane API, bo podmiana ma działać z tą samą aplikacją |
| Zasoby `qrc` | QML osadzony w `.so` **biblioteki** jest w porządku: odbiorca podmienia cały `.so`. **Nie osadzać** komponentów TuxonUI w pliku aplikacji i nie kopiować ich do jej repozytorium |
| `qmlcachegen` | kompilować komponenty wewnątrz biblioteki. Sprawdzić testem, że aplikacja działa po podmianie biblioteki na zmienioną, i nie używać optymalizacji wiążących ją z wnętrzem konkretnej wersji |
| Nagłówki C++ | krótkie; implementacja w plikach `.cpp` |
| Statyczne budowanie | nie wspierać oficjalnie |
| Pakiety DEB | biblioteka, moduł QML i pliki deweloperskie osobno; pełny `debian/copyright`; publikowany pakiet źródłowy. LGPL-3 i GPL-3 wskazuje się w `/usr/share/common-licenses` |
| Aplikacje zamknięte | gotowy wzór informacji o licencjach i zależność od pakietu systemowego zamiast dołączania kopii |
| Tokeny | generować z JSON w czasie budowania i zachować notę MIT |

### 9.3 Do konsultacji prawnej

1. Czy import, dziedziczenie i nadpisywanie komponentów QML to w całości „korzystanie z interfejsu” w rozumieniu LGPL. Licencja mówi o klasach, nie o QML.
2. Status kodu, który `qmlcachegen` tworzy dla aplikacji na podstawie typów biblioteki.
3. Dystrybucja, w której użytkownik nie może podmienić biblioteki, np. zamknięte obrazy lub sklepy z aplikacjami.
4. Przyszłe podwójne licencjonowanie: prawa wszystkich autorów i osobne spełnienie warunków Qt.
5. Prawa do treści tworzonych z pomocą AI. Część dokumentów powstała z udziałem Claude Code i Codexa, a CC-BY działa tylko tam, gdzie istnieją prawa autorskie.
6. Przeniesienie praw, gdy powstanie organizacja TuxonLabs. Do tego czasu właścicielem jest osoba fizyczna.

### 9.4 Decyzje architektoniczne dla M55

- Podział na `.so`, wtyczkę i moduły QML; miejsce stylu QQC2.
- Osadzanie QML w `.so` czy pliki na dysku.
- Zakres obietnicy zgodności API i ABI.
- Miejsce i licencja kodu wygenerowanego z tokenów.
- Sposób trzymania tekstu GPL w `LICENSES/`. Tekst LGPL z listy SPDX zawiera już GPL; FAQ REUSE proponuje osobny plik i oznaczenie jednego pliku `LGPL-3.0-or-later OR GPL-3.0-or-later`, co byłoby odstępstwem od macierzy i wymaga zgody PO.

## 10. Problemy, ograniczenia i dokumenty wewnętrzne

1. Zmiany opublikowano 2026-12-30 (§13).
2. Teksty LGPL i GPL są obowiązkowym wymaganiem M55, nie warunkiem odbioru PO-2.
3. Usunięty audyt nadal jest w publicznej historii Git. Usunięcie go stamtąd wymagałoby przepisania historii, czego nie zatwierdzono.

### P-05: dokumenty wewnętrzne

W katalogu roboczym leżało osiem wewnętrznych dokumentów, które nigdy nie były w Git. Decyzją PO z 2026-12-30 zostały zabezpieczone kopią i wyniesione poza to repozytorium. Zgodność sum SHA256 sprawdzono przed usunięciem egzemplarzy źródłowych. Pliki nie istnieją już w katalogu roboczym ani w historii Git, więc `git add` nie może ich opublikować.

Kilka śledzonych dokumentów historycznych wymienia te pliki z nazwy. Treści nie ujawniają i nie były zmieniane.

## 11. Kryteria odbioru

| ID | Status | Uwagi |
|---|---|---|
| AC-01 teksty licencji (treść według P-02) | **PASS** | MIT i CC-BY-4.0, wszystkie używane |
| AC-02 tokeny MIT | **PASS** | |
| AC-03 biblioteka LGPL | **N/A** | biblioteki nie ma; reguła: [polityka, §1 i §3](LICENSING-POLICY.md#3-oznaczanie-nowych-plików) |
| AC-04 dokumentacja CC-BY-4.0 | **PASS** | |
| AC-05 przykłady i dema MIT | **N/A** | osobnych plików nie ma; reguła w polityce, §1–§3 |
| AC-06 materiały zewnętrzne | **PASS** | brak takich plików i cudzych not |
| AC-07 SPDX i REUSE | **PASS** | `reuse lint` 6.3.0 |
| AC-08 polityka | **PASS** | |
| AC-09 brak regresji | **PASS** | §8 |
| AC-10 analiza LGPL | **PASS** | §9 |
| AC-11 raport | **PASS** | |
| AC-12 bez M55 | **PASS** | |

Kryteriów FAIL i NOT EXECUTED nie ma.

## 12. Werdykt

**READY.** Wszystkie wykonalne kryteria są spełnione, oficjalne narzędzie potwierdza zgodność z REUSE 3.3, a tokeny i specyfikacje są nietknięte.

## 13. Zamknięcie

**PO-2: CLOSED / ACCEPTED**, 2026-12-30, decyzja Project Ownera D-23.

- Niezależny audyt Codexa z 2026-12-30: READY WITH CONDITIONS, przyjęty przez PO (D-19). W TuxonUI jedynym warunkiem była publikacja zmian.
- Publikacja: commit `e6940f5` na gałęzi `main`; stan zdalny zgodny z lokalnym.
- Tuż przed publikacją: `reuse lint` 30 z 30, walidator tokenów 13 PASS i 0 FAIL, testy 52 z 52.
- Kryteria z §11 są spełnione; AC-03 i AC-05 pozostają N/A do M55.
- Audytu z M54 Task 1 nie ma w opublikowanym drzewie. Jego wcześniejsza wersja pozostaje w historii Git, której nie przepisywano.
- Dokumenty wewnętrzne (§10, P-05) pozostają poza repozytorium.

Następny etap, M55, jest zatwierdzony (D-25) i gotowy do rozpoczęcia na podstawie osobnego zadania. Pierwszy plik biblioteki musi wejść razem z tekstami LGPL i GPL.
