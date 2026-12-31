# Wdrożenie zasady spójności wizualnej `D-VC-01` — raport

Data: 2026-12-31. Podstawa: decyzja Michała Mazura (Project Owner) z 2026-12-31.
Zadanie wyłącznie dokumentacyjne: bez zmian w kodzie, tokenach i licencjach.

## 1. Utworzone i zmienione dokumenty

| Dokument | Zmiana |
|---|---|
| `docs/design-language/VISUAL-CONSISTENCY-PRINCIPLE.md` | **nowy**: jedyny dokument nadrzędny zasady `D-VC-01` |
| `docs/audits/VISUAL-CONSISTENCY-ADOPTION-REPORT.md` | **nowy**: ten raport |
| `README.md` | sekcja „Visual consistency principle”; TDL opisany jako niezależny od technologii standard, a TuxonUI jako jego implementacja referencyjna; wiersz roadmapy dla Cross-Toolkit Visual Integration; odnośnik w spisie dokumentacji |
| `docs/README.md` | pozycja zasady w „Design language” i pozycja tego raportu w „Audits” |

Treść zasady jest tylko w dokumencie nadrzędnym. Dokumentacja projektowa M55 i instrukcje dla wykonawców w projektach Tuxona się do niego odwołują i nie powielają jego treści.

## 2. Zarejestrowane decyzje

| ID | Decyzja |
|---|---|
| **`D-VC-01`** | spójność wizualna Tuxona jest nienaruszalną zasadą projektową: podział TDL, TuxonUI i Cross-Toolkit Visual Integration; poziomy LEVEL 1–3; 12 zasad architektonicznych; odstępstwa tylko za zgodą Michała Mazura |

**Kierunek architektury M55** (zatwierdzony przez Project Ownera 2026-12-31, w ogólnym zarysie):
- tokeny w JSON są jedynym źródłem prawdy;
- generator i współdzielona biblioteka C++ udostępniają tokeny QML jako typowane API tylko do odczytu;
- TuxonUI dostarcza własny styl Qt Quick Controls 2 oraz bibliotekę komponentów;
- moduły są rozdzielone: fundamenty, styl i komponenty.

Pozostałe decyzje M55 nie są jeszcze zatwierdzone.

**Numeracja.** `D-VC-01` stosuje istniejący schemat decyzji z prefiksem obszaru (`D-LA-xx`, `D-INT-xx`). Nie koliduje z numerowanymi decyzjami Color System (`D-1`…`D-23`).

## 3. Roadmapa

- Dodany etap **„TuxonUI — Cross-Toolkit Visual Integration”**, **po M55**:
  - motywy GTK2, GTK3 i GTK4;
  - styl Qt Widgets;
  - integracja libadwaita;
  - wspólne motywy ikon i kursorów;
  - integracja z TDE Appearance Service;
  - aplikacje Flatpak;
  - dekoracje okien w granicach ograniczeń technologii;
  - testy spójności wizualnej.
- Etap jest wpisany w dokumencie nadrzędnym (§8) i w `README.md`.
- Status: zaplanowany, niezatwierdzony do realizacji. Numeru etapu nie nadano, bo M56 i M57 w `README.md` mają już przypisany zakres.

## 4. Obowiązek weryfikacji zgodności

Dokument nadrzędny (§7) nakłada na każdego wykonawcę zadania dotyczącego interfejsu obowiązki: weryfikację zgodności z TDL i TuxonUI, podanie poziomu integracji oraz uzyskanie zgody Michała Mazura na każde odstępstwo. Żaden wykonawca nie może uchylić zasady ani zatwierdzić odstępstwa. Instrukcje dla wykonawców w projektach Tuxona odsyłają do dokumentu nadrzędnego, a raporty etapów M55 zawierają weryfikację zgodności.

## 5. Potencjalne konflikty z istniejącą dokumentacją

