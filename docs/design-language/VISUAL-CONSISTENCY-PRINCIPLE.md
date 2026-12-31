# Zasada spójności wizualnej Tuxona

**Identyfikator decyzji:** `D-VC-01`
**Status:** **ZATWIERDZONE — WIĄŻĄCE**
**Data:** 2026-12-31
**Decyzja:** Michał Mazur (Project Owner)
**Zakres:** cały ekosystem Tuxon: Tuxon Desktop, aplikacje Tuxona, integracja aplikacji innych technologii
**Rola dokumentu:** jedyny dokument nadrzędny tej zasady. Inne repozytoria i instrukcje dla wykonawców **odwołują się** do niego i nie powielają jego treści.

## 1. Decyzja

> **Spójność wizualna Tuxona jest nienaruszalną zasadą projektową.**

To nie jest sugestia, preferencja ani zalecenie opcjonalne. Jest to obowiązujący standard architektoniczny i projektowy.

## 2. Zasada nadrzędna

- **Jedno środowisko.** Tuxon jest jednym, spójnym wizualnie środowiskiem, niezależnie od technologii, w której zbudowano poszczególne aplikacje. Użytkownik nie może mieć wrażenia, że korzysta ze zbioru przypadkowych aplikacji z różnych środowisk graficznych.
- **Kierunek strategiczny (bez zmian):** desktop nowej generacji, który użytkownik Windowsa rozumie intuicyjnie, ale którego wygląd i jakość wykonania wykraczają poza dzisiejsze standardy.
- **Własna tożsamość.** Spójność nie oznacza kopiowania wyglądu Windowsa ani macOS.

## 3. Podział odpowiedzialności

| Warstwa | Rola | Czym nie jest |
|---|---|---|
| **Tuxon Design Language (TDL)** | nadrzędny, niezależny od technologii standard wizualny ekosystemu (§3.1) | biblioteką ani implementacją |
| **TuxonUI** | referencyjna, natywna implementacja TDL w Qt 6/QML: komponenty, styl, publiczne API dla Tuxon Desktop i aplikacji Tuxona | źródłem decyzji projektowych, które należą do TDL |
| **Cross-Toolkit Visual Integration** | docelowa warstwa integracji wizualnej aplikacji w innych technologiach (style, motywy, mechanizmy platformowe) | drugą biblioteką natywną ani alternatywnym środowiskiem graficznym |

### 3.1 Zakres TDL

- kolorystyka i kolory akcentu;
- typografia;
- ikonografia;
- geometria i zaokrąglenia;
- marginesy i odstępy;
- hierarchia powierzchni;
- wygląd i zachowanie komponentów;
- dekoracje okien;
- animacje i efekty;
- dostępność;
- zasady interakcji z użytkownikiem.

Dokumenty TDL są w tym repozytorium (`docs/design-language/`). To, że TDL leży w repozytorium TuxonUI, nie czyni go częścią implementacji. TDL obowiązuje każdą technologię.

## 4. Poziomy integracji wizualnej

| Poziom | Zakres | Wymaganie |
|---|---|---|
| **LEVEL 1 — NATIVE** | Tuxon Desktop, Tuxon System Monitor, przyszłe Tuxon Control Center, Tuxon Software Center, Classroom Manager, pozostałe natywne aplikacje Tuxona | **pełna zgodność** z obowiązującymi standardami TDL i TuxonUI. W aplikacjach Qt Widgets docelowym warunkiem jest zgodność wizualna z TDL (§10, K-2). Działających aplikacji nie przepisuje się wyłącznie dlatego, że używają Qt Widgets: migracja jest kontrolowana i stopniowa, a każda wymaga osobnego zatwierdzenia (§10, K-3) |
| **LEVEL 2 — INTEGRATED** | Qt5 Widgets, Qt6 Widgets, GTK2, GTK3, GTK4 bez libadwaita | **maksymalna możliwa spójność** z TuxonUI przez dedykowane style, motywy i mechanizmy integracji |
| **LEVEL 3 — COMPATIBLE** | GTK4 z libadwaita, Electron, aplikacje z własnym renderowaniem, inne aplikacje ograniczające zewnętrzne motywowanie | **największa spójność osiągalna** przy zachowaniu stabilności, dostępności, bezpieczeństwa i funkcjonalności |

