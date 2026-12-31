# Zamknięcie wdrożenia zasady spójności wizualnej `D-VC-01` — raport

Data: 2026-12-31. Podstawa: rozstrzygnięcia Michała Mazura (Project Owner) z 2026-12-31.
Poprzedni raport: [wdrożenie zasady](VISUAL-CONSISTENCY-ADOPTION-REPORT.md).

Zakres:
- zadanie dokumentacyjne;
- bez zmian w kodzie i wartościach tokenów;
- bez zmian licencji;
- bez rozpoczynania M55.1.

Publikacja jest autoryzowana warunkowo, po pozytywnej niezależnej weryfikacji.

**Stan w chwili commitu: przekazane do niezależnej weryfikacji. Ten raport nie jest deklaracją PASS.**

## 1. Rozstrzygnięcia K-1…K-9

Rozstrzygnięcia zapisano w [dokumencie nadrzędnym, §10](../design-language/VISUAL-CONSISTENCY-PRINCIPLE.md#10-rozstrzygnięcia-wdrożeniowe-michał-mazur-2026-12-31).

| Nr | Rozstrzygnięcie PO | Wykonanie |
|---|---|---|
| K-1 | Light podstawowym kierunkiem projektowym; Dark pełnoprawny i równorzędny; tryb System zachowany | zasada 6 w §5 dokumentu nadrzędnego; odwołanie do Color System D-4 |
| K-2 | bez całkowitego zakazu Qt Widgets; cel: zgodność wizualna z TDL; Qt 6/QML podstawową technologią; ograniczenia zależności Tuxon Desktop bez zmian | §4 (LEVEL 1) i zasada 12 w §5 |
| K-3 | bez przepisywania działających aplikacji z powodu Qt Widgets; migracja kontrolowana i stopniowa; każda osobno zatwierdzana | §4 (LEVEL 1) |
| K-4 | rozstrzygnięcie w decyzji M55 o efektach | **mapowania nie ustalono** |
| K-5 | specyfikacja typografii w decyzji M55 o typografii; obowiązują dotychczasowe decyzje, w tym Selawik zamiast Hindoe UI | zasada 10 w §5 |
| K-6 | synchronizacja Launchera A z zatwierdzonymi decyzjami, z zachowaniem historii | §2 tego raportu |
| K-7 | nazewnictwo komponentów przed implementacją komponentów; bez decyzji wykonawcy | README nie zapowiada już prefiksu `Tuxon*`. **Decyzji nie podjęto** |
| K-8 | aktualizacja statusu w README i indeksach; M55 w toku | `README.md` (status, roadmapa), `docs/README.md` (obszar `architecture/`) |
| K-9 | ograniczenia CSD w etapie Cross-Toolkit Visual Integration; bez implementacji | §8 dokumentu nadrzędnego (zakres etapu) |

## 2. Synchronizacja Launchera A (K-6)

[Opis Launchera A](../design-language/components/LAUNCHER-APP-CENTER.md) opierał się na decyzjach `D-LA-01`…`D-LA-03` z 2026-12-19. Project Owner podjął późniejsze decyzje 2026-12-21, przy odbiorze Launchera A w Tuxon Desktop. Ich źródłem są zapisy odbioru, a nie wartości w kodzie.

Identyfikatory nadano jako czynność porządkową zaakceptowaną przez Project Ownera. Każdy wpis w [§2.6.1 dokumentu Launchera](../design-language/components/LAUNCHER-APP-CENTER.md#261-decyzje-z-odbioru-launchera-a-2026-12-21) ma:
- treść;
- podstawę zatwierdzenia;
- rodzaj dokumentu źródłowego;
- decyzję zastępowaną;
- stan weryfikacji.

| ID | Decyzja | Zastępuje | Stan |
|---|---|---|---|
| `D-LA-04` | szerokość domyślna 33% ekranu | 25% z `D-LA-02` | potwierdzone w źródle |
| `D-LA-05` | zakres szerokości 20–80% ekranu | propozycja 20–40% | potwierdzone w źródle |
| `D-LA-06` | kolumny 12% / 63% / 25%, niezmienne przy każdej szerokości | 22/55/23 z `D-LA-03`; pośrednie 16/64/20 | potwierdzone w źródle |
| `D-LA-07` | odstępy 16 px od lewej krawędzi i od panelu; bez wyśrodkowania w pionie | — | potwierdzone w źródle |
| `D-LA-08` | wysokość domyślna 65% obszaru roboczego; użytkownik może ją zmieniać | 75%, zatwierdzone wcześniej tego samego dnia | potwierdzone w źródle |
| `D-LA-09` | kolejność nawigacji: Ulubione, Wszystkie aplikacje, kategorie | kolejność z planszy | potwierdzone w źródle |
| `D-LA-10` | kategorie przełączane najechaniem kursorem | — | kategorie potwierdzone; **objęcie tym zachowaniem „Wszystkie aplikacje” i „Ulubione” wymaga weryfikacji** |
| `D-LA-11` | tło Launchera: rola `surface.overlay` | — | potwierdzone w źródle |

Zasady synchronizacji:
- `D-LA-02` i `D-LA-03` oznaczono jako częściowo zastąpione, z pierwotną treścią. Historia jest w §2.2, §2.6 i §9.1 dokumentu Launchera.
- Rozwiązań implementacyjnych i wartości tymczasowych nie wpisano jako decyzji. Dotyczy to:
  - sposobu zmiany rozmiaru, w tym przeciągania górnej krawędzi;
  - najmniejszej wysokości;
  - uchwytu;
  - progów adaptacji;
  - zapisu dla wielu monitorów;
  - rozmiarów.
- Przy ponownym przeglądzie źródeł poprawiono dwa wcześniejsze zapisy, które przedstawiały rozwiązania implementacyjne jako decyzje:
  - przeciąganie górnej krawędzi w `D-LA-08`;
  - zakres najechania w `D-LA-10`.

## 3. Zmodyfikowane dokumenty (TuxonUI)

| Dokument | Zmiana |
|---|---|
| `docs/design-language/VISUAL-CONSISTENCY-PRINCIPLE.md` | **nowy**, z rozstrzygnięciami K-1…K-9 (§4, §5, §6, §8, §10) |
| `docs/design-language/components/LAUNCHER-APP-CENTER.md` | synchronizacja K-6 (§2) |
| `docs/audits/VISUAL-CONSISTENCY-ADOPTION-REPORT.md` | **nowy**, w wersji publicznej |
| `docs/audits/VISUAL-CONSISTENCY-CLOSEOUT-REPORT.md` | **nowy**: ten raport |
| `README.md` | zasada `D-VC-01`; status M55 w toku; roadmapa; nazewnictwo komponentów nierozstrzygnięte; opis Launchera A |
| `docs/README.md` | pozycja zasady; status obszaru `architecture/`; opis Launchera A; pozycje obu raportów |

Odpowiadające zmiany w dokumentacji wewnętrznej projektu są w niej opisane. Ten raport ich nie powiela.

## 4. M55: wymagania wynikające z `D-VC-01`

- **Mapowanie stan → token.** Kryterium odbioru każdego komponentu M55 obejmuje tabelę **stan komponentu → token semantyczny**:
  - stany normal, hover, pressed, focus i disabled oraz stany właściwe dla komponentu;
  - w komórkach wyłącznie nazwy tokenów semantycznych;
  - tabela jest dokumentacją TDL niezależną od technologii, możliwą do wykorzystania przez przyszłe implementacje Qt Widgets i GTK.

  Wymaganie nie projektuje komponentów i nie dodaje wartości tokenów.
- **Kolejność decyzji.** Plan M55 poprawiono tak, że decyzje o typografii i o tokenach niekolorowych, w zakresie potrzebnym fundamentom biblioteki, zapadają przed implementacją zależnych fundamentów. **Tych decyzji nie podjęto.**

## 5. Publikacja (TuxonUI)

| Pozycja | Wartość |
|---|---|
| Repozytorium | `TuxonLabs/TuxonUI` (publiczne) |
| Gałąź | `docs/visual-consistency-principle` z `main` (`7e5c8d9`) |
| Commit 1 | `docs: synchronize Launcher A specification with approved decisions`: `docs/design-language/components/LAUNCHER-APP-CENTER.md` |
| Commit 2 | `docs: establish Tuxon visual consistency principle`: `docs/design-language/VISUAL-CONSISTENCY-PRINCIPLE.md`, `docs/audits/VISUAL-CONSISTENCY-ADOPTION-REPORT.md`, `docs/audits/VISUAL-CONSISTENCY-CLOSEOUT-REPORT.md`, `README.md`, `docs/README.md` |
| Cel | PR do `main`; bez automatycznego scalenia |
| Wykluczone | dokumentacja wewnętrzna M55, pełne wersje robocze raportów, materiały prywatnych repozytoriów, lokalne materiały referencyjne poza Git |

Gałęzi nie usunięto. `docs/color-system-1.0` i `docs/launcher-app-center` są scalone z `main` i przeznaczone do ewentualnego usunięcia na podstawie osobnej decyzji.

Identyfikatory commitów, adres PR i wynik niezależnej weryfikacji podaje raport końcowy przekazany Project Ownerowi. Commit nie może zawierać własnego identyfikatora.

## 6. Wyniki kontroli wykonawcy

| Kontrola | Wynik |
|---|---|
| `reuse lint` (REUSE 3.3) | wszystkie pliki z informacją o prawach i licencji, 0 błędów |
| walidator tokenów | PASS = 13, WARNING = 0, FAIL = 0 |
| testy walidatora | 52/52 OK |
| `git diff --check` | brak błędów białych znaków |
| odnośniki i kotwice w zmienionych dokumentach | wszystkie rozwiązywalne |
| zmiany kodu | brak; zmieniono wyłącznie pliki Markdown |
| wartości tokenów i pliki Color System | bez zmian |
| licencje (`LICENSES/`, `REUSE.toml`, polityka licencyjna) | bez zmian; licencje PO-2 nie zostały cofnięte |
| materiały prywatne w zmienionych plikach | brak ścieżek systemowych, odwołań do prywatnych repozytoriów i dokumentów, identyfikatorów wewnętrznych eksperymentów i szczegółów organizacji pracy |
| konkurencyjne kopie standardu | brak |
| reguły pozwalające wykonawcom zatwierdzać odstępstwa | brak; jedyna reguła tego typu to zakaz (§7 dokumentu nadrzędnego) |

Wyniki są kontrolą wykonawcy, a nie audytem. Obowiązuje niezależna weryfikacja.

## 7. Kwestie otwarte

1. Weryfikacja zakresu `D-LA-10` dla pozycji „Wszystkie aplikacje” i „Ulubione” (§2).
2. Otwarte decyzje M55, w tym efekty (K-4), typografia (K-5) i tokeny niekolorowe, które według poprawionego planu trzeba rozstrzygnąć przed implementacją fundamentów.
3. Nazewnictwo komponentów (K-7), przed implementacją komponentów.
4. Plany migracji istniejących aplikacji Qt Widgets (K-3), każdy osobno.
5. Kwestie techniczne etapu Cross-Toolkit z [raportu wdrożenia, §6](VISUAL-CONSISTENCY-ADOPTION-REPORT.md#6-otwarte-kwestie-techniczne-etap-cross-toolkit-poza-m55).
6. Usunięcie scalonych gałęzi, na podstawie osobnej decyzji.

## 8. Zakres M55

**Zakres M55 nie został rozszerzony.**
- Dodano jedynie wymaganie dokumentacyjne dotyczące mapowania stanów, które wynika z warunku zatwierdzonej architektury.
- Korekta kolejności decyzji nie dodaje etapów ani komponentów.
- M55.1 nie rozpoczęto.
- Żadnej decyzji M55 nie zatwierdzono w imieniu Project Ownera.
- Nie implementowano biblioteki ani integracji GTK.
