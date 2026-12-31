# Tuxon Launcher — wariant A: Centrum aplikacji (App Center)

**Obszar:** Tuxon Design Language (TDL) → komponenty powłoki → Launcher
**Status:** OPIS KONCEPCJI z zatwierdzonymi decyzjami położenia, rozmiaru i układu (`D-LA-01`…`D-LA-11`, §2.6). Wartości liczbowe `D-LA-02` (25%) i `D-LA-03` (22/55/23) zastąpiły 2026-12-21 decyzje `D-LA-04` i `D-LA-06`; historia w §2.6 i §9.1. Dokument opisuje istniejącą koncepcję projektową. Nie jest zatwierdzoną specyfikacją komponentu ani projektem implementacji.
**Data:** 2026-12-19 (aktualizacja: decyzje położenia i szerokości, 2026-12-19)
**Materiał źródłowy:** jedna plansza koncepcyjna, `Nowoczesny launcher Tuxon na tle górskiego zachodu słońca.png` (katalog główny repozytorium, 1536×1024 px, plik nieśledzony przez git)
**Dokumenty powiązane:** [Visual Baseline 1.0](../VISUAL-BASELINE.md) (propozycja), [Visual Surfaces 1.0](../VISUAL-SURFACES.md) (propozycja), [Color System 1.0](../color/COLOR-SYSTEM.md), [Color Tokens](../color/COLOR-TOKENS.md), [Adaptive Glass](../color/ADAPTIVE-GLASS.md), [Color Accessibility](../color/COLOR-ACCESSIBILITY.md)
**Raporty:** [LAUNCHER-APP-CENTER-SPECIFICATION-REPORT.md](../../audits/LAUNCHER-APP-CENTER-SPECIFICATION-REPORT.md) (opracowanie), [LAUNCHER-APP-CENTER-UPDATE-REPORT.md](../../audits/LAUNCHER-APP-CENTER-UPDATE-REPORT.md) (aktualizacja: położenie i szerokość)

## Konwencje dokumentu

Każde ustalenie ma jedną z klasyfikacji:

| Oznaczenie | Znaczenie |
|---|---|
| **[C] CONFIRMED** | jednoznacznie widoczne na planszy albo zatwierdzone: Color System 1.0 lub decyzja Project Ownera `D-LA-xx` (§2.6) |
| **[I] INFERRED** | uzasadniony wniosek z planszy, który nie jest na niej wprost pokazany |
| **[O] OPEN** | kwestia wymagająca decyzji Project Ownera. Identyfikatory `LA-Qxx` (§9) |
| **RESOLVED** | pytanie `LA-Qxx` rozstrzygnięte decyzją `D-LA-xx`; zostaje w §9 jako historia decyzji |

Zasady opisu:

1. Dokument opisuje to, co jest na planszy, oraz zatwierdzone decyzje `D-LA-xx`. Nie uzupełnia luk rozwiązaniami z Windows, macOS, GNOME ani KDE.
2. **Plansza a decyzje.** Plansza jest wzorcem wyglądu i układu wewnętrznego Launchera. W zakresie **położenia na ekranie, rozmiaru i proporcji kolumn** obowiązują decyzje z §2.6 (§2.3–§2.6), także tam, gdzie plansza pokazuje coś innego.
3. Nie podaje wymiarów w pikselach jako specyfikacji. Wartości procentowe są wymaganiami tylko wtedy, gdy wynikają z decyzji `D-LA-xx`. Pozostałe proporcje zmierzone na planszy mają charakter orientacyjny.
4. Nie wprowadza wartości HEX ani nowych tokenów. Gdy pojawia się nazwa tokenu z [Color System 1.0](../color/COLOR-TOKENS.md), jest to **kandydat** ([I]), a nie przypisanie.
5. **Logo:** znak widoczny na planszy jest tymczasowy. Dokument **nie analizuje** go jako wzorca i nie wyciąga z niego wniosków o docelowym znaku Tuxona. Opisuje wyłącznie **miejsce na logo** (§3.1). Ta zasada obejmuje też ikonę przycisku Start na panelu.

---

## 1. Cel i charakter koncepcji

**[C]** Wariant A to Launcher w formie **centrum aplikacji**: jedna powierzchnia, która łączy nawigację po kategoriach, wyszukiwanie, ulubione aplikacje, ostatnio używane elementy, kartę powitalną i działania sesji.

**[I]** Charakter koncepcji:

