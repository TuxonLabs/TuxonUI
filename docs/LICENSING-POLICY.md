# Polityka licencyjna TuxonUI

Data: 2026-12-30. Podstawa: decyzja Project Ownera **PO-2** (CLOSED / ACCEPTED).

Dokument opisuje zasady projektu. Nie jest poradą prawną, a w razie rozbieżności obowiązuje tekst licencji.

## 1. Macierz licencji

| Materiał | Licencja (SPDX) | Stan |
|---|---|---|
| Tokeny JSON | `MIT` | w repozytorium |
| Dokumentacja i specyfikacje | `CC-BY-4.0` | w repozytorium |
| Narzędzia i konfiguracja repozytorium (walidator, jego testy, `.gitignore`) | `MIT` | w repozytorium; uzupełnienie PO z 2026-12-30 |
| Przykłady kodu | `MIT` | na razie tylko w dokumentach (§2) |
| Aplikacje demonstracyjne | `MIT` | jeszcze nie istnieją |
| Biblioteka komponentów QML | `LGPL-3.0-or-later` | jeszcze nie istnieje (M55) |
| Kod C++ biblioteki | `LGPL-3.0-or-later` | jeszcze nie istnieje (M55) |
| Styl Qt Quick Controls 2 | `LGPL-3.0-or-later` | jeszcze nie istnieje (M55) |

**Właściciel praw** do własnych materiałów: **Michał Mazur (TuxonLabs)**. TuxonLabs jest marką i planowaną nazwą przyszłej organizacji, a dziś nie jest odrębnym podmiotem prawnym. Oznaczenie nie obejmuje materiałów zewnętrznych.

## 2. Dlaczego licencje są rozdzielone

- **Tokeny i przykłady** mają trafiać do cudzego kodu. MIT pozwala na to przy zachowaniu noty i tekstu licencji.
- **Biblioteka** jest wspólna. LGPL sprawia, że rozpowszechniane zmiany w niej samej pozostają otwarte, a aplikacje mogą mieć własną licencję.
- **Dokumentacja** nie jest programem. CC-BY-4.0 pozwala ją kopiować i zmieniać z podaniem autorstwa.

**Przykłady kodu w dokumentach:**

- Dokument jako całość jest na `CC-BY-4.0`.
- Własne przykłady kodu, konfiguracji i poleceń są dostępne **także** na `MIT`, o ile nie wskazano inaczej.
- Materiały innych podmiotów zachowują oryginalne licencje.
- Przytoczony fragment właściwej implementacji biblioteki pozostaje na LGPL i nie dostaje automatycznie MIT. Przykład użycia biblioteki to co innego niż kod jej implementacji.

Zatwierdzonych specyfikacji nie zmienia się tylko po to, żeby dodać znaczniki SPDX-Snippet.

Kod wygenerowany z tokenów i włączony do biblioteki podlega zasadom biblioteki; same tokeny pozostają na MIT.

## 3. Oznaczanie nowych plików

