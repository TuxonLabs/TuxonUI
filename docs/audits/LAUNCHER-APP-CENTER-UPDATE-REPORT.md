# Launcher A — Centrum aplikacji: raport z aktualizacji (położenie i szerokość)

**Data:** 2026-12-19
**Zakres:** wprowadzenie decyzji Project Ownera dotyczących położenia i szerokości Launchera do [LAUNCHER-APP-CENTER.md](../design-language/components/LAUNCHER-APP-CENTER.md). Tylko dokumentacja.
**Tryb:** aktualizacja zatwierdzonej koncepcji, bez ponownego projektowania. Nie wykonano commit ani push. Zmiany pozostawiono do niezależnego audytu Codexa.
**Poprzedni raport:** [LAUNCHER-APP-CENTER-SPECIFICATION-REPORT.md](LAUNCHER-APP-CENTER-SPECIFICATION-REPORT.md)

> **Nota (2026-12-19, po audycie Codexa):** w §3, §5 i §6 skorygowano sformułowania przedstawiające czytelność i „strukturę trzech kolumn” jako wymaganie decyzji `D-LA-02` (finding F-02). Czytelność jest kwestią otwartą `LA-Q39`. Szczegóły: [LAUNCHER-APP-CENTER-CODEX-FINDINGS-REMEDIATION-REPORT.md](LAUNCHER-APP-CENTER-CODEX-FINDINGS-REMEDIATION-REPORT.md).

## 1. Źródła przeczytane przed zmianami

| Źródło | Zakres |
|---|---|
| `docs/design-language/components/LAUNCHER-APP-CENTER.md` | całość |
| `docs/audits/LAUNCHER-APP-CENTER-SPECIFICATION-REPORT.md` | całość |
| `Nowoczesny launcher Tuxon na tle górskiego zachodu słońca.png` | ponowny przegląd planszy (układ wewnętrzny, położenie, panel) |
| `docs/README.md` | odwołania do Launchera (status obszaru, wpis `components/`, wpis raportu) |

## 2. Zmienione pliki

| Plik | Operacja | Zakres |
|---|---|---|
| `docs/design-language/components/LAUNCHER-APP-CENTER.md` | zmieniony | decyzje `D-LA-01`…`D-LA-03`, `LA-Q03` → RESOLVED, nowe pytania `LA-Q33`…`LA-Q39` (szczegóły §3) |
| `docs/audits/LAUNCHER-APP-CENTER-SPECIFICATION-REPORT.md` | zmieniony (tylko nota) | nota na początku: raport opisuje stan sprzed decyzji; wskazanie nieaktualnych ustaleń i odnośnik do tego raportu. Treść raportu nie została przepisana, bo jest zapisem historycznym |
| `docs/README.md` | zmieniony | wpis `design-language/components/` uzupełniony o decyzje `D-LA-01`…`D-LA-03`; nowy wpis tego raportu w sekcji Audits |
| `docs/audits/LAUNCHER-APP-CENTER-UPDATE-REPORT.md` | utworzony | ten raport |

## 3. Wprowadzone zmiany w specyfikacji

