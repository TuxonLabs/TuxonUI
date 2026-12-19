# Launcher A — Centrum aplikacji: raport z opracowania specyfikacji

**Data:** 2026-12-19
**Zakres:** opis istniejącej koncepcji Tuxon Launcher, wariant A (App Center). Bez implementacji.
**Tryb:** READ-ONLY wobec istniejącej dokumentacji i kodu. Utworzono tylko dwa dokumenty wskazane w zleceniu. Nie wykonano commit ani push.
**Wynik:** [docs/design-language/components/LAUNCHER-APP-CENTER.md](../design-language/components/LAUNCHER-APP-CENTER.md)

> **Nota (2026-12-19):** raport opisuje stan specyfikacji w chwili opracowania. Później Project Owner zatwierdził decyzje `D-LA-01`…`D-LA-03`: położenie po lewej stronie ekranu, domyślna szerokość 25% ekranu i proporcje kolumn 22% / 55% / 23%. `LA-Q03` ma status RESOLVED. Ustalenia 1 i 3 (§3) oraz pozycja `LA-Q03` w §4 są przez to nieaktualne. Szczegóły: [LAUNCHER-APP-CENTER-UPDATE-REPORT.md](LAUNCHER-APP-CENTER-UPDATE-REPORT.md).

## 1. Zakres wykonanej analizy

Przeanalizowano planszę koncepcyjną wariantu A w obszarach wymaganych przez zlecenie (§4.1–§4.6, §6):

- układ i kompozycja: trzy kolumny, orientacyjne proporcje, położenie, relacja z dolnym panelem;
- lewa kolumna: slot logo, nawigacja, stan aktywny, profil i zasilanie;
- główny obszar: wyszukiwarka, Ulubione, Ostatnio używane, kafle, ikony, podpisy, odstępy;
- prawa kolumna: karta powitalna, grafika, Szybkie działania;
- język wizualny: powierzchnie, Soft Glass w modelu Adaptive Glass, promienie, głębia, obrysy, cienie, typografia, ikonografia, relacje kolorystyczne (tylko jako kandydaci tokenów Color System 1.0);
- motywy Light/Dark;
- relacja z TuxonUI i TDE: komponenty wspólne, komponenty Launchera, elementy TDE, dane dynamiczne.

Każde ustalenie oznaczono jako CONFIRMED, INFERRED albo OPEN.

**Korekta zlecenia dotycząca logo** została zastosowana. Znak na planszy (i ikona Start na panelu) nie był analizowany jako wzorzec. Dokument opisuje tylko slot logo: stałe miejsce w układzie, zawartość wymienna bez przebudowy Launchera.

Poza zakresem: warianty B, C i D, panel (poza relacją z Launcherem), implementacja, API, nowe plansze.

## 2. Wykorzystane materiały

| Materiał | Użycie |
|---|---|
| `Nowoczesny launcher Tuxon na tle górskiego zachodu słońca.png` (katalog główny repozytorium, 1536×1024 px, nieśledzony) | jedyna plansza wariantu A; analiza całości i powiększonych fragmentów (lewa kolumna, prawa kolumna, Ostatnio używane, panel) |
| [Color System 1.0](../design-language/color/COLOR-SYSTEM.md), [COLOR-TOKENS.md](../design-language/color/COLOR-TOKENS.md), [tokeny JSON](../design-language/color/tokens/tuxon-color-tokens-1.0.json) | nazwy tokenów (bez nowych wartości), decyzje D-3…D-23 |
| [ADAPTIVE-GLASS.md](../design-language/color/ADAPTIVE-GLASS.md) | kontrakt Opaque / Tinted / Full Glass, resolver, reduced transparency |
| [COLOR-ACCESSIBILITY.md](../design-language/color/COLOR-ACCESSIBILITY.md) | R-06, R-07 (tekst na glass), R-08 (stan selected) |
| [VISUAL-BASELINE.md](../design-language/VISUAL-BASELINE.md), [VISUAL-SURFACES.md](../design-language/VISUAL-SURFACES.md) (propozycje) | role powierzchni, model głębi, opis Launchera §6.3, VB-TBD-03/04/05/09 |

**Ograniczenie materiału:** dostarczono jedną planszę w jednym motywie (jasny Launcher). Brak planszy Dark, stanów interakcji i wariantu bez szkła. Opisy Light/Dark opierają się na zasadach Color System, a nie na materiale wizualnym.

## 3. Najważniejsze ustalenia