- **Punkt startowy, a nie sama lista aplikacji.** Domyślny widok pokazuje treści spersonalizowane (ulubione, ostatnio używane) zamiast pełnej listy aplikacji.
- **Wielostrefowa organizacja informacji.** Trzy kolumny o różnych zadaniach: nawigacja, treść, kontekst i działania systemowe.
- **Clean Modern + Soft Glass.** Jasne, spokojne płaszczyzny, duże zaokrąglenia, mało koloru poza ikonami aplikacji i pojedynczymi akcentami. Kierunek zgodny z zatwierdzonym D2 ([VISUAL-BASELINE.md §3](../VISUAL-BASELINE.md#3-zatwierdzony-kierunek-d2--clean-modern--soft-glass)).
- **Ton powitalny.** Karta „Witaj w Tuxonie” nadaje Launcherowi rolę „strony domowej” środowiska.

**[C]** Plansza przedstawia Launcher otwarty nad pulpitem z tapetą górską, z widocznym dolnym panelem Tuxona.

## 2. Ogólna struktura

### 2.1 Schematy

**Położenie na ekranie** (`D-LA-01`, `D-LA-04`…`D-LA-08`):

```
┌─────────────────────────────────── ekran ────────────────────────────────────┐
│                                                                              │
│   ┌───────────────────┐                                                      │
│   │ Launcher          │                                                      │
│<->│ 3 kolumny         │      pulpit / tapeta                                 │
│ m │ 12% │ 63% │ 25%   │                                                      │
│   │                   │                                                      │
│   └───────────────────┘                                                      │
│   |<--- 33% ekranu -->|  (domyślnie; użytkownik może zmienić)                │
│            ^                                                                 │
│            | odstęp od panelu 16 px                                          │
│            v                                                                 │
│ ┌──────────────────────────────────────────────────────────────────────────┐ │
│ │ [Start] | zadania …                      status | data i czas [dzwonek]  │ │
│ └──────────────────────────────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────────────────────────┘
```

`m` — odstęp od lewej krawędzi ekranu: 16 px (`D-LA-07`). Schemat pokazuje relacje, a nie skalę. Wysokość: domyślnie 65% obszaru roboczego, regulowana przez użytkownika; górna krawędź wynika z wysokości (`D-LA-08`).

**Układ wewnętrzny** (zgodny z planszą):

```
┌────────────────────────────────────────────────────────────────────────────────┐
│ ┌────────────┐ ┌──────────────────────────────────────┐ ┌────────────────────┐ │
│ │[slot logo] │ │ [lupa] Wyszukaj…        [Ctrl+Space] │ │ karta powitalna    │ │
│ │            │ │                                      │ │ (grafika, tytuł,   │ │
│ │[*] Wszyst. │ │ Ulubione           Pokaż wszystkie > │ │ podtytuł)          │ │
│ │[*] Ulubione│ │ [  ][  ][  ][  ][  ]                 │ │                    │ │
│ │kategorie   │ │ [  ][  ][  ][  ][  ]                 │ │ Szybkie działania  │ │
│ │(7 pozycji) │ │                                      │ │ [Ustawienia     >] │ │
│ │            │ │ Ostatnio używane                     │ │ [Blokada  Super+L] │ │
│ │            │ │ [ikona tytuł / czas       pinezka]   │ │ [Wyloguj się     ] │ │
│ │            │ │ [ikona tytuł / czas       pinezka]   │ │ [Wyłącz komputer ] │ │
│ │(o) user [P]│ │ [ikona tytuł / czas       pinezka]   │ │                    │ │
│ └────────────┘ └──────────────────────────────────────┘ └────────────────────┘ │
└────────────────────────────────────────────────────────────────────────────────┘
```

Schemat układu wewnętrznego nie jest w skali. Obowiązujące proporcje kolumn: 12% / 63% / 25% (`D-LA-06`; wcześniej 22% / 55% / 23%, `D-LA-03`). `[*]` — ikona, `[P]` — przycisk zasilania, `[  ]` — kafel aplikacji.

### 2.2 Kolumny i proporcje

| Ustalenie | Klasyfikacja |
|---|---|
| Launcher to jedna prostokątna powierzchnia z dużym promieniem narożników i jasnym obrysem. | [C] |
| Powierzchnia dzieli się na trzy kolumny: lewą (nawigacja), środkową (treść), prawą (powitanie i szybkie działania). | [C] |
| Środkowa kolumna jest wyraźnie najszersza. Lewa i prawa mają zbliżoną szerokość. | [C] |
| Podział szerokości Launchera na kolumny: **lewa 12%, środkowa 63%, prawa 25%**. Podział obowiązuje przy każdej szerokości Launchera (§2.4). | [C] — `D-LA-06` |
| Historia: pierwotnie zatwierdzono podział 22% / 55% / 23% z pomiaru planszy (`D-LA-03`, 2026-12-19), następnie 16% / 64% / 20% (iteracja 2 Launchera A w TDE, 2026-12-21). Oba zastąpiła `D-LA-06`. | [C] — historia |
| Na planszy Launcher zajmuje ≈ 87% szerokości i ≈ 72% wysokości obrazu. Plansza obejmuje cały ekran z panelem, ale nie wiadomo, jakiej rozdzielczości ekranu odpowiada. | [I] — pomiar na rastrze |
| Szerokość z planszy **nie jest wymaganiem**. Domyślna szerokość to 33% szerokości ekranu (`D-LA-04`, §2.4). | [C] — `D-LA-04` |
| Domyślna szerokość z `D-LA-04` jest około 2,6 raza mniejsza niż szerokość Launchera na planszy. Plansza nie pokazuje, czy zawartość (siatka 5 kolumn kafli, etykiety nawigacji, wiersze Szybkich działań, karta powitalna) pozostaje czytelna przy tej szerokości. | [I] / [O] `LA-Q39` |
| Środkowa kolumna wygląda jak osobna, wewnętrzna powierzchnia z własnym zaokrąglonym narożnikiem i delikatnie innym odcieniem. Lewa i prawa kolumna leżą bezpośrednio na powierzchni zewnętrznej. | [I] |
| Wysokość i granice zmiany szerokości ustalają `D-LA-05` i `D-LA-08`. Zachowanie na małych oraz pionowych ekranach nie wynika z planszy ani z decyzji. | [C] — `D-LA-05`, `D-LA-08`; [O] `LA-Q02` |

### 2.3 Położenie i relacja z dolnym panelem

| Ustalenie | Klasyfikacja |
|---|---|
| **Położenie:** Launcher znajduje się **po lewej stronie ekranu**. Zachowuje wyraźny odstęp od lewej krawędzi ekranu i odstęp od dolnego panelu Tuxona. Nie jest wyśrodkowany ani względem ekranu, ani względem panelu. Nie jest przyklejony do krawędzi ekranu ani do panelu. | [C] — `D-LA-01` (rozstrzyga `LA-Q03`) |
| Odstępy: **16 px** od lewej krawędzi obszaru roboczego i **16 px** od panelu. Launcher stoi nad panelem; nie jest wyśrodkowany w pionie (wyśrodkowanie Project Owner odrzucił 2026-12-21). | [C] — `D-LA-07` (rozstrzyga `LA-Q36` w zakresie wartości) |
| Plansza pokazuje Launcher unoszący się nad pulpitem, z wyraźnym odstępem od panelu. Ta cecha jest zgodna z `D-LA-01`. Położenie poziome widoczne na planszy nie jest wzorcem: obowiązuje `D-LA-01`. | [C] |
| Launcher nie ma wizualnego łącznika z przyciskiem Start (brak „dzióbka”) i nie dotyka panelu. Jest to zgodne z `D-LA-01`. | [C] |
| Relacja lewej krawędzi Launchera z lewą krawędzią panelu lub przycisku Start (wyrównanie czy niezależny odstęp). Panel na planszy także jest odsunięty od krawędzi ekranu. Decyzje ustalają same odstępy, nie regułę wyrównania. | [O] `LA-Q36` (część dotycząca wyrównania) |
| Przycisk Start na panelu (skrajnie lewy) ma wyróżnione tło. Odczytuję to jako stan „otwarty” Launchera. | [I] |
| Panel jest pływającym, zaokrąglonym paskiem odsuniętym od krawędzi ekranu. Ma ciemniejszy, granatowy materiał niż Launcher, a ikony statusu i tekst zegara są jasne. | [C] |
| Panel zawiera: przycisk Start, separator, trzy ikony aplikacji (Pliki, Firefox z kreską pod ikoną, dokument tekstowy z wyróżnionym tłem), a po prawej Wi-Fi, głośność, baterię, separator, datę i godzinę oraz dzwonek powiadomień. | [C] |
| Kreska pod Firefoksem i tło pod ikoną dokumentu oznaczają różne stany zadań, np. „uruchomione” i „aktywne”. Plansza nie wyjaśnia, które. | [I] / [O] — poza zakresem tego dokumentu (panel, `VB-TBD-07`) |
| `D-LA-01` rozstrzyga położenie Launchera w tej koncepcji. Visual Baseline (propozycja) nie został zmieniony: `VB-TBD-04` pozostaje tam otwarty, także w części dotyczącej Quick Settings. Realizacja położenia należy do TDE (umiejscowienie layer-shell, D-INT-03; §7.3). | [C] |

Panel nie jest przedmiotem tej specyfikacji. Opisano go tylko w zakresie relacji z Launcherem.

### 2.4 Szerokość

| Ustalenie | Klasyfikacja |
|---|---|
| Domyślna szerokość Launchera wynosi **33% szerokości ekranu**. Jest to wartość domyślna, a nie sztywne ograniczenie. Wartość 25% z `D-LA-02` została zastąpiona. | [C] — `D-LA-04` |
| Użytkownik może samodzielnie dostosować szerokość Launchera. | [C] — `D-LA-02` |
| Przy każdej szerokości kolumny zachowują proporcje 12% / 63% / 25% szerokości Launchera, niezależnie od tego, czy jest to szerokość domyślna, czy ustawiona przez użytkownika. | [C] — `D-LA-06` (zasada niezmienności z `D-LA-03`) |
| Czy zawartość wszystkich kolumn pozostaje czytelna przy szerokości domyślnej 33% i przy innych szerokościach, nie zostało potwierdzone decyzją. Implementacja TDE stosuje tymczasowe progi adaptacji (PROVISIONAL), które nie są decyzjami projektowymi. Decyzje z §2.6 nie zawierają wymagania dotyczącego czytelności. Czytelność jest kwestią otwartą, a nie zatwierdzonym wymaganiem. | [O] `LA-Q39` |
| Użytkownik może zmieniać szerokość w zakresie **20–80% szerokości ekranu**. Wcześniejsza propozycja 20–40% nie została przyjęta. | [C] — `D-LA-05` (rozstrzyga `LA-Q33`) |
| Granice szerokości są procentowe (`D-LA-05`). Minimalnej i maksymalnej szerokości w pikselach nie ustalono. | [O] `LA-Q35` (część dotycząca pikseli) |
| Sposób zmiany szerokości (np. element przeciągania krawędzi, ustawienie w panelu sterowania) nie wynika z planszy ani z decyzji. Implementacja TDE używa przeciągania krawędzi, także górnej dla wysokości; to rozwiązanie implementacyjne, a grubość uchwytu jest tymczasowa (PROVISIONAL). | [O] `LA-Q38` |
| Pojęcie „szerokość ekranu” przy wielu monitorach i skalowaniu (output, na którym otwarto Launcher; piksele logiczne czy fizyczne) oraz sposób zapamiętywania szerokości dla wielu monitorów nie są ustalone decyzją. Implementacja TDE tymczasowo zapisuje jedną wartość procentową wspólną dla monitorów. | [O] `LA-Q37` |
| Konsekwencja do późniejszej decyzji: jeśli przy stałych proporcjach kolumn zawartość ma pozostać czytelna, trzeba będzie określić, czy i jak elementy dopasowują się do szerokości (np. liczba kolumn siatki, rozmiar kafli, etykiety). Dokument nie wybiera rozwiązania. Plansza pokazuje jeden układ, przy szerokości znacznie większej niż domyślna. | [O] `LA-Q39` |

### 2.5 Parametry nieustalone (TBD)

Tabela zestawia parametry, które były otwarte w pierwszej wersji dokumentu. Pozycje rozstrzygnięte wskazują decyzję; pozycje otwarte **nie są wymaganiami**.

| Parametr | Stan | Pytanie |
|---|---|---|
| zakres zmiany szerokości | **20–80% szerokości ekranu** (`D-LA-05`); propozycja 20–40% nieprzyjęta | `LA-Q33` RESOLVED |
| wysokość Launchera | **domyślnie 65% obszaru roboczego, regulowana** (`D-LA-08`); propozycja 75%, przyjęta 2026-12-21, zastąpiona tego samego dnia | `LA-Q34` RESOLVED |
| minimalna i maksymalna szerokość w pikselach | brak; granice procentowe w `D-LA-05` | `LA-Q35` OPEN (piksele) |
| odstęp od lewej krawędzi ekranu i od panelu | **16 px** (`D-LA-07`); reguła wyrównania z panelem otwarta | `LA-Q36` częściowo |
| zapamiętywanie szerokości dla wielu monitorów | brak decyzji; w TDE wartość tymczasowa | `LA-Q37` OPEN |
| najmniejsza wysokość | brak decyzji; implementacja używa wartości tymczasowej (PROVISIONAL) | `LA-Q34` (szczegół) |

### 2.6 Zatwierdzone decyzje

| ID | Decyzja | Data | Źródło | Rozstrzyga |
|---|---|---|---|---|
| `D-LA-01` | Launcher jest umieszczony po lewej stronie ekranu, z wyraźnym odstępem od lewej krawędzi ekranu i odstępem od dolnego panelu. Nie jest wyśrodkowany względem ekranu ani panelu. Nie jest przyklejony do krawędzi ekranu ani panelu. Dokładne wartości odstępów nie są ustalone. | 2026-12-19 | Project Owner | `LA-Q03` |
| `D-LA-02` | Domyślna szerokość Launchera wynosi 25% szerokości ekranu. Użytkownik może ją zmieniać; 25% nie jest sztywnym ograniczeniem. Zakres regulacji, minimalna i maksymalna szerokość, sposób zmiany i zachowanie na wielu monitorach nie są ustalone (`LA-Q33`, `LA-Q35`, `LA-Q37`, `LA-Q38`). **CZĘŚCIOWO ZASTĄPIONA:** wartość 25% zastąpiła `D-LA-04`; prawo użytkownika do zmiany szerokości obowiązuje. | 2026-12-19 | Project Owner | `LA-Q01` (częściowo) |
| `D-LA-03` | Kolumny zachowują proporcje z projektu referencyjnego: lewa 22%, środkowa 55%, prawa 23%. Proporcje są niezmienne, niezależnie od szerokości Launchera. **CZĘŚCIOWO ZASTĄPIONA:** wartości zastąpiła `D-LA-06`; zasada niezmienności proporcji obowiązuje. | 2026-12-19 | Project Owner | — (wcześniej pomiar orientacyjny [I]) |
### 2.6.1 Decyzje z odbioru Launchera A (2026-12-21)

Decyzje podjął Project Owner przy odbiorze Launchera A w Tuxon Desktop. Źródłami są zapisy odbioru w dokumentacji Tuxon Desktop, a nie kod. Dokładne wskazania (dokument, sekcja) są w wewnętrznym rejestrze źródeł Tuxon Desktop. Kolumna „Źródło” podaje rodzaj zapisu.

| ID | Decyzja | Podstawa zatwierdzenia | Źródło | Zastępuje | Stan |
|---|---|---|---|---|---|
| `D-LA-04` | Domyślna szerokość Launchera wynosi **33% szerokości ekranu**. | kryterium zlecenia PO dla iteracji 2; akceptacja PO po iteracji 3 („reszta OK”, z wymienioną szerokością 33%) | raporty iteracji 2 i 3 Launchera A | wartość 25% z `D-LA-02` | potwierdzone w źródle |
| `D-LA-05` | Użytkownik może zmieniać szerokość w zakresie **20–80% szerokości ekranu**. Granic w pikselach nie ustalono. | zatwierdzenie PO 2026-12-21 (`LA-Q33`, `LA-Q35`) | raport implementacji Launchera A, tabela wartości zatwierdzonych | propozycja 20–40% (`LA-Q33`, nieprzyjęta) | potwierdzone w źródle |
| `D-LA-06` | Kolumny: **lewa 12%, środkowa 63%, prawa 25%**, niezmienne przy każdej szerokości. | zgoda PO na punkt 5 poprawki `-7` | raport poprawki `-7` | 22/55/23 z `D-LA-03`; pośrednie 16/64/20 z iteracji 2 | potwierdzone w źródle |
| `D-LA-07` | Odstęp **16 px** od lewej krawędzi obszaru roboczego i **16 px** od panelu. Launcher stoi nad panelem; nie jest wyśrodkowany w pionie. | zatwierdzenie PO 2026-12-21 (`LA-Q36`); odrzucenie wyśrodkowania przez PO po iteracji 2; odbiór iteracji 3 | raport implementacji (tabela wartości zatwierdzonych), raport iteracji 3 | — (`D-LA-01` bez wartości) | potwierdzone w źródle |
| `D-LA-08` | Wysokość: domyślnie **65% obszaru roboczego**; użytkownik może ją zmieniać. Najmniejsza wysokość i sposób zmiany nie są decyzją. | kryterium zlecenia PO dla iteracji 2 (65%); polecenie PO po iteracji 2 („użytkownik ma ustawiać także wysokość”); odbiór iteracji 3 | raporty iteracji 2 i 3 | 75%, zatwierdzone wcześniej tego samego dnia (raport implementacji) | potwierdzone w źródle |
| `D-LA-09` | Kolejność nawigacji: **Ulubione**, potem **Wszystkie aplikacje**, dalej kategorie bez zmian. | zgoda PO na punkt 6 poprawki `-7` | raport poprawki `-7` | kolejność z planszy (§3.1) | potwierdzone w źródle |
| `D-LA-10` | **Kategorie** w nawigacji przełącza się **najechaniem kursorem**. | kryterium zlecenia PO dla iteracji 2; akceptacja PO po iteracji 3 | raporty iteracji 2 i 3 | — | kategorie: potwierdzone w źródle. **Wymaga weryfikacji:** objęcie tym samym zachowaniem pozycji „Wszystkie aplikacje” i „Ulubione” to rozwiązanie implementacyjne opisane w raporcie iteracji 2, bez odrębnego zatwierdzenia |
| `D-LA-11` | Tło Launchera: rola **`surface.overlay`**. `TBD-G01` dla pozostałych powierzchni pozostaje otwarte. | zatwierdzenie PO 2026-12-21 po obejrzeniu na pulpicie | raport implementacji Launchera A | — (`TBD-G01` tylko w zakresie Launchera) | potwierdzone w źródle |

**Nie są decyzjami PO** (rozwiązania implementacyjne lub wartości tymczasowe, PROVISIONAL), więc nie zostały tu wpisane:
- sposób zmiany rozmiaru: przeciąganie krawędzi, w tym górnej dla wysokości;
- najmniejsza wysokość;
- grubość uchwytu;
- progi adaptacji;
- zapis rozmiaru wspólny dla monitorów;
- obsługa kliknięcia, Enter i Spacji obok wyboru najechaniem;
- rozmiary, promienie i czcionki.

Identyfikatory `D-LA-04`…`D-LA-11` nadano 2026-12-31 przy synchronizacji dokumentu, jako czynność porządkową zaakceptowaną przez Project Ownera. Treść decyzji pochodzi z zapisów odbioru. Pozostałe ustalenia tego dokumentu (plansza, [I], [O]) nie zmieniły statusu.

## 3. Szczegółowy opis kolumn

### 3.1 Lewa kolumna — nawigacja

Kolejność od góry: miejsce na logo → nawigacja → wolna przestrzeń → profil użytkownika i zasilanie.

**Miejsce na logo**

| Ustalenie | Klasyfikacja |
|---|---|
| W lewym górnym rogu jest obszar identyfikacji: znak graficzny i obok nazwa „Tuxon”. | [C] |
| Znak i nazwa widoczne na planszy są tymczasowe. Nie są wzorcem docelowego logo. | [C] — decyzja Project Ownera (korekta zlecenia) |
| Obszar identyfikacji jest samodzielnym **slotem** na początku kolumny. Wymiana znaku (inny kształt, proporcje, sam znak albo znak z nazwą) nie może wymagać przebudowy układu Launchera. Slot ma stałe miejsce w układzie, a jego zawartość może się zmieniać. | [C] — wymaganie z korekty zlecenia |
| Docelowa zawartość slotu (znak, nazwa, oba) i jego zachowanie w Light/Dark. | [O] `LA-Q04` |

**Nawigacja**

| Ustalenie | Klasyfikacja |
|---|---|
| Pozycje w kolejności: **Ulubione**, **Wszystkie aplikacje**, **Biuro**, **Multimedia**, **Internet**, **Grafika**, **Programowanie**, **Narzędzia**, **System**. | [C] |
| Każda pozycja to ikona konturowa po lewej i etykieta tekstowa. Ikony nawigacji są monochromatyczne, w kolorze tekstu. | [C] |
| Pozycje mają równe odstępy w pionie. Między „Ulubione” a kategoriami nie ma separatora, nagłówka ani dodatkowego odstępu. | [C] |
| Funkcjonalnie lista ma dwie grupy: widoki globalne (Wszystkie aplikacje, Ulubione) i kategorie. Wizualnie grupy nie są rozdzielone. | [I] |
| Czy grupy mają być wizualnie rozdzielone. | [O] `LA-Q05` |
| **Stan aktywny** („Wszystkie aplikacje”): pozycja leży na wypukłej, zaokrąglonej powierzchni o szerokości kolumny, z delikatnym cieniem. Ikona jest w kolorze akcentu (niebieska), etykieta ma większą wagę. | [C] |
| Stan aktywny nie ma paska ani innego wskaźnika kształtu. Rekomendacja R-08 Color System wymaga, by stan selected nie był przekazywany wyłącznie subtelnym tłem. Kolor ikony i waga tekstu mogą być takim wskaźnikiem, ale nie zostało to zweryfikowane. | [I] / [O] `LA-Q06` |
| Najechanie kursorem na kategorię przełącza widok (`D-LA-10`; dla „Wszystkie aplikacje” i „Ulubione” wymaga weryfikacji). Wygląd stanów hover, pressed i fokusu klawiatury nie jest pokazany. | [C] `D-LA-10` / [O] `LA-Q07` (wygląd) |
| Źródło i lista kategorii (stała lista, kategorie z wpisów aplikacji, konfiguracja użytkownika) oraz zachowanie kategorii bez aplikacji. | [O] `LA-Q08` |
| Przy aktywnym „Wszystkie aplikacje” główny obszar pokazuje Ulubione i Ostatnio używane, a nie pełną listę aplikacji. Nie wiadomo, co pokazuje główny obszar po wyborze „Ulubione” lub kategorii. | [C] (stan na planszy) / [O] `LA-Q09` |

**Profil użytkownika i zasilanie**

| Ustalenie | Klasyfikacja |
|---|---|
| Na dole kolumny, w jednym wierszu: okrągły awatar (generyczna sylwetka na jasnym tle, sylwetka w kolorze akcentu), nazwa użytkownika „tuxon” i po prawej przycisk z samą ikoną zasilania. | [C] |
| Awatar i przycisk zasilania leżą na wypukłych powierzchniach: awatar w okręgu, przycisk w zaokrąglonym kwadracie. | [C] |
| Nazwa użytkownika jest pogrubiona. | [C] |
| Między ostatnią kategorią a profilem jest pusta przestrzeń. Profil jest przypięty do dołu kolumny. | [I] |
| Czy awatar lub nazwa są interaktywne i co otwierają. | [O] `LA-Q10` |
| Co robi przycisk zasilania w lewej kolumnie, skoro prawa kolumna ma osobne „Wyłącz komputer” (§3.3). | [O] `LA-Q11` |

### 3.2 Środkowa kolumna — główny obszar

Kolejność od góry: wyszukiwarka → Ulubione → Ostatnio używane.

**Wyszukiwarka**

| Ustalenie | Klasyfikacja |
|---|---|
| Pole wyszukiwania jest pierwszym elementem kolumny i zajmuje całą jej szerokość. | [C] |
| Kształt: mocno zaokrąglony prostokąt, jasna powierzchnia z obrysem. Ikona lupy po lewej. | [C] |
| Tekst zastępczy: „Wyszukaj aplikacje, pliki i ustawienia...”. | [C] |
| Po prawej, wewnątrz pola, plakietka skrótu klawiszowego „Ctrl + Space”. | [C] |
| Tekst zastępczy deklaruje zakres: aplikacje, pliki, ustawienia. Plansza nie pokazuje wyników, stanu wpisywania ani braku wyników. | [C] (tekst) / [O] `LA-Q12` |
| Znaczenie „Ctrl + Space”: globalny skrót otwierający Launcher, skrót przenoszący fokus do pola czy inny. Visual Baseline opisuje otwieranie Launchera klawiszem Super. | [O] `LA-Q13` |
| Wyszukiwanie to treść główna powierzchni, zgodnie z regułą „jedna treść główna” ([VISUAL-BASELINE.md §4.2](../VISUAL-BASELINE.md#42-reguły-kompozycji)). | [I] |
| Gdzie wyświetlają się wyniki: w miejscu Ulubionych i Ostatnio używanych, w całej środkowej kolumnie, czy inaczej. | [O] `LA-Q12` |

**Ulubione**

| Ustalenie | Klasyfikacja |
|---|---|
| Nagłówek sekcji „Ulubione” (pogrubiony, wyrównany do lewej). Po prawej, w tej samej linii, łącze „Pokaż wszystkie” ze strzałką w prawo. | [C] |
| Siatka **5 kolumn × 2 wiersze**, 10 kafli: Firefox, Pliki, Ustawienia, Terminal, Sklep Tuxon; LibreOffice, Zdjęcia, Muzyka, Wideo, Notatki. | [C] |
| Kafel: zaokrąglony, prawie kwadratowy, jasna wypukła powierzchnia z delikatnym obrysem i cieniem. Ikona aplikacji wyśrodkowana w górnej części, etykieta wyśrodkowana pod nią. | [C] |
| Ikony aplikacji są wielobarwne. To jedyne miejsce w Launcherze z dużą ilością koloru, obok grafiki karty powitalnej i ikon „Ostatnio używane”. | [C] |
| Kafle mają jednakowy rozmiar i równe odstępy. Siatka wypełnia szerokość kolumny. | [C] |
| Na planszy żaden kafel nie jest w stanie hover, wybrany ani z fokusem. | [C] (brak) / [O] `LA-Q07` |
| Dokąd prowadzi „Pokaż wszystkie” (pełna lista ulubionych czy widok „Ulubione” z lewej kolumny). Limit liczby kafli i zachowanie, gdy ulubionych jest mniej lub więcej niż 10. | [O] `LA-Q14` |
| Etykiety są krótkie i mieszczą się w jednej linii. Zachowanie długich nazw nie jest pokazane. Visual Baseline wymaga dostępu do pełnej nazwy przy obcięciu. | [O] `LA-Q15` |
| Prawy brzeg ostatniej kolumny kafli jest na planszy lekko ucięty. Traktuję to jako artefakt renderu, nie decyzję projektową. | [I] |

**Ostatnio używane**

| Ustalenie | Klasyfikacja |
|---|---|
| Nagłówek „Ostatnio używane” (pogrubiony). Brak łącza po prawej. | [C] |
| Trzy wiersze w jednym zaokrąglonym kontenerze, rozdzielone cienkimi poziomymi liniami. | [C] |
| Wiersz: kolorowa ikona po lewej, tytuł (większa waga) i pod nim czas względny (mniejszy, jaśniejszy tekst), po prawej konturowa ikona pinezki. | [C] |
| Elementy: „LibreOffice Writer — 2 min temu” (ikona dokumentu), „Obrazy — 10 min temu” (ikona folderu), „Ustawienia wyświetlania — 30 min temu” (ikona ustawień). | [C] |
| Lista łączy różne rodzaje elementów: aplikację lub dokument, folder i stronę ustawień. Kolejność jest od najnowszego. | [I] |
| „LibreOffice Writer” ma ikonę dokumentu, a nie aplikacji. Nie wiadomo, czy element oznacza aplikację, czy ostatni dokument. | [O] `LA-Q16` |
| Znaczenie pinezki (przypięcie do Ulubionych, przypięcie w liście ostatnich, inne) i jej stan „przypięty”. | [O] `LA-Q17` |
| Liczba elementów, źródło historii, prywatność (czyszczenie, wyłączenie historii). | [O] `LA-Q18` |
| Niespójności renderu: ikona trzeciego wiersza ma własne tło, a pierwsze dwie nie; tekst „2 min temu” jest mniejszy niż w pozostałych wierszach. Traktuję to jako artefakty planszy, nie decyzje. | [I] |

### 3.3 Prawa kolumna — powitanie i szybkie działania

**Karta powitalna**

| Ustalenie | Klasyfikacja |
|---|---|
| Karta na górze kolumny, na całą jej szerokość. Zaokrąglone narożniki i jasny obrys. | [C] |
| Tło karty to grafika: góry w fioletowo-granatowej tonacji, ściemniona ku dołowi. | [C] |
| Na dole karty, wyrównane do lewej: tytuł „Witaj w Tuxonie” (duży, pogrubiony, biały) i podtytuł „Twoje środowisko. Twoje zasady.” (mniejszy, biały). | [C] |
| Tytuł karty to największy tekst w Launcherze. | [C] |
| Karta jest dekoracyjno-informacyjna. Na planszy nie ma przycisku ani wskaźnika interakcji. | [C] (brak) / [O] `LA-Q19` |
| Grafika karty jest stylistycznie powiązana z tapetą pulpitu (góry). Nie wiadomo, czy to celowe powiązanie z tapetą, stała grafika, czy treść zmienna. | [I] / [O] `LA-Q20` |
| Biały tekst na grafice nie jest pokryty przez Color System 1.0. Kontrast zależy od grafiki, a `text.inverse` nie ma sparowanej powierzchni (`TBD-C05`). | [I] / [O] `LA-Q21` |
| Czy treść karty (tytuł, podtytuł) jest stała, spersonalizowana, czy zmienna w czasie. | [O] `LA-Q19` |

**Szybkie działania**

| Ustalenie | Klasyfikacja |
|---|---|
| Nagłówek sekcji „Szybkie działania” (pogrubiony). Na planszy ma literówkę: „Szybkie dizałania”. | [C] — literówka jest artefaktem planszy, nie nazwą |
| Cztery wiersze-przyciski jeden pod drugim, każdy na całą szerokość kolumny: **Ustawienia systemu**, **Blokada ekranu**, **Wyloguj się**, **Wyłącz komputer**. | [C] |
| Każdy wiersz to zaokrąglona, jasna, wypukła powierzchnia z delikatnym obrysem: konturowa ikona po lewej i etykieta. | [C] |
| Element po prawej zależy od wiersza: „Ustawienia systemu” — szewron „›”; „Blokada ekranu” — plakietka skrótu „Super + L”; „Wyloguj się” i „Wyłącz komputer” — nic. | [C] |
| Szewron oznacza przejście do innego miejsca (aplikacji ustawień). Pozostałe wiersze wykonują działanie od razu. | [I] |
| „Wyłącz komputer” jest wyróżniony: czerwona ikona zasilania i czerwonawa poświata po lewej stronie tła wiersza. | [C] |
| Wyróżnienie „Wyłącz komputer” oznacza działanie o poważnych skutkach (destrukcyjne). | [I] |
| Color System 1.0 nie ma osobnego tokenu dla działań destrukcyjnych. Kandydatem jest grupa `status.error`, ale przypisanie wymaga decyzji. | [I] / [O] `LA-Q22` |
| Kolejność działań: od najmniej do najbardziej inwazyjnego (ustawienia → blokada → wylogowanie → wyłączenie). | [I] |
| Potwierdzenie przed wylogowaniem i wyłączeniem, opcje ponownego uruchomienia i uśpienia — plansza ich nie pokazuje. | [O] `LA-Q23` |
| Duplikaty w Launcherze: „Ustawienia” w Ulubionych i „Ustawienia systemu” w Szybkich działaniach; przycisk zasilania w lewej kolumnie i „Wyłącz komputer” po prawej. Akcje sesji występują też w Quick Settings ([VISUAL-BASELINE.md §6.5](../VISUAL-BASELINE.md#65-quick-settings--control-center)). Visual Baseline pozostawia akcje sesji w Launcherze otwarte (`VB-TBD-09`). | [C] (duplikaty widoczne) / [O] `LA-Q11`, `LA-Q24` |
| Pod czterema wierszami jest pusta przestrzeń do dołu kolumny. | [C] |

## 4. Hierarchia wizualna i funkcjonalna

### 4.1 Hierarchia wizualna (od najsilniejszego)

| Stopień | Elementy | Środki | Klasyfikacja |
|---|---|---|---|
| 1 | karta powitalna; siatka Ulubionych | największa plama koloru (grafika, ikony aplikacji), największy tekst (tytuł karty) | [I] |
| 2 | pole wyszukiwania; nagłówki sekcji; aktywna pozycja nawigacji; slot logo | położenie (góra kolumny), waga tekstu, wypukła powierzchnia, kolor akcentu | [I] |
| 3 | pozycje nawigacji; wiersze Ostatnio używanych; Szybkie działania | regularna waga, ikony monochromatyczne lub małe kolorowe | [I] |
| 4 | metadane i akcje pomocnicze: czas względny, pinezka, plakietki skrótów, „Pokaż wszystkie”, szewron | mniejszy, jaśniejszy tekst, małe ikony konturowe | [I] |

Wyjątek: „Wyłącz komputer” jest podniesiony w hierarchii kolorem, mimo że leży na trzecim stopniu. [I]

**[I] Uwaga o napięciu:** reguła Visual Baseline mówi, że wyszukiwanie jest treścią główną. Na planszy wyszukiwarka jest wizualnie spokojna (jasne pole), a najsilniejsze wizualnie są karta powitalna i kafle. Wyszukiwarka dominuje położeniem, nie kontrastem. Czy to zamierzone — `LA-Q25`.

### 4.2 Hierarchia funkcjonalna

| Strefa | Zadanie | Klasyfikacja |
|---|---|---|
| Środkowa kolumna | znajdź i uruchom: wyszukiwanie, ulubione, wznowienie ostatniej pracy | [I] |
| Lewa kolumna | przeglądaj: zmiana zakresu (wszystkie, ulubione, kategoria); tożsamość użytkownika | [I] |
| Prawa kolumna | kontekst i sesja: powitanie, przejście do ustawień, blokada, wylogowanie, wyłączenie | [I] |

**[I]** Odczyt planszy od lewej do prawej odpowiada porządkowi: nawigacja → treść → system. Działania wpływające na całą sesję są zgrupowane z prawej strony, z dala od treści, z wyjątkiem przycisku zasilania w lewej kolumnie (`LA-Q11`).

## 5. Materiały i powierzchnie

### 5.1 Obserwacje

| Ustalenie | Klasyfikacja |
|---|---|
| Zewnętrzna powierzchnia Launchera jest jasna i mleczna. Tapeta nie jest przez nią ostro widoczna, ale jej barwy (fiolet, błękit) delikatnie przenikają. | [C] |
| Wygląd odpowiada materiałowi półprzezroczystemu z rozmyciem podłoża, czyli Full Glass w terminologii Adaptive Glass. | [I] |
| Na planszy występują liliowo-fioletowe zabarwienia powierzchni. Color System 1.0 nie ma fioletowych tokenów: `glass.surface` w Light ma RGB `surface.base`. Zabarwienie pochodzi najpewniej z tapety widocznej przez szkło, a nie z koloru powierzchni. | [I] |
| Zewnętrzna krawędź Launchera ma wyraźny jasny obrys (wrażenie „podświetlonej krawędzi”). | [C] |
| Kafle, pole wyszukiwania, wiersze Szybkich działań, aktywna pozycja nawigacji, awatar i przycisk zasilania są jaśniejszymi, wypukłymi powierzchniami na powierzchni zewnętrznej. | [C] |
| Kontener „Ostatnio używane” grupuje wiersze wspólną powierzchnią i cienkimi separatorami. | [C] |
| Wypukłe elementy i cała powierzchnia mają miękkie, rozproszone cienie. | [C] |
| Hierarchia promieni: najbardziej zaokrąglona jest powierzchnia zewnętrzna, mniej zaokrąglone są elementy wewnętrzne (kafle, wiersze, pole). Krzywizny wyglądają na spójne, co jest zgodne z zasadą koncentrycznych promieni ([VISUAL-BASELINE.md §4.4](../VISUAL-BASELINE.md#44-kształt-i-promienie)). | [C] (relacja) / [I] (koncentryczność) |

### 5.2 Przełożenie na system powierzchni i Adaptive Glass

Wszystkie wiersze tej tabeli są propozycjami mapowania do decyzji ([I]). Nie są przypisaniami.

| Element planszy | Kandydat roli ([VISUAL-SURFACES.md §2](../VISUAL-SURFACES.md#2-role-powierzchni)) | Materiał | Uwagi |
|---|---|---|---|
| powierzchnia zewnętrzna Launchera | overlay (L3) | Opaque obowiązkowy; Tinted / Full Glass dopuszczalne ([VISUAL-SURFACES.md §4.2](../VISUAL-SURFACES.md#42-dopuszczalne-materiały-per-powierzchnia-propozycja)) | wygląd planszy ≈ Full Glass |
| wewnętrzna powierzchnia środkowej kolumny | do decyzji: część overlay czy osobna rola | do decyzji | Visual Surfaces nie przewiduje powierzchni „pośredniej” między overlay a raised; `LA-Q26` |
| kafle, wiersze Szybkich działań, aktywna pozycja nawigacji, przycisk zasilania | raised | brak wariantów glass (zasada VS §4) | na planszy wyglądają na półprzezroczyste; VS wymaga, by były nieprzezroczyste — `LA-Q27` |
| pole wyszukiwania | inset (wg VS i VB §6.3) | brak wariantów glass | na planszy wygląda na wypukłe (jaśniejsze, z obrysem), a nie wklęsłe — `LA-Q27` |
| kontener Ostatnio używanych | raised z separatorami `border.subtle` | brak wariantów glass | |
| karta powitalna | do decyzji | n/d (grafika) | `LA-Q21` |

**Zasady Adaptive Glass, które obowiązują niezależnie od planszy ([C], Color System D-17, D-18):**

1. Plansza pokazuje co najwyżej wariant **Full Glass**. **Wariant referencyjny czytelności to Opaque Surface**. Musi być zaprojektowany jako pierwszy (G-5) i musi zachować układ, treść i funkcje bez zmian ([ADAPTIVE-GLASS.md §5.1](../color/ADAPTIVE-GLASS.md#51-zasady-dostępności-wariantów)).
2. Plansza nie dokumentuje wariantu Opaque Surface Launchera. Jego kolor jest otwarty (`TBD-G01`).
3. Wariant jest wybierany przez resolver z User Preferences i System Capabilities ([ADAPTIVE-GLASS.md §6.1](../color/ADAPTIVE-GLASS.md#61-reguła-rozstrzygania)). Launcher nie decyduje o nim sam. Przy reduced transparency obowiązuje Opaque Surface.
4. Na Tinted Surface / Full Glass gwarancję kontrastu niezależnie od podłoża ma tylko `text.primary` (R-06, R-07; [VISUAL-SURFACES.md §4.1 p. 3](../VISUAL-SURFACES.md#41-zasady-materiałów)). Na planszy jaśniejszy tekst drugorzędny leży na wypukłych elementach (czas w Ostatnio używanych), a pozycje nawigacji, nagłówki i nazwa użytkownika — bezpośrednio na powierzchni zewnętrznej, w ciemnym kolorze. **[I]** Taki układ może być zgodny z tą zasadą, pod warunkiem że raised jest nieprzezroczysty, a tekst bezpośrednio na szkle używa `text.primary`. Nie zostało to zweryfikowane.
5. Glass nie przenosi stanu (VS §4.1 p. 6). Stan aktywny nawigacji nie może polegać na zmianie przezroczystości.

### 5.3 Cienie, obramowania, głębia

| Ustalenie | Klasyfikacja |
|---|---|
| Plansza używa cieni do budowania głębi kafli, wierszy i całej powierzchni. | [C] |
| Tokeny cieni i elewacji nie istnieją (`VB-TBD-05`). Visual Surfaces wymaga, by głębia była czytelna bez cieni ([VISUAL-SURFACES.md §3 p. 2](../VISUAL-SURFACES.md#3-model-głębi)). | [C] |
| Rola cieni w docelowym Launcherze i czytelność głębi bez nich. | [O] `LA-Q28` |
| Jasny obrys zewnętrzny odpowiada roli `glass.border`. Obrysy wypukłych elementów — kandydaci `border.subtle` / `glass.border`. | [I] |

### 5.4 Typografia

| Ustalenie | Klasyfikacja |
|---|---|
| Jedna rodzina bezszeryfowa w całym Launcherze. | [C] |
| Rozróżnialne stopnie (od największego): tytuł karty powitalnej; nazwa w slocie logo; nagłówki sekcji; etykiety (nawigacja, kafle, wiersze, działania); metadane (czas względny, plakietki skrótów, tekst zastępczy). | [C] |
| Wagi: pogrubiona (tytuł karty, nagłówki sekcji, nazwa użytkownika, aktywna pozycja nawigacji), średnia (etykiety kafli i tytuły wierszy), regularna (pozostałe). | [I] |
| Rodzina, wielkości i wagi nie wynikają z planszy i należą do tokenów Typography (`VB-TBD-05`). Dokument nie nazywa kroju. | [O] — poza zakresem, `VB-TBD-05` |
| Wszystkie teksty wyrównane do lewej, oprócz etykiet kafli (wyśrodkowane). | [C] |

### 5.5 Ikonografia

| Ustalenie | Klasyfikacja |
|---|---|
| Dwa rodzaje ikon: **konturowe monochromatyczne** (nawigacja, Szybkie działania, lupa, pinezka, szewron, ikony statusu panelu) i **wielobarwne ikony aplikacji i plików** (kafle, Ostatnio używane, zadania na panelu). | [C] |
| Ikony konturowe mają spójną grubość linii. | [C] |
| Wyjątki kolorystyczne ikon konturowych: aktywna pozycja nawigacji (akcent) i „Wyłącz komputer” (czerwień). | [C] |
| Ikony aplikacji widoczne na planszy to ikony konkretnych programów, nie zestaw Tuxona. Źródło i styl ikon systemowych — `VB-TBD-03`. | [I] / [O] `VB-TBD-03` |

### 5.6 Relacje kolorystyczne

Bez nowych wartości. Nazwy tokenów są kandydatami ([I]) z [COLOR-TOKENS.md](../color/COLOR-TOKENS.md).

| Element | Obserwacja | Kandydat tokenu |
|---|---|---|
| tekst główny (etykiety, nagłówki) | ciemny granat na jasnych powierzchniach | `text.primary` |
| metadane, tekst zastępczy, „Pokaż wszystkie” | jaśniejszy, szaroniebieski | `text.secondary` (na planszy brak rozróżnienia secondary/tertiary) |
| ikona aktywnej nawigacji, sylwetka awatara | niebieski akcent | `accent.primary` / `accent.text` |
| tło aktywnej nawigacji | jasna wypukła powierzchnia z cieniem, nie wypełnienie akcentowe | `state.selected` lub `surface.raised` — `LA-Q06` |
| „Wyłącz komputer” | czerwona ikona, czerwonawa poświata | `status.error` — `LA-Q22` |
| tekst na karcie powitalnej | biały na ciemnej grafice | poza Color System — `LA-Q21` |

**[C]** Tuxon Blue występuje oszczędnie: tylko jako wskaźnik aktywnego elementu. Jest to zgodne z VB §3: akcent dla elementów aktywnych, a nie dla dużych płaszczyzn.

## 6. Light i Dark

| Ustalenie | Klasyfikacja |
|---|---|
| Dostarczona plansza pokazuje **jeden motyw**: jasne powierzchnie Launchera z ciemnym tekstem. Odpowiada to Modern Light. | [C] (jeden motyw) / [I] (Modern Light) |
| **Brak planszy Dark** dla wariantu A. Nie da się opisać różnic Light/Dark na podstawie materiałów. | [C] |
| Panel na tej samej planszy jest ciemny (granatowy materiał, jasne ikony i tekst), mimo że Launcher jest jasny. Nie wiadomo, czy panel ma być zawsze ciemny, czy to wynik ciemnej tapety pod szkłem, czy osobny wariant. | [C] (obserwacja) / [O] `LA-Q29` |

**Zasady obowiązujące niezależnie od planszy ([C], Color System 1.0 i Visual Baseline):**

1. Jedna struktura, dwie palety: układ, hierarchia, stany i funkcje są identyczne w obu motywach (D-3, D-4, [VISUAL-BASELINE.md §5](../VISUAL-BASELINE.md#5-light-i-dark)).
2. Dark nie jest odwróceniem Light. Kierunek głębi zależy od motywu: w Dark `surface.raised` jest jaśniejszy od `surface.base`, w Light raised jest zabarwiony na białym tle ([VISUAL-SURFACES.md §2.1 p. 5](../VISUAL-SURFACES.md#21-zasady-ról)). Wypukłe kafle z planszy w Dark nie mogą polegać na „jaśniejszym = wyżej” w ten sam sposób co w Light.
3. Przezroczystość w Dark ma inne granice kontrastu: R-07 (`text.tertiary`) zamiast R-06 (`text.secondary` i `text.tertiary` w Light) — [COLOR-ACCESSIBILITY.md §4.3](../color/COLOR-ACCESSIBILITY.md#43-glass--kompozycja-alfa).
4. Tekst na wypełnieniu akcentowym w Dark jest ciemny (D-13). Plansza nie pokazuje wypełnień akcentowych, ale stan aktywny w Dark nie może zakładać białego tekstu.
5. Zmiana motywu bez restartu (D-7).

**[O] `LA-Q30`:** plansza Dark wariantu A. Do czasu jej dostarczenia brakuje informacji o: wyglądzie karty powitalnej w Dark (grafika, przyciemnienie), ikonach aplikacji na ciemnych kaflach, wyróżnieniu „Wyłącz komputer” w Dark, stanie aktywnym nawigacji w Dark i obrysach glass w Dark (`glass.border` w Dark ma znacznie niższe krycie niż w Light — [ADAPTIVE-GLASS.md §3.2](../color/ADAPTIVE-GLASS.md#32-rozkład-wartości-obliczony-z-wartości-zatwierdzonych)).

## 7. Relacja z TuxonUI i TDE

Granica odpowiedzialności wynika z [Color System D-16](../color/COLOR-SYSTEM.md#2-decyzje-zatwierdzone) i [VISUAL-BASELINE.md §1](../VISUAL-BASELINE.md#1-cel-i-zakres): TuxonUI odpowiada za wygląd, TDE — za umiejscowienie, lifecycle, fokus, backendy i dane. TuxonUI nie zależy od Wayfire IPC, KWin, KDE Plasma ani backendów TDE.

Podział poniżej jest **klasyfikacją elementów, a nie projektem API**. Nazwy są opisowe. Cały podział ma status [I] i wymaga potwierdzenia (`LA-Q31`).

### 7.1 Kandydaci na wspólne komponenty biblioteki `Tuxon*`

Elementy, które mają zastosowanie poza Launcherem (Quick Settings, ustawienia, aplikacje systemowe):

| Element planszy | Uzasadnienie |
|---|---|
| pole wyszukiwania (ikona, tekst zastępczy, opcjonalna plakietka skrótu) | wyszukiwanie występuje też w ustawieniach i aplikacjach |
| plakietka skrótu klawiszowego („Ctrl + Space”, „Super + L”) | występuje w dwóch miejscach planszy; przydatna w menu i podpowiedziach |
| pozycja nawigacji bocznej (ikona, etykieta, stan aktywny) | wzorzec okna ustawień |
| kafel aplikacji (ikona i etykieta pod nią) | siatki aplikacji poza Launcherem |
| wiersz listy (ikona, tytuł, podtytuł, akcja na końcu) i grupujący kontener z separatorami | listy w ustawieniach, Quick Settings |
| wiersz działania (ikona, etykieta, element na końcu: szewron, skrót albo nic; wariant destrukcyjny) | menu sesji, ustawienia |
| przycisk z samą ikoną (zasilanie, pinezka) | uniwersalny |
| awatar użytkownika | Lock Screen, ustawienia kont |
| nagłówek sekcji z opcjonalnym łączem („Pokaż wszystkie →”) | uniwersalny |
| powierzchnia z materiałem Adaptive Glass (warianty Opaque / Tinted / Full Glass) | wspólna dla panelu, overlay i komunikatów (VS §4) |

### 7.2 Komponenty specyficzne dla Launchera

| Element | Uzasadnienie |
|---|---|
| układ trzech kolumn Launchera, z podziałem 12% / 63% / 25% (`D-LA-06`) | kompozycja tylko tej powierzchni |
| slot logo (stałe miejsce, wymienna zawartość) | wymaganie z korekty zlecenia; zawartość dostarczana z zewnątrz układu |
| sekcja Ulubione (nagłówek, siatka 5 kolumn, łącze) | kompozycja wspólnych elementów |
| sekcja Ostatnio używane | j.w. |
| sekcja Szybkie działania | j.w. |
| karta powitalna | do decyzji: komponent Launchera czy ogólna „karta z grafiką” (`LA-Q19`) |
| blok profilu i zasilania | j.w. |

### 7.3 Elementy dostarczane przez TDE

| Element | Uwagi |
|---|---|
| umiejscowienie powierzchni (layer-shell, output, położenie względem panelu) | położenie zatwierdzone: `D-LA-01`, `D-LA-07`; realizacja należy do TDE (D-INT-03) |
| zastosowanie szerokości Launchera (domyślnej i wybranej przez użytkownika) przy umiejscowieniu | `D-LA-02`, `D-LA-04`, `D-LA-05`; definicja szerokości ekranu przy wielu monitorach `LA-Q37` |
| otwieranie i zamykanie, stan „otwarty” przycisku Start, wzajemne wykluczanie z innymi popupami | VB §6.3, §7 |
| fokus klawiatury i globalne skróty (Super, „Ctrl + Space”, „Super + L”) | `LA-Q13` |
| uruchamianie aplikacji i otwieranie plików oraz stron ustawień | |
| wykonanie działań sesji: blokada, wylogowanie, wyłączenie | blokada uruchamia Lock Screen (`tuxon-lock`) |
| User Preferences i System Capabilities dla Adaptive Glass; stan motywu | D-18, D-23 |
| panel i jego zawartość | poza zakresem |

### 7.4 Dane dynamiczne dostarczane przez system

| Dane | Widoczne na planszy jako |
|---|---|
| lista aplikacji z nazwami i ikonami | kafle |
| przynależność aplikacji do kategorii | lewa kolumna (`LA-Q08`) |
| lista ulubionych i jej kolejność | siatka Ulubione |
| historia ostatnio używanych elementów: rodzaj, nazwa, ikona, czas | Ostatnio używane (`LA-Q18`) |
| stan przypięcia | pinezka (`LA-Q17`) |
| nazwa i awatar użytkownika | profil |
| wyniki wyszukiwania (aplikacje, pliki, ustawienia) | tylko tekst zastępczy (`LA-Q12`) |
| etykiety skrótów klawiszowych | plakietki (do decyzji: stałe czy z konfiguracji TDE) |
| treść i grafika karty powitalnej | do decyzji (`LA-Q19`, `LA-Q20`) |
| plik logo | slot logo (`LA-Q04`) |
| dostępność działań sesji (np. brak uprawnień do wyłączenia) | brak na planszy (`LA-Q23`) |
| szerokość Launchera wybrana przez użytkownika (preferencja) | brak na planszy; `D-LA-02`. Właściciel zapisu i sposób zapamiętywania — `LA-Q37` |

TuxonUI otrzymuje te dane przez jawne kontrakty lub adaptery (D-16). Dokument nie określa ich formy.

## 8. Tabela CONFIRMED / INFERRED / OPEN

Zestawienie najważniejszych ustaleń. Szczegóły w §2–§7.

| # | Ustalenie | Status |
|---|---|---|
| 1 | Jedna powierzchnia z trzema kolumnami: nawigacja, treść, powitanie i działania | CONFIRMED |
| 2 | Proporcje kolumn 12% / 63% / 25% szerokości Launchera, przy każdej szerokości | CONFIRMED (`D-LA-06`, zastępuje `D-LA-03`) |
| 3 | Położenie po lewej stronie ekranu, z odstępem od lewej krawędzi i od panelu; nie wyśrodkowany, nie przyklejony | CONFIRMED (`D-LA-01`; `LA-Q03` RESOLVED) |
| 4 | Domyślna szerokość 33%, zakres 20–80%, odstępy 16 px, wysokość domyślna 65% i regulowana | CONFIRMED (`D-LA-04`, `D-LA-05`, `D-LA-07`, `D-LA-08`) |
| 4a | Min/max w pikselach, zapamiętywanie dla wielu monitorów, sposób zmiany rozmiaru, wyrównanie z panelem | OPEN (`LA-Q35`…`LA-Q38`) |
| 5 | Slot logo: stałe miejsce, wymienna zawartość; obecny znak nie jest wzorcem | CONFIRMED (decyzja PO) |
| 6 | Nawigacja: Ulubione, Wszystkie aplikacje, 7 kategorii, bez wizualnego rozdzielenia grup; przełączanie kategorii najechaniem | CONFIRMED (kolejność `D-LA-09`, najechanie `D-LA-10`) |
| 7 | Stan aktywny nawigacji: wypukłe tło, cień, ikona w akcencie, większa waga tekstu | CONFIRMED |
| 8 | Zgodność stanu aktywnego z R-08 | OPEN (`LA-Q06`) |
| 9 | Profil (awatar, nazwa) i przycisk zasilania na dole lewej kolumny | CONFIRMED |
| 10 | Wyszukiwarka na górze środkowej kolumny; zakres wg tekstu zastępczego: aplikacje, pliki, ustawienia; plakietka „Ctrl + Space” | CONFIRMED |
| 11 | Zachowanie wyszukiwania, wyniki, znaczenie „Ctrl + Space” | OPEN (`LA-Q12`, `LA-Q13`) |
| 12 | Ulubione: siatka 5×2 kafli z ikoną i etykietą, łącze „Pokaż wszystkie” | CONFIRMED |
| 13 | Ostatnio używane: 3 wiersze w kontenerze z separatorami; ikona, tytuł, czas względny, pinezka | CONFIRMED |
| 14 | Ostatnio używane łączą różne rodzaje elementów (aplikacja/dokument, folder, strona ustawień) | INFERRED |
| 15 | Znaczenie pinezki | OPEN (`LA-Q17`) |
| 16 | Karta powitalna z grafiką i białym tekstem „Witaj w Tuxonie / Twoje środowisko. Twoje zasady.” | CONFIRMED |
| 17 | Szybkie działania: Ustawienia systemu (›), Blokada ekranu (Super + L), Wyloguj się, Wyłącz komputer (wyróżnione czerwienią) | CONFIRMED |
| 18 | Duplikaty: zasilanie (lewa/prawa kolumna), ustawienia (Ulubione/działania), akcje sesji (Launcher/Quick Settings) | CONFIRMED (widoczne) / OPEN (`LA-Q11`, `LA-Q24`) |
| 19 | Wygląd powierzchni zewnętrznej ≈ Full Glass | INFERRED |
| 20 | Obowiązkowy Opaque Surface jako wariant referencyjny; wybór wariantu przez resolver | CONFIRMED (Color System D-17, D-18) |
| 21 | Fioletowe zabarwienie pochodzi z tapety, nie z koloru powierzchni | INFERRED |
| 22 | Hierarchia promieni: zewnętrzny największy, wewnętrzne mniejsze | CONFIRMED |
| 23 | Cienie jako środek głębi | CONFIRMED (na planszy) / OPEN (`LA-Q28`, `VB-TBD-05`) |
| 24 | Dwa rodzaje ikon: konturowe monochromatyczne i wielobarwne ikony aplikacji | CONFIRMED |
| 25 | Akcent tylko jako wskaźnik aktywnego elementu | CONFIRMED |
| 26 | Plansza pokazuje jeden motyw (jasny Launcher) | CONFIRMED |
| 27 | Wygląd Dark wariantu A | OPEN (`LA-Q30`) |
| 28 | Literówka „dizałania”, ucięty kafel, niespójne ikony i rozmiar tekstu w Ostatnio używanych — artefakty planszy | INFERRED |
| 29 | Stany hover, pressed, fokus, pusty, ładowanie, brak wyników | OPEN (`LA-Q07`, `LA-Q12`) |
| 30 | Podział na komponenty wspólne, specyficzne, TDE i dane | INFERRED (`LA-Q31`) |
| 31 | Domyślna szerokość 33% ekranu (pierwotnie 25%, `D-LA-02`); użytkownik może zmieniać szerokość w zakresie 20–80% | CONFIRMED (`D-LA-02`, `D-LA-04`, `D-LA-05`) |
| 32 | Czytelność zawartości wszystkich kolumn przy szerokości domyślnej (≈ 3,5 raza mniejszej niż na planszy) i przy innych szerokościach; nie jest zatwierdzonym wymaganiem | OPEN (`LA-Q39`) |
| 33 | Sposób zmiany szerokości przez użytkownika | OPEN (`LA-Q38`) |

## 9. Pytania wymagające decyzji Project Ownera

| ID | Status | Pytanie | Dlaczego plansza tego nie rozstrzyga |
|---|---|---|---|
| `LA-Q01` | **RESOLVED** 2026-12-21 → `D-LA-04`, `D-LA-05`, `D-LA-08` | Docelowy rozmiar Launchera względem ekranu. **Rozstrzygnięto:** domyślna szerokość 33% ekranu, zmienialna w zakresie 20–80% (`D-LA-04`, `D-LA-05`; wcześniej 25%, `D-LA-02`); wysokość domyślnie 65% obszaru roboczego, regulowana (`D-LA-08`). Granice w pikselach — `LA-Q35` | plansza nie ma skali ani rozdzielczości; obecny TDE: maks. 760×560 (VB §6.3) |
| `LA-Q02` | OPEN | Zachowanie na małych (np. 1366×768) i pionowych ekranach: zwężanie, ukrywanie lub przenoszenie prawej kolumny, zmiana liczby kolumn siatki. `D-LA-03` ustala niezmienne proporcje trzech kolumn przy każdej szerokości Launchera. Nie rozstrzygnięto, czy na małych i pionowych ekranach obowiązuje ten sam układ trzech kolumn (co wykluczałoby ukrywanie lub przenoszenie kolumny) | jeden rozmiar na planszy |
| `LA-Q03` | **RESOLVED** 2026-12-19 → `D-LA-01` | Położenie Launchera na ekranie. **Rozstrzygnięcie:** po lewej stronie ekranu, z wyraźnym odstępem od lewej krawędzi ekranu i od dolnego panelu; nie wyśrodkowany względem ekranu ani panelu; nie przyklejony do krawędzi ani panelu. Wartości odstępów — `LA-Q36` | pytanie dotyczyło rozbieżności między położeniem na planszy a sugestią zakotwiczenia w Visual Baseline (`VB-TBD-04`); rozstrzygnięte decyzją Project Ownera |
| `LA-Q04` | OPEN | Zawartość slotu logo (znak, nazwa, oba) i jego warianty Light/Dark | logo tymczasowe |
| `LA-Q05` | OPEN | Czy oddzielić wizualnie widoki globalne (Wszystkie, Ulubione) od kategorii | brak rozdzielenia na planszy |
| `LA-Q06` | OPEN | Wskaźnik stanu aktywnego nawigacji niezależny od tła (R-08); token tła (`state.selected` czy `surface.raised`) | plansza pokazuje tło, kolor ikony i wagę tekstu, bez weryfikacji |
| `LA-Q07` | OPEN | Wygląd stanów hover, pressed i fokusu klawiatury dla nawigacji, kafli, wierszy i działań | nie pokazane |
| `LA-Q08` | OPEN | Źródło i lista kategorii; kategorie bez aplikacji; aplikacje bez kategorii | plansza pokazuje tylko nazwy |
| `LA-Q09` | OPEN | Co pokazuje środkowa kolumna po wyborze „Wszystkie aplikacje”, „Ulubione” i kategorii; czy widok z planszy jest widokiem domowym | na planszy aktywne „Wszystkie aplikacje”, a treść to Ulubione i Ostatnio używane |
| `LA-Q10` | OPEN | Czy awatar i nazwa użytkownika są interaktywne | brak wskaźnika |
| `LA-Q11` | OPEN | Funkcja przycisku zasilania w lewej kolumnie wobec „Wyłącz komputer” po prawej | dwa elementy o podobnym znaczeniu |
| `LA-Q12` | OPEN | Zachowanie wyszukiwania: miejsce i forma wyników, grupowanie (aplikacje, pliki, ustawienia), stan braku wyników | tylko tekst zastępczy |
| `LA-Q13` | OPEN | Znaczenie „Ctrl + Space” i relacja do klawisza Super | brak opisu na planszy |
| `LA-Q14` | OPEN | Cel „Pokaż wszystkie”; limit liczby kafli; zachowanie przy mniej lub więcej niż 10 ulubionych | jeden stan |
| `LA-Q15` | OPEN | Długie nazwy aplikacji na kaflach | wszystkie etykiety krótkie |
| `LA-Q16` | OPEN | Czy „LibreOffice Writer” w Ostatnio używanych to aplikacja czy dokument; reguły nazewnictwa elementów | ikona dokumentu przy nazwie aplikacji |
| `LA-Q17` | OPEN | Znaczenie pinezki i stan „przypięty” | brak stanu przypiętego na planszy |
| `LA-Q18` | OPEN | Liczba ostatnio używanych elementów, źródło historii, prywatność (czyszczenie, wyłączenie) | trzy przykładowe wiersze |
| `LA-Q19` | OPEN | Rola karty powitalnej: stała, spersonalizowana czy zmienna; interaktywna czy nie; komponent Launchera czy ogólny | tylko jeden stan |
| `LA-Q20` | OPEN | Źródło grafiki karty (stała, powiązana z tapetą, inna) | grafika podobna do tapety |
| `LA-Q21` | OPEN | Zasady tekstu na grafice: przyciemnienie, gwarancja kontrastu, tokeny (relacja z `text.inverse` i `TBD-C05`) | poza zakresem Color System 1.0 |
| `LA-Q22` | OPEN | Token wyróżnienia działań destrukcyjnych (`status.error` czy inny) i forma wyróżnienia (ikona, poświata tła) | brak tokenu „destructive” w Color System |
| `LA-Q23` | OPEN | Potwierdzenie wylogowania i wyłączenia; restart i uśpienie; działania niedostępne | nie pokazane |
| `LA-Q24` | OPEN | Zakres działań sesji w Launcherze wobec Quick Settings (`VB-TBD-09`); duplikat „Ustawienia” w Ulubionych | duplikaty widoczne na planszy |
| `LA-Q25` | OPEN | Czy wyszukiwarka ma dominować także kontrastem, czy tylko położeniem | najsilniejsze wizualnie są karta i kafle |
| `LA-Q26` | OPEN | Rola wewnętrznej powierzchni środkowej kolumny w systemie powierzchni | VS nie przewiduje takiej roli |
| `LA-Q27` | OPEN | Kafle i wiersze na planszy wyglądają na półprzezroczyste, a pole wyszukiwania na wypukłe; VS wymaga nieprzezroczystych raised/inset i pola jako inset | rozbieżność planszy z propozycją Visual Surfaces |
| `LA-Q28` | OPEN | Rola cieni; czytelność głębi bez cieni | brak tokenów Elevation (`VB-TBD-05`) |
| `LA-Q29` | OPEN | Materiał i motyw panelu wobec motywu Launchera (ciemny panel przy jasnym Launcherze) | jedna plansza |
| `LA-Q30` | OPEN | Plansza Dark wariantu A | brak materiału |
| `LA-Q31` | OPEN | Akceptacja podziału na komponenty wspólne, specyficzne, TDE i dane (§7) | klasyfikacja wywnioskowana |
| `LA-Q32` | OPEN | Relacja wariantu A z Visual Baseline §6.3 (propozycja: wyszukiwanie + siatka + opcjonalna strefa dolna): czy wariant A ma zastąpić opis w VB po wyborze wariantu | VB opisuje inny, prostszy układ |
| `LA-Q33` | **RESOLVED** 2026-12-21 → `D-LA-05` | Zakres zmiany szerokości przez użytkownika. **Rozstrzygnięcie:** 20–80% szerokości ekranu; propozycja 20–40% nieprzyjęta | `D-LA-02` dopuszczała zmianę, ale nie określała granic |
| `LA-Q34` | **RESOLVED** 2026-12-21 → `D-LA-08` | Wysokość Launchera i położenie jego górnej krawędzi. **Rozstrzygnięcie:** domyślnie 65% obszaru roboczego, regulowana przez użytkownika; propozycję 75% przyjęto i zastąpiono tego samego dnia. Najmniejsza wysokość i sposób regulacji nieustalone | na planszy ≈ 72% wysokości obrazu (pomiar orientacyjny); decyzje nie obejmują wysokości |
| `LA-Q35` | OPEN — częściowo rozstrzygnięte (`D-LA-05`) | Minimalna i maksymalna szerokość w pikselach (logicznych). Granice procentowe ustala `D-LA-05` | brak w decyzjach i na planszy |
| `LA-Q36` | OPEN — częściowo rozstrzygnięte (`D-LA-07`) | Wartości odstępu od lewej krawędzi ekranu i od panelu (**rozstrzygnięte:** 16 px, `D-LA-07`); czy lewa krawędź Launchera wyrównuje się z panelem lub przyciskiem Start (otwarte) | `D-LA-01` wymaga odstępów; wartości podaje `D-LA-07` |
| `LA-Q37` | OPEN | Definicja „szerokości ekranu” przy wielu monitorach i skalowaniu; sposób zapamiętywania szerokości (wspólna czy per monitor) i właściciel zapisu preferencji | brak w decyzjach i na planszy |
| `LA-Q38` | OPEN | Sposób zmiany szerokości przez użytkownika (element interfejsu, ustawienie, skrót) i jego wygląd | plansza nie pokazuje elementu zmiany rozmiaru |
| `LA-Q39` | OPEN | Czy zawartość wszystkich kolumn pozostaje czytelna przy szerokości domyślnej 33% (`D-LA-04`; pierwotnie 25%) i przy innych szerokościach. Launcher na planszy zajmuje ≈ 87% szerokości ekranu, a domyślnie ma zajmować 33%. Jeśli czytelność ma zostać zachowana przy stałych proporcjach kolumn, trzeba rozstrzygnąć, czy i jak dopasowują się: liczba kolumn i rozmiar kafli, etykiety nawigacji (np. „Wszystkie aplikacje”, „Programowanie”), wiersze Szybkich działań z plakietką skrótu, karta powitalna | plansza pokazuje jeden układ, przy szerokości znacznie większej niż domyślna; decyzje `D-LA-01`…`D-LA-03` nie zawierają wymagania dotyczącego czytelności |

### 9.1 Historia decyzji

| Data | Pytanie | Status | Decyzja |
|---|---|---|---|
| 2026-12-19 | `LA-Q03` | RESOLVED | `D-LA-01` — położenie po lewej stronie ekranu (§2.6) |
| 2026-12-19 | `LA-Q01` | częściowo rozstrzygnięte | `D-LA-02` — domyślna szerokość 25% ekranu, zmienialna przez użytkownika (§2.6) |
| 2026-12-19 | — | zatwierdzone | `D-LA-03` — proporcje kolumn 22% / 55% / 23%; wcześniej orientacyjny pomiar [I] (§2.6) |
| 2026-12-19 | `LA-Q33`…`LA-Q39` | OPEN (nowe) | pytania wynikające z `D-LA-01`…`D-LA-03` |
| 2026-12-19 | `LA-Q39` | OPEN (bez zmian) | korekta zapisu po audycie Codexa (F-02): z opisu `D-LA-02` usunięto niepotwierdzone zdanie „Zmiana szerokości nie może naruszać czytelności ani struktury trzech kolumn”. Czytelność pozostaje kwestią otwartą `LA-Q39`. Treść `D-LA-01`…`D-LA-03` bez zmian |
| 2026-12-21 | `LA-Q01`, `LA-Q33`, `LA-Q34` | RESOLVED | `D-LA-04`, `D-LA-05`, `D-LA-08` — szerokość 33%, zakres 20–80%, wysokość 65% regulowana (§2.6.1) |
| 2026-12-21 | `LA-Q35`, `LA-Q36` | częściowo rozstrzygnięte | `D-LA-05` (granice procentowe), `D-LA-07` (odstępy 16 px) |
| 2026-12-21 | — | zatwierdzone | `D-LA-06` (kolumny 12/63/25, zastępuje `D-LA-03`), `D-LA-09` (kolejność nawigacji), `D-LA-10` (kategorie przełączane najechaniem), `D-LA-11` (`surface.overlay`) |
| 2026-12-31 | — | synchronizacja dokumentu | nadanie identyfikatorów `D-LA-04`…`D-LA-11` decyzjom z odbioru Launchera A; `D-LA-02` i `D-LA-03` oznaczone jako częściowo zastąpione; ich pierwotna treść zachowana (§2.6) |

## 10. Gotowość do dalszego projektowania

| Obszar | Gotowość | Komentarz |
|---|---|---|
| Struktura i kompozycja | **wysoka** | trzy kolumny, kolejność sekcji i ich zawartość są jednoznaczne |
| Inwentarz elementów | **wysoka** | wszystkie elementy wstępnej listy zlecenia potwierdzone na planszy; dodatkowo: plakietki skrótów, łącze „Pokaż wszystkie”, pinezka, czas względny, szewron |
| Hierarchia wizualna | średnia | czytelna; napięcie między wyszukiwarką a kartą (`LA-Q25`) |
| Materiały i powierzchnie | średnia | kierunek zgodny z Soft Glass; brak wariantu Opaque (`TBD-G01`), rozbieżności z VS (`LA-Q26`, `LA-Q27`), brak tokenów cieni |
| Stany interakcji | **niska** | widoczny tylko stan aktywny nawigacji i przycisku Start |
| Light / Dark | **niska** | tylko jeden motyw (`LA-Q30`) |
| Zachowanie (wyszukiwanie, nawigacja, dane) | **niska** | plansza statyczna; kluczowe pytania `LA-Q09`, `LA-Q12`, `LA-Q17` |
| Położenie i rozmiar | średnia | położenie, szerokość domyślna i jej zakres, odstępy, wysokość i proporcje kolumn zatwierdzone (§2.6); otwarte: granice w pikselach, wiele monitorów, sposób zmiany rozmiaru, wyrównanie z panelem (`LA-Q35`…`LA-Q38`) |
| Responsywność | **niska** | `LA-Q02`, `LA-Q39`: czytelność zawartości przy szerokości domyślnej nie jest opisana |
| Granica TuxonUI / TDE | średnia | klasyfikacja zgodna z D-16; wymaga potwierdzenia (`LA-Q31`) |

**Podsumowanie.** Wariant A jest kompletny jako **koncepcja kompozycyjna**: można go użyć do dalszego projektowania układu i inwentarza komponentów. Nie jest gotowy jako specyfikacja komponentu. Przed specyfikacją potrzebne są: plansza Dark, wariant Opaque Surface, opis stanów interakcji i zachowania wyszukiwania oraz decyzje `LA-Q09`, `LA-Q11`/`LA-Q24`, `LA-Q32` i `LA-Q39`. Położenie Launchera (`LA-Q03`) zostało rozstrzygnięte decyzją `D-LA-01`. Poza decyzjami `D-LA-01`…`D-LA-03` dokument niczego nie rozstrzyga.