| Miejsce | Zmiana |
|---|---|
| nagłówek | status: opis koncepcji z zatwierdzonymi decyzjami `D-LA-01`…`D-LA-03`; data aktualizacji; odnośnik do tego raportu |
| Konwencje | `[C] CONFIRMED` obejmuje decyzje `D-LA-xx`; nowy status RESOLVED; nowa zasada 2: plansza jest wzorcem wyglądu i układu wewnętrznego, a w zakresie położenia i szerokości obowiązują decyzje. Wartości procentowe są wymaganiami tylko wtedy, gdy wynikają z decyzji |
| §1 | „jedna duża powierzchnia” → „jedna powierzchnia”; „Szeroka organizacja informacji” → „Wielostrefowa organizacja informacji”. Usunięto określenia sugerujące rozmiar, który przeczyłby szerokości 25% |
| §2.1 | nowy schemat położenia na ekranie: Launcher po lewej, odstęp `m` od lewej krawędzi i odstęp od panelu (wartości TBD), szerokość 25%, kolumny 22/55/23. Schemat układu wewnętrznego bez zmian treści; usunięto z niego panel na pełną szerokość, który mógł sugerować położenie |
| §2.2 | proporcje 22/55/23: z [I] (pomiar orientacyjny) na [C] `D-LA-03`; szerokość z planszy (≈ 87%) oznaczona jako niebędąca wymaganiem; nowe ustalenie o rozbieżności szerokości (`LA-Q39`) |
| §2.3 | wiersz „Launcher jest wyśrodkowany” zastąpiony położeniem z `D-LA-01`. Zachowano zgodne z decyzją obserwacje planszy (odstęp od panelu, brak łącznika z przyciskiem Start). Wiersz `LA-Q03` zastąpiony informacją o rozstrzygnięciu; `VB-TBD-04` w Visual Baseline pozostaje bez zmian |
| §2.4 (nowy) | Szerokość: 25% domyślnie, zmiana przez użytkownika, stałe proporcje kolumn; otwarte: zakres, min/max px, sposób zmiany, wiele monitorów, czytelność i dopasowanie zawartości (`LA-Q39`) |
| §2.5 (nowy) | tabela parametrów TBD z propozycjami oznaczonymi jako niezatwierdzone |
| §2.6 (nowy) | rejestr decyzji `D-LA-01`…`D-LA-03` (treść, data, źródło, rozstrzygane pytanie) |
| §7.2–§7.4 | układ trzech kolumn z podziałem `D-LA-03`; umiejscowienie wg `D-LA-01` realizowane przez TDE; zastosowanie szerokości (`D-LA-02`) i preferencja szerokości jako dane (`LA-Q37`) |
| §8 | wiersze 2–4 zaktualizowane; nowe wiersze 31–33 |
| §9 | nowa kolumna „Status”; `LA-Q01` częściowo rozstrzygnięte; `LA-Q02` uzupełnione o pytanie, czy układ trzech kolumn (`D-LA-03`) obowiązuje też na małych i pionowych ekranach; `LA-Q03` RESOLVED; nowe `LA-Q33`…`LA-Q39`; nowa §9.1 „Historia decyzji” |
| §10 | nowy wiersz „Położenie i szerokość”; responsywność wskazuje `LA-Q02`, `LA-Q39`; podsumowanie bez `LA-Q03` |

Nie zmieniono opisu zawartości, hierarchii ani charakteru wizualnego kolumn (§3–§6), ani zasady slotu logo.

## 4. Rozstrzygnięcie LA-Q03

| | |
|---|---|
| Pytanie | `LA-Q03` — położenie Launchera na ekranie |
| Status | **RESOLVED** (2026-12-19) |
| Decyzja | `D-LA-01`: Launcher po lewej stronie ekranu, z wyraźnym odstępem od lewej krawędzi ekranu i od dolnego panelu; nie wyśrodkowany względem ekranu ani panelu; nie przyklejony do krawędzi ani panelu; wartości odstępów nieustalone |
| Historia | pytanie zachowano w §9 ze statusem i treścią rozstrzygnięcia; wpis w §9.1. Identyfikatory pozostałych pytań bez zmian; nowe pytania numerowane od `LA-Q33` |

Pozostałe wzmianki o wyśrodkowaniu w specyfikacji to wyłącznie zaprzeczenia w treści `D-LA-01` oraz opisy wyśrodkowania etykiet i ikon w kaflach (§3.2, §5.4), które nie dotyczą położenia Launchera.

## 5. Parametry nadal otwarte

| ID | Parametr | Uwagi |
|---|---|---|
| `LA-Q33` | zakres zmiany szerokości | propozycja 20–40% — **niezatwierdzona** |
| `LA-Q34` | wysokość i położenie górnej krawędzi | propozycja 75% — **niezatwierdzona**; na planszy ≈ 72% (pomiar) |
| `LA-Q35` | min. i maks. szerokość w pikselach | brak propozycji |
| `LA-Q36` | odstępy od lewej krawędzi i od panelu; wyrównanie z panelem lub przyciskiem Start | brak propozycji |
| `LA-Q37` | definicja „szerokości ekranu” przy wielu monitorach i skalowaniu; zapamiętywanie szerokości; właściciel zapisu | brak propozycji |
| `LA-Q38` | sposób zmiany szerokości przez użytkownika | plansza nie pokazuje elementu zmiany rozmiaru |
| `LA-Q39` | czytelność zawartości przy szerokości domyślnej | patrz §6 |
| `LA-Q01` | rozmiar Launchera | częściowo rozstrzygnięte (`D-LA-02`); reszta w `LA-Q33`…`LA-Q35` |
| `LA-Q02` | małe i pionowe ekrany | czy układ trzech kolumn (`D-LA-03`) obowiązuje także na tych ekranach |