Zasady dla LEVEL 3:

1. Niestabilne obejścia nie są domyślnym mechanizmem integracji.
2. Nie planuje się utrzymywania forka libadwaita.
3. Ograniczenia technologiczne dokumentuje się jawnie.
4. Częściowa zgodność nie jest przedstawiana jako pełna.

## 5. Obowiązujące zasady architektoniczne

| Nr | Zasada | Związek z istniejącymi decyzjami |
|---|---|---|
| 1 | Jedno źródło prawdy dla tokenów projektowych | Color System D-15 (JSON jako źródło prawdy) |
| 2 | Zakaz nieuzasadnionego duplikowania tokenów | D-5, D-6 |
| 3 | Jedno centralne źródło systemowych preferencji wyglądu: **TDE Appearance Service** | D-19, D-23 |
| 4 | Integracja z aplikacjami zewnętrznymi przez mechanizmy platformowe, w szczególności XDG Desktop Portal | D-23, [COLOR-SYSTEM §5.5](color/COLOR-SYSTEM.md#55-publikacja-motywu-wynikowego-dla-aplikacji-zewnętrznych) |
| 5 | Obsługa Light, Dark i System | D-11, D-20 |
| 6 | Light pozostaje podstawowym kierunkiem projektowym. Dark jest pełnoprawnym, równorzędnym motywem; tryb System jest zachowany (§10, K-1) | D-4, D-11 (kolejność prac), D-20 (fallback `light`) |
| 7 | Niebieski pozostaje podstawowym kolorem akcentu | D-2 |
| 8 | Adaptive Glass z obowiązkowym wariantem Opaque fallback, według zatwierdzonego kontraktu | D-17, D-18, [ADAPTIVE-GLASS](color/ADAPTIVE-GLASS.md) |
| 9 | Użytkownik może wyłączyć efekty wizualne | D-18 (User Preferences) |
| 10 | Zachowana jest wcześniej zatwierdzona polityka typograficzna | decyzja PO o kroju Selawik (zamiast Hindoe UI); uzupełnienie specyfikacji w ramach M55 (§10, K-5) |
| 11 | Rdzeń TuxonUI i TDE nie zależy od GTK | D-16 |
| 12 | Qt 6/QML pozostaje podstawową technologią natywnych interfejsów Tuxona. Qt Widgets nie jest zakazany; warunkiem docelowym jest zgodność wizualna z TDL. Zatwierdzone ograniczenia zależności TDE pozostają bez zmian (§10, K-2) | — |

**Spójność wizualna nie może być osiągana kosztem dostępności, bezpieczeństwa ani stabilności aplikacji.**

## 6. Co jest wiążące

Zasada `D-VC-01` wymaga zgodności z **obowiązującymi** standardami TDL i TuxonUI:

| Status dokumentu lub pozycji | Znaczenie dla zgodności |
|---|---|
| decyzje zatwierdzone (np. Color System D-1…D-23, decyzje Launchera A `D-LA-xx` w brzmieniu obowiązującym, §2.6 jego dokumentu) | **wiążące** |
| PROPOZYCJA (np. Visual Baseline 1.0) | kierunek odniesienia; wiążąca dopiero po akceptacji Project Ownera |
| pozycje otwarte (`TBD`, `VB-TBD`, `LA-Q`) | niewiążące; rozwiązania tymczasowe muszą być jawnie oznaczone jako tymczasowe |

Ten podział nie jest nową regułą. Wynika ze statusów nadanych istniejącym dokumentom. `D-VC-01` nie zatwierdza żadnej propozycji.

## 7. Obowiązki przy zadaniach dotyczących interfejsu

Dotyczy każdego zadania, które tworzy lub zmienia interfejs graficzny w ekosystemie Tuxon, niezależnie od wykonawcy.

1. **Weryfikacja zgodności.** Przed zakończeniem zadania wykonawca sprawdza zgodność z obowiązującymi standardami TDL i TuxonUI (§6) i opisuje wynik w raporcie zadania.
2. **Poziom integracji.** Raport podaje poziom (§4) dotkniętego elementu. Dla LEVEL 2 i LEVEL 3 podaje osiągnięty zakres spójności i jego ograniczenia.
3. **Odstępstwa** wymagają:
   - jawnego uzasadnienia (dlaczego, czego dotyczą, jak długo);
   - **zgody Michała Mazura**;
   - zapisu decyzji w dokumentacji właściwego projektu.
   Do czasu zgody odstępstwa się nie wprowadza.
4. **Wykonawca nie może** uchylać tej zasady ani zatwierdzać odstępstw.
5. Zasada nie unieważnia innych wymagań: dostępności, bezpieczeństwa, wydajności i licencji.

## 8. Roadmapa

| Etap | Zakres | Stan |
|---|---|---|
| **M55 — TuxonUI Component Library** | natywna biblioteka Qt 6/QML (LEVEL 1) | w toku; zakresu nie rozszerza ta decyzja |
| **TuxonUI — Cross-Toolkit Visual Integration** | motywy GTK2, GTK3 i GTK4; styl Qt Widgets; integracja libadwaita; wspólne motywy ikon i kursorów; integracja z TDE Appearance Service; integracja aplikacji Flatpak; dekoracje okien z uwzględnieniem ograniczeń technologii, w tym dekoracji rysowanych przez aplikacje (CSD, §10, K-9); testy spójności wizualnej aplikacji | **zaplanowany po M55**; niezatwierdzony do realizacji; numer etapu do ustalenia |

## 9. Powiązane dokumenty

- [Tuxon Color System 1.0](color/COLOR-SYSTEM.md), w tym kontrakt trybów motywu (§5)
- [Adaptive Glass](color/ADAPTIVE-GLASS.md)
- [Visual Baseline 1.0](VISUAL-BASELINE.md) (PROPOZYCJA)
- [Raport wdrożenia zasady](../audits/VISUAL-CONSISTENCY-ADOPTION-REPORT.md)
- [Raport zamknięcia wdrożenia](../audits/VISUAL-CONSISTENCY-CLOSEOUT-REPORT.md)
- [Polityka licencyjna](../LICENSING-POLICY.md)

## 10. Rozstrzygnięcia wdrożeniowe (Michał Mazur, 2026-12-31)

Rozstrzygnięcia kwestii K-1…K-9 z [raportu wdrożenia](../audits/VISUAL-CONSISTENCY-ADOPTION-REPORT.md#5-potencjalne-konflikty-z-istniejącą-dokumentacją). Nie zmieniają decyzji `D-VC-01`; doprecyzowują jej stosowanie.

| Nr | Rozstrzygnięcie |
|---|---|
| K-1 | Light pozostaje podstawowym kierunkiem projektowym. Dark jest pełnoprawnym, równorzędnym motywem (zgodnie z Color System D-4). Tryb System jest zachowany |
| K-2 | Qt Widgets nie jest zakazany. Warunkiem docelowym jest zgodność wizualna z TDL. Qt 6/QML pozostaje podstawową technologią natywnych interfejsów. Zatwierdzone ograniczenia zależności TDE się nie zmieniają |
| K-3 | Działających aplikacji nie przepisuje się wyłącznie dlatego, że używają Qt Widgets. Migracja jest kontrolowana i stopniowa; każda wymaga osobnego zatwierdzenia |
| K-4 | Mapowanie poziomów jakości efektów na warianty Adaptive Glass zostanie rozstrzygnięte w decyzji M55 dotyczącej efektów. Do tego czasu mapowanie nie jest ustalone |
| K-5 | Specyfikację typografii uzupełnia się w ramach decyzji M55 dotyczącej typografii. Obowiązują dotychczasowe decyzje dotyczące fontów, w tym Selawik zamiast Hindoe UI |
| K-6 | Opis Launchera A w TuxonUI zsynchronizowano z decyzjami zatwierdzonymi przy jego odbiorze, z zachowaniem historii decyzji zastąpionych ([Launcher A, §2.6](components/LAUNCHER-APP-CENTER.md#26-zatwierdzone-decyzje)). Wartości tymczasowe z implementacji nie są decyzjami |
| K-7 | Nazewnictwo komponentów zostanie rozstrzygnięte przed implementacją właściwych komponentów. Do tego czasu nie jest ustalone |
| K-8 | Informacje o statusie projektu w README i indeksach zaktualizowano: M55 jest w toku |
| K-9 | Ograniczenia dekoracji okien rysowanych przez aplikacje (CSD) uwzględnia etap Cross-Toolkit Visual Integration. Na obecnym etapie bez implementacji |