1. **Struktura potwierdzona.** Jedna powierzchnia, trzy kolumny: nawigacja (≈ 22%), treść (≈ 55%), powitanie i działania (≈ 23%). Proporcje zmierzono na rastrze; są orientacyjne.
2. **Wstępna lista elementów ze zlecenia zgadza się z planszą.** Dodatkowo zidentyfikowano: plakietki skrótów („Ctrl + Space”, „Super + L”), łącze „Pokaż wszystkie”, pinezkę i czas względny w Ostatnio używanych, szewron przy „Ustawienia systemu”, czerwone wyróżnienie „Wyłącz komputer”.
3. **Launcher jest na planszy wyśrodkowany**, nie zakotwiczony przy przycisku Start. Dotyczy to otwartej kwestii `VB-TBD-04`.
4. **Widok domowy:** przy aktywnym „Wszystkie aplikacje” środkowa kolumna pokazuje Ulubione (siatka 5×2) i Ostatnio używane (3 wiersze), a nie pełną listę aplikacji.
5. **Materiał ≈ Full Glass.** Fioletowe zabarwienie najpewniej pochodzi z tapety. Zgodnie z D-17 wariantem referencyjnym pozostaje Opaque Surface, którego plansza nie pokazuje (`TBD-G01`).
6. **Rozbieżności z propozycją Visual Surfaces:** kafle i wiersze wyglądają na półprzezroczyste (VS: raised nieprzezroczyste), pole wyszukiwania wygląda na wypukłe (VS i VB: inset), środkowa kolumna to dodatkowa powierzchnia pośrednia. Cienie są głównym środkiem głębi, a tokeny cieni nie istnieją.
7. **Duplikaty funkcji:** zasilanie (lewa i prawa kolumna), ustawienia (Ulubione i Szybkie działania), akcje sesji (Launcher i Quick Settings, `VB-TBD-09`).
8. **Wariant A różni się od opisu Launchera w Visual Baseline §6.3** (wyszukiwanie + siatka + opcjonalna strefa dolna). Dokument nie zmienia VB; relację zgłoszono jako `LA-Q32`.
9. **Artefakty planszy** nie zostały potraktowane jako decyzje: literówka „Szybkie dizałania”, lekko ucięty kafel, niespójne tło ikony i rozmiar tekstu w Ostatnio używanych.
10. **Podział TuxonUI / TDE** zgodny z D-16. Kandydaci na wspólne komponenty `Tuxon*`: pole wyszukiwania, plakietka skrótu, pozycja nawigacji, kafel, wiersz listy, wiersz działania, przycisk z ikoną, awatar, nagłówek sekcji, powierzchnia glass. Umiejscowienie, skróty globalne, uruchamianie i akcje sesji należą do TDE. Aplikacje, kategorie, ulubione, historia, użytkownik i wyniki wyszukiwania to dane dynamiczne.

## 4. Kwestie nierozstrzygnięte

32 pytania `LA-Q01`…`LA-Q32` ([LAUNCHER-APP-CENTER.md §9](../design-language/components/LAUNCHER-APP-CENTER.md#9-pytania-wymagające-decyzji-project-ownera)). Najważniejsze przed specyfikacją komponentu:

| ID | Kwestia |
|---|---|
| `LA-Q30` | plansza Dark wariantu A |
| `LA-Q03` | położenie: wyśrodkowanie kontra zakotwiczenie przy Start (`VB-TBD-04`) |
| `LA-Q09` | treść środkowej kolumny dla każdej pozycji nawigacji |
| `LA-Q12`, `LA-Q13` | zachowanie wyszukiwania; znaczenie „Ctrl + Space” |
| `LA-Q11`, `LA-Q24` | duplikaty zasilania, ustawień i akcji sesji (`VB-TBD-09`) |
| `LA-Q26`, `LA-Q27`, `LA-Q28` | rozbieżności z Visual Surfaces; rola cieni (`VB-TBD-05`) |
| `LA-Q32` | relacja wariantu A z Visual Baseline §6.3 |

Powiązane otwarte kwestie istniejących dokumentów (bez zmian): `TBD-G01`, `TBD-G04`, `TBD-G05`, `TBD-G06`, `TBD-C05`, `VB-TBD-03`, `VB-TBD-04`, `VB-TBD-05`, `VB-TBD-07`, `VB-TBD-09`.

## 5. Utworzone pliki

| Plik | Operacja |
|---|---|
| `docs/design-language/components/LAUNCHER-APP-CENTER.md` | utworzony (wraz z nowym katalogiem `components/`) |
| `docs/audits/LAUNCHER-APP-CENTER-SPECIFICATION-REPORT.md` | utworzony (ten raport) |
| `docs/README.md` | zmieniony na osobne polecenie Project Ownera (2026-12-19): status obszaru `design-language/`, wpis `design-language/components/` i wpis tego raportu w sekcji Audits |

Nie zmieniono żadnego innego pliku.

## 6. Wyniki walidacji dokumentacji

| Kontrola | Metoda | Wynik |
|---|---|---|
| Odnośniki względne i kotwice w obu nowych dokumentach | skrypt pomocniczy poza repozytorium (rozwiązanie ścieżek, kotwice nagłówków w stylu GitHub) | PASS — wszystkie odnośniki i kotwice istnieją |
| Brak nowych wartości kolorów | wyszukanie wzorca `#RRGGBB` / `#AARRGGBB` | PASS — nowe dokumenty nie zawierają wartości HEX |
| Nazwy tokenów | porównanie każdej nazwy tokenu z drzewem `tuxon-color-tokens-1.0.json` | PASS — wszystkie użyte tokeny istnieją; nie wprowadzono nowych |
| Identyfikatory TBD | każdy `TBD-*` / `VB-TBD-*` musi występować w istniejącej dokumentacji | PASS — brak nowych identyfikatorów spoza `LA-Q` |
| Spójność pytań | `LA-Q01`…`LA-Q32` zdefiniowane w §9 i używane w tekście | PASS — 32 identyfikatory |
| Schemat ASCII | jednakowa szerokość linii | PASS |
| Color System 1.0 bez zmian | `docs/design-language/color/tools/validate_color_tokens.py` | PASS — `SUMMARY: PASS=13 WARNING=0 FAIL=0` |
| Visual Baseline 1.0 bez zmian | brak edycji plików `VISUAL-*.md` | PASS |

Walidacja nie obejmuje zgodności z WCAG: plansza jest rastrowa i koncepcyjna, a kontrast w renderowanym UI należy do `TBD-V01`.