Pozostałe pytania (`LA-Q04`…`LA-Q32`) bez zmian.

## 6. Niejednoznaczność wymagająca uwagi Project Ownera

**Szerokość domyślna a zawartość planszy (`LA-Q39`).** Plansza obejmuje cały ekran razem z panelem. Launcher zajmuje na niej ≈ 87% szerokości. `D-LA-02` ustala domyślnie 25%, czyli około 3,5 raza mniej. Przy stałych proporcjach `D-LA-03` dla przykładowego ekranu o szerokości 1920 px logicznych daje to Launcher ≈ 480 px: lewa kolumna ≈ 106 px, środkowa ≈ 264 px, prawa ≈ 110 px (obliczenie ilustracyjne, nie wymaganie). Układ z planszy (siatka 5 kolumn kafli, etykiety „Wszystkie aplikacje” i „Programowanie”, wiersz „Blokada ekranu” z plakietką „Super + L”) nie był projektowany dla takich szerokości. Decyzje `D-LA-01`…`D-LA-03` nie zawierają wymagania dotyczącego czytelności. Czy zawartość pozostaje czytelna i czy któreś elementy mają się dopasować, jest kwestią otwartą. Specyfikacja tego nie rozstrzyga; kwestia jest zapisana jako `LA-Q39`.

## 7. Wyniki kontroli spójności

| Kontrola | Metoda | Wynik |
|---|---|---|
| Odniesienia do wyśrodkowania | wyszukanie `środk`, `centr`, `wyśrodk` w specyfikacji | PASS — brak stwierdzeń o wyśrodkowaniu Launchera poza zaprzeczeniami w `D-LA-01` |
| Położenie, szerokość i proporcje | przegląd §2.1–§2.6, §7, §8, §9, §10 | PASS — wszystkie miejsca podają: po lewej, 25% domyślnie, 22/55/23; wysokość i wartości odstępów oznaczone jako TBD. Rozbieżność z treścią planszy zgłoszona jako `LA-Q39`, a nie ukryta |
| Wartości niezatwierdzone | wyszukanie `20–40`, `75%` | PASS — występują tylko w §2.4, §2.5 i §9 z oznaczeniem „niezatwierdzona” / OPEN |
| Identyfikatory pytań | `LA-Q01`…`LA-Q39` w §9 i w tekście | PASS — 39 identyfikatorów, każdy zdefiniowany w §9; tabela §9 ma jednakową liczbę kolumn w każdym wierszu |
| Identyfikatory decyzji | `D-LA-01`…`D-LA-03` | PASS — zdefiniowane w §2.6, używane spójnie |
| Odnośniki i kotwice | skrypt pomocniczy poza repozytorium (ścieżki, kotwice nagłówków w stylu GitHub) dla specyfikacji, obu raportów i `docs/README.md` | PASS |
| Wartości kolorów i tokeny | brak HEX; nazwy tokenów zgodne z `tuxon-color-tokens-1.0.json` | PASS |
| Schematy ASCII | jednakowa szerokość linii | PASS |
| Color System 1.0 | `validate_color_tokens.py`; brak zmian w `docs/design-language/color/` (git diff) | PASS — `SUMMARY: PASS=13 WARNING=0 FAIL=0` |

## 8. Potwierdzenie zakresu

- **Implementacja:** nie zmieniono QML, C++ ani innych elementów implementacji. Repozytorium nie zawiera plików `.qml`, `.cpp` ani `.h`. Kod TDE nie był dotykany.
- **Color System 1.0:** bez zmian. Pliki w `docs/design-language/color/` mają datę modyfikacji 2026-12-18 i nie mają zmian w git; walidator PASS.
- **Visual Baseline 1.0:** bez zmian. `VISUAL-BASELINE.md`, `VISUAL-SURFACES.md` i `VISUAL-REFERENCE-MAPPING.md` mają datę modyfikacji 2026-12-18 (pliki nieśledzone przez git, więc sprawdzone datą modyfikacji). `VB-TBD-04` pozostaje tam otwarty.
- **Warianty B/C/D:** nie były przedmiotem zmian.
- **Nowe decyzje projektowe:** żadnych poza `D-LA-01`…`D-LA-03` przekazanymi przez Project Ownera. Niejednoznaczności zapisano jako pytania otwarte.