| Nr | Konflikt | Stan w chwili wdrożenia |
|---|---|---|
| K-1 | Zasada 6 („Light podstawowym kierunkiem”) a Color System D-4 („żaden tryb nie jest drugiej kategorii”) | spójne przy odczycie: Light jest kierunkiem projektowym i fallbackiem (D-11, D-20), a Dark ma równoważną funkcjonalność; prośba o potwierdzenie przez PO |
| K-2 | Zasady Tuxon Desktop dopuszczają Qt Widgets, a LEVEL 1 wymaga pełnej zgodności z TuxonUI, które w M55 jest wyłącznie QML | do decyzji PO |
| K-3 | Aplikacje LEVEL 1 zbudowane dziś w Qt Widgets (Software Center, Classroom Manager, Welcome) | do czasu migracji nie spełniają w pełni LEVEL 1; plan migracji wymaga osobnej decyzji |
| K-4 | Zasady Tuxon Desktop definiują poziomy jakości efektów (Full, Balanced, Performance, Minimal), a TDL warianty Adaptive Glass (Opaque, Tinted, Full Glass) i Resolved Effects | brak zdefiniowanego mapowania |
| K-5 | Zasada 10 odsyła do zatwierdzonej polityki typograficznej, a w TuxonUI nie ma opublikowanego dokumentu typografii. PO potwierdził 2026-12-31 Selawik jako zamiennik Segoe UI z fallbackiem Noto Sans | do publikacji specyfikacji typografii; do tego czasu obowiązuje decyzja PO |
| K-6 | Opis Launchera A w TuxonUI (`D-LA-02`: 25%, `D-LA-03`: 22/55/23) różni się od późniejszych decyzji odbioru Launchera A | potrzebna aktualizacja dokumentu za zgodą PO |
| K-7 | `README.md` zapowiada komponenty `Tuxon*` (z prefiksem), a propozycja M55 zakłada nazwy bez prefiksu | nazewnictwo komponentów niezatwierdzone |
| K-8 | `README.md` podaje status „M54 — Foundation”, a M55 jest w toku | do aktualizacji |
| K-9 | TDL obejmuje dekoracje okien. Tuxon Desktop używa dekoracji po stronie kompozytora, a GTK4 z libadwaita i część aplikacji rysują własne (CSD) | ograniczenie LEVEL 3, do jawnego opisania w etapie cross-toolkit |

**Aktualizacja 2026-12-31:** Michał Mazur rozstrzygnął K-1…K-9. Rozstrzygnięcia są w [dokumencie nadrzędnym, §10](../design-language/VISUAL-CONSISTENCY-PRINCIPLE.md#10-rozstrzygnięcia-wdrożeniowe-michał-mazur-2026-12-31), a ich wykonanie opisuje [raport zamknięcia](VISUAL-CONSISTENCY-CLOSEOUT-REPORT.md).

Visual Baseline 1.0 pozostaje PROPOZYCJĄ. Dokument nadrzędny (§6) wiąże zgodność wyłącznie z decyzjami zatwierdzonymi i niczego nie zatwierdza.

## 6. Otwarte kwestie techniczne (etap cross-toolkit, poza M55)

1. **Publikacja preferencji przez Tuxon Desktop.** Aplikacje GTK, libadwaita i Electron odczytują motyw przez XDG Desktop Portal. Publikacja preferencji i TDE Appearance Service nie są jeszcze wdrożone (`TBD-M01`), a to warunek LEVEL 2 i LEVEL 3.
2. **Kolor akcentu w libadwaita.** Akcent systemowy jest prawdopodobnie odwzorowywany na stałą paletę akcentów libadwaita, więc Tuxon Blue byłby przybliżony. Do weryfikacji na wersji z Debiana 13; jeśli się potwierdzi, opisać jako zgodność częściową.
3. **Licencja motywów GTK i stylu Qt Widgets.** Macierz PO-2 ich nie obejmuje: arkusze CSS i zasoby motywu wymagają decyzji, a styl Qt Widgets jako kod biblioteki prawdopodobnie LGPL-3.0-or-later.
4. **Flatpak.** Motywy GTK wymagają rozszerzeń Flatpak; libadwaita ignoruje motywy.
5. **Ikony i kursory:** zestaw nierozstrzygnięty (`VB-TBD-03`).
6. **Fonty.** Inne toolkity widzą Selawik tylko przez Fontconfig, więc potrzebny jest alias `Segoe UI → Selawik` i pakiet fontu.
7. **Stany kontrolek.** Mapowanie stan kontrolki → token trzeba zapisać w dokumentacji komponentów (TDL), a nie tylko w stylu QML, żeby inne toolkity mogły je odtworzyć.

**Zatwierdzony kierunek architektury M55 nie stwarza przeszkód blokujących** przyszłą integrację. Generator tokenów trzeba zbudować tak, żeby można było dodać inne formaty wyjściowe bez zmiany odczytu i walidacji JSON. To warunek sposobu realizacji M55, a nie rozszerzenie jego zakresu.

## 7. Zakres M55

**Zakres M55 nie został rozszerzony.**
- Nie dodano komponentów, etapów ani kryteriów odbioru produktu.
- Jedynym dodatkiem jest wymagana przez `D-VC-01` weryfikacja zgodności w raportach etapów.
- Integracja cross-toolkit jest osobnym etapem po M55.
- Nie zmieniano kodu aplikacji ani wartości tokenów. Nie implementowano integracji GTK i nie instalowano pakietów.

## 8. Walidacja

| Sprawdzenie | Wynik |
|---|---|
| `reuse lint` 6.3.0 | **PASS**: wszystkie pliki z prawami i licencją; nowe dokumenty objęte istniejącą regułą `docs/**/*.md` |
| Odnośniki i kotwice w nowych i zmienionych dokumentach | **PASS** |
| Walidator tokenów | **PASS**: 13 PASS, 0 FAIL |
| Testy walidatora | **PASS**: 52 z 52 |
| Pliki tokenów i Color System | bez zmian |