Stosujemy [REUSE 3.3](https://reuse.software/spec-3.3/). Każdy plik ma właściciela praw i licencję.

1. **Domyślnie nagłówek w pliku.** Dla QML i C++ biblioteki:

<!-- REUSE-IgnoreStart -->
```
// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
```

   Przykłady, dema i narzędzia mają `MIT`. W Pythonie, CMake i powłoce komentarz zaczyna się od `#`.
<!-- REUSE-IgnoreEnd -->

2. **Bez nagłówka** są pliki, które nie mogą mieć komentarzy (JSON), oraz dokumenty Markdown. Opisuje je [`REUSE.toml`](../REUSE.toml). Dla pojedynczego pliku binarnego można użyć `nazwa.rozszerzenie.license`.
3. **Rok** to rok powstania pliku. Nie wpisuje się nieznanych dat ani autorów.
4. **Nowy typ pliku** wymaga nowej, wąskiej reguły. Reguły dla całego repozytorium celowo nie ma, żeby nie objęła cudzych materiałów.
5. **Pierwszy plik biblioteki (M55)** musi wejść razem z `LICENSES/LGPL-3.0-or-later.txt` i tekstem GPL 3.0, bez którego LGPL jest niepełna. Teraz ich nie ma, bo REUSE zabrania trzymać w `LICENSES/` licencji, których nie używa żaden plik (decyzja PO z 2026-12-30). FAQ REUSE opisuje, jak uniknąć zgłoszenia nieużywanej GPL; wybór rozwiązania należy do PO.
6. **Cytowane noty** o prawach autorskich trzeba osłonić znacznikami `REUSE-IgnoreStart` i `REUSE-IgnoreEnd` albo regułą `override`. Inaczej narzędzia uznają je za noty tego pliku.

## 4. Materiały zewnętrzne

Dotyczy kodu, fontów, ikon, grafik, dźwięków i dłuższych cytatów.

1. Przed dodaniem ustal źródło, autora, licencję i jej zgodność z miejscem użycia.
2. Zachowaj oryginalną licencję, noty i autorstwo. Nie oznaczaj takich plików jako własnych.
3. Dodaj tekst licencji do `LICENSES/` i osobne oznaczenie pliku. Zmiany w cudzym pliku opisz.
4. Przy nieznanym pochodzeniu lub licencji materiału się nie dodaje.
5. **Materiały wygenerowane przez AI** oznacz jako takie i przedstaw PO przed dodaniem, bo prawa do nich mogą być niepewne.

## 5. Korzystanie z TuxonUI w aplikacjach

| Co wykorzystujesz | Aplikacja otwarta | Aplikacja zamknięta lub komercyjna |
|---|---|---|
| Tokeny, przykłady | tak; zachowaj notę i tekst MIT | tak, tak samo |
| Biblioteka | tak | tak, na warunkach LGPL |
| Dokumentacja | tak; podaj autora, licencję i zmiany | tak, tak samo |

- **LGPL nie wymaga automatycznie otwierania kodu aplikacji,** która korzysta z biblioteki.
- **Dystrybucja wiąże się jednak z obowiązkami.** Najważniejsze: informacja o użyciu biblioteki, teksty LGPL i GPL, dostęp do źródeł rozpowszechnianej biblioteki oraz możliwość użycia przez odbiorcę jej zmienionej wersji. Warunki aplikacji nie mogą zakazywać modyfikowania biblioteki ani inżynierii wstecznej potrzebnej do debugowania tych zmian.
- Samo używanie, bez przekazywania kopii innym, tych obowiązków nie rodzi.
- Qt ma własne licencje, które trzeba spełnić niezależnie.

Skutki techniczne dla M55: [raport PO-2, §9](PO-2-IMPLEMENTATION-REPORT.md#9-konsekwencje-lgpl-dla-m55).

## 6. Podwójne licencjonowanie

PO dopuszcza w przyszłości udostępnianie biblioteki także na odrębnej licencji komercyjnej. **Taka licencja dziś nie istnieje i nie jest oferowana.** Jedyną zatwierdzoną licencją biblioteki jest `LGPL-3.0-or-later`.

## 7. Kontrybucje zewnętrzne

CLA (Contributor License Agreement) powstanie przed przyjęciem pierwszej zewnętrznej kontrybucji. **Do tego czasu zewnętrzny kod nie jest przyjmowany**; zgłoszenia błędów i propozycje funkcji są mile widziane. Bez odpowiednich praw od autorów podwójne licencjonowanie mogłoby być niemożliwe.

## 8. Marka

Licencje kodu, tokenów i dokumentacji **nie dają automatycznie praw** do nazwy Tuxon, znaków i logotypów. Zasady ich używania określi osobna polityka, której jeszcze nie ma.

## 9. Dokumentacja wewnętrzna

Licencja dotyczy tego, co jest publikowane. **Nie oznacza obowiązku publikowania** dokumentów wewnętrznych. Reguła w `REUSE.toml` opisuje licencję pliku, ale nie jest zgodą na jego publikację.

## 10. Przypadki niejednoznaczne

O licencji rozstrzyga wyłącznie Project Owner. Dotyczy to materiału spoza macierzy, niejasnego pochodzenia, konfliktu licencji i każdego odstępstwa. Do czasu decyzji pliku się nie dodaje albo zostawia bez oznaczenia i zgłasza. Decyzje dopisuje się poniżej.

| Data | Decyzja PO |
|---|---|
| 2026-12-30 | PO-2: macierz z §1, z wyjątkiem wiersza o narzędziach |
| 2026-12-30 | narzędzia i konfiguracja repozytorium: `MIT` |
| 2026-12-30 | teksty LGPL i GPL dodać dopiero w M55 |
| 2026-12-30 | obraz koncepcyjny Launchera, wygenerowany przez AI: usunąć |
| 2026-12-30 | audyt zewnętrznej biblioteki z M54 Task 1: usunąć; był tylko rozpoznaniem i niczego z niej nie przejęto |
| 2026-12-30 | P-02: w repozytorium muszą być teksty licencji używanych przez istniejące pliki; teksty dla przyszłych komponentów dochodzą z ich implementacją (LGPL i GPL obowiązkowo w M55) |
| 2026-12-30 | P-03: przykłady kodu w dokumentach według zasady z §2; **formalnie zatwierdzone** |
| 2026-12-30 | przyjmowanie zewnętrznego kodu wstrzymane do uregulowania praw (§7) |
| 2026-12-30 | P-04: właściciel praw to Michał Mazur (TuxonLabs) |
| 2026-12-30 | PO-2 zamknięte i przyjęte po niezależnym audycie i publikacji |

## 11. Oficjalne teksty

| Licencja | Źródło | Kopia |
|---|---|---|
| MIT | <https://spdx.org/licenses/MIT.html>, <https://opensource.org/license/mit> | [`LICENSES/MIT.txt`](../LICENSES/MIT.txt) |
| CC-BY-4.0 | <https://creativecommons.org/licenses/by/4.0/legalcode> | [`LICENSES/CC-BY-4.0.txt`](../LICENSES/CC-BY-4.0.txt) |
| LGPL-3.0-or-later | <https://www.gnu.org/licenses/lgpl-3.0.html> | od M55 |
| GPL-3.0 (podstawa LGPL) | <https://www.gnu.org/licenses/gpl-3.0.html> | od M55 |
