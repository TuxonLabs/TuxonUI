# TuxonUI — roadmapa M55 i dalsze etapy

**Wersja:** 1.0 (2026-12-31)
**Status:** plan **ZATWIERDZONY** przez Project Ownera.
- M55.1: **zamknięty**.
- M55.2: **odebrany i zamknięty** (biblioteka 0.1.0, moduł `Tuxon.UI`); publikacja przez PR do `main`.
- M55.3: **odebrany i zamknięty** (2027-01-01): styl `Tuxon.UI.Style`, kontrolki P0 i Gallery, wraz z korektą stanów interakcji (Color System 1.2) i domknięciem dostępności (Color System 1.3); publikacja po M55.2.
- M55.4: **odebrany i zamknięty** (2027-01-02): kontrolki P1 stylu, moduł `Tuxon.UI.Components`, styl zapasowy i pełna Gallery z regresją wizualną; 20/20 pozycji P1, razem P0 + P1 37/37; Color System 1.4 (D-27); niezależny audyt pozytywny, w tym niezależny przebieg pełnego CTest 28/28 PASS przed końcowym cleanupem; publikacja przez PR do `main` (scalony).
- M55.5: **odebrany i zamknięty** (2027-01-02): pakietowanie Debiana (pięć pakietów), walidacja instalacji i środowiska ([INSTALL](../library/INSTALL.md)); M55.5A: ogłaszanie InfoBanner (Warning, Error), akcja `Press` nawigacji dla technologii asystujących, `qt6-svg-plugins` jako zależność modułu QML.
- M55.6: **zakończony** (2027-01-02): niezależny audyt końcowy — wynik pozytywny z warunkami proceduralnymi ([podsumowanie](../audits/TUXONUI-0.1.0-RELEASE-AUDIT-SUMMARY.md)).
- M55.7: odbiór Project Ownera **zatwierdzony** (2027-01-02); wydanie **TuxonUI 0.1.0** (tag `v0.1.0`, pakiety zbudowane ze źródeł taga) — [informacja o wydaniu](../releases/TUXONUI-0.1.0.md).

Każdy etap zaczyna się wyłącznie na podstawie osobnej decyzji Project Ownera.

Powiązane: [architektura](ARCHITECTURE.md), [komponenty](COMPONENTS.md), [pakietowanie i licencje](PACKAGING-AND-LICENSING.md), [zasada spójności wizualnej](../design-language/VISUAL-CONSISTENCY-PRINCIPLE.md).

## 1. Zasady

- Każdy etap ma zakres, kryteria akceptacji, testy, raport i punkt kontrolny. Następny etap zaczyna się po decyzji Project Ownera.
- Każdy raport etapu zawiera weryfikację zgodności ze standardami TDL i TuxonUI ([`D-VC-01` §7](../design-language/VISUAL-CONSISTENCY-PRINCIPLE.md#7-obowiązki-przy-zadaniach-dotyczących-interfejsu)).
- Przebieg weryfikacji:
  - przegląd architektury przed implementacją;
  - jeden niezależny audyt końcowy;
  - re-audyt tylko przy rzeczywistych problemach blokujących.

## 2. Etapy M55 — TuxonUI Component Library

| Etap | Zakres | Stan |
|---|---|---|
| **M55.0** | analiza stanu zastanego, decyzje architektoniczne | zakończony |
| **M55.1** | walidacja wykonalności i architektury: eksperymenty techniczne, [Color System 1.1](../design-language/color/COLOR-SYSTEM.md), [Typography System 1.0](../design-language/typography/TYPOGRAPHY-SYSTEM.md), [Foundation Tokens](../design-language/foundation/FOUNDATION-TOKENS.md) | **zamknięty**; wyniki przyjęte w niezależnej weryfikacji ([architektura §11](ARCHITECTURE.md#11-walidacja-wykonalności-m551)) |
| **M55.2** | fundament: tokeny, Theme Runtime, moduł `Tuxon.UI` | **zamknięty** |
| **M55.3** | styl `Tuxon.UI.Style` i kontrolki P0, szkielet Gallery | **zamknięty** (Color System 1.3) |
| **M55.4** | komponenty P1, styl zapasowy, pełna Gallery | **zamknięty** (Color System 1.4; P0 + P1 37/37) |
| **M55.5** | pakietowanie Debiana i testy integracyjne | **zamknięty** (z M55.5A) |
| **M55.6** | niezależny audyt końcowy | **zakończony** |
| **M55.7** | odbiór Project Ownera i zamknięcie | odbiór zatwierdzony; wydanie 0.1.0 |

### M55.2 — fundament

**Pierwszy krok:** pełny przebieg reprodukcji eksperymentów M55.1 w świeżym, zapisywalnym katalogu, z nowym manifestem artefaktów.

**Zakres:**
- **Repozytorium:**
  - CMake;
  - teksty licencji LGPL-3.0 i GPL-3.0;
  - nagłówki SPDX i reguły REUSE dla nowych typów plików.
- **Tokeny:**
  - generator w dwóch etapach;
  - kolory z Color System 1.1;
  - plik `tuxon-foundation-tokens-1.0.json` z walidatorem;
  - test, że każdy publiczny token ma wartość w obu motywach.
- **Biblioteka:** `libTuxonUI` i moduł `Tuxon.UI` z fundamentami P0.
- **Źródła preferencji:** hierarchia z [architektury §4.2](ARCHITECTURE.md#42-hierarchia-źródeł):
  - odczyt portalu `ReadOne` z **obowiązkowym** fallbackiem `Read`;
  - walidacja odpowiedzi;
  - ochrona przed spóźnionymi odpowiedziami;
  - obsługa zmiany właściciela usługi;
  - interfejs źródła wstrzykniętego.
- **Adaptive Glass:** Opaque obowiązkowy, Tinted warunkowo.
- **Instalacja:** instalacja i `TuxonUIConfig.cmake`.

**Kryteria:**
- tabela [Color System §5.9](../design-language/color/COLOR-SYSTEM.md#59-tabela-rozstrzygania-motywu) pokryta testami;
- przełączenie motywu w locie bez ostrzeżeń;
- **źródła preferencji:**
  - brak portalu, błąd i restart usługi dają Light z właściwym statusem;
  - portal udostępniający tylko `Read` daje poprawny wynik;
  - testy na prywatnej magistrali D-Bus;
- jawny wybór Light lub Dark wygrywa ze środowiskiem;
- biblioteka niczego nie zapisuje;
- **walidacja i REUSE:** `reuse lint`, walidatory i testy przechodzą;
- przykładowa aplikacja importuje `Tuxon.UI` z katalogu instalacji;
- zero literałów kolorów w QML.

### M55.3 — styl i kontrolki P0

- **Zakres:**
  - styl na `QtQuick.Templates`: Label, Button, ToolButton, TextField, ScrollBar, ScrollView, ItemDelegate, ToolTip, Popup;
  - mapy stan → token w dokumentacji niezależnej od QML ([K-11](COMPONENTS.md#11-wymaganie-dokumentacyjne-k-11-mapowanie-stanów-na-tokeny));
  - szkielet Gallery.
- **Kryteria:**
  - kryteria K-01…K-11 dla każdej kontrolki;
  - minimalne wysokości 32, 36 i 44 px z możliwością wzrostu;
  - fokus 2 px z odstępem 2 px;
  - brak plików skopiowanych ze stylów Qt.
- **Punkt kontrolny:** pierwszy przegląd wizualny Project Ownera w Gallery.
- **Wcześniej:** nazewnictwo komponentów zostaje rozstrzygnięte przed implementacją komponentów złożonych ([zasada spójności, §10, K-7](../design-language/VISUAL-CONSISTENCY-PRINCIPLE.md#10-rozstrzygnięcia-wdrożeniowe-michał-mazur-2026-12-31)).

### M55.4 — komponenty P1 i Gallery

- **Zakres:**
  - kontrolki P1 (Dialog, Menu, ComboBox, Switch, CheckBox, ProgressBar, BusyIndicator, Slider);
  - komponenty `Tuxon.UI.Components`;
  - styl list;
  - **styl zapasowy** dla kontrolek spoza P0 i P1;
  - pełna Gallery (§4).
- **Kryteria:**
  - K-01…K-11 dla 37 pozycji;
  - weryfikacja zgodności kolorów i typografii kontrolek zapasowych.
- **Punkt kontrolny:** drugi przegląd wizualny Project Ownera.

### M55.5 — pakietowanie i integracja

- **Zakres:**
  - pięć pakietów Debiana i `debian/copyright`;
  - testy pakietów: czysta instalacja, aktualizacja, odinstalowanie, podmiana biblioteki;
  - aplikacja przykładowa (MIT);
  - dokumentacja API.
- **Kryteria:**
  - `lintian` bez błędów;
  - zależności odzwierciedlają rzeczywistą zgodność API i ABI;
  - test podmiany biblioteki ([pakietowanie §6](PACKAGING-AND-LICENSING.md#6-test-podmiany-biblioteki)) PASS.

### M55.6 i M55.7 — audyt i odbiór

Niezależny audyt końcowy obejmuje:
- zgodność z architekturą;
- kod, testy i licencje;
- pakiety;
- zasadę `D-VC-01`.

Odbiór wymaga pozytywnej oceny wizualnej Project Ownera w Gallery. Zamknięcie M55 daje wersję 0.x, a nie 1.0.

## 3. Przyszły projekt `tuxon-fonts`

Decyzja Project Ownera z 2026-12-31: powstanie niezależny projekt `tuxon-fonts`, odpowiedzialny za typografię systemową i zgodność typograficzną dokumentów.

| Element | Ustalenie |
|---|---|
| repozytorium (planowane) | `TuxonLabs/tuxon-fonts` |
| pakiet binarny (planowany) | `tuxon-fonts`, architektura `all` |
| font interfejsu | **Selawik**, obowiązkowy w oficjalnej dystrybucji Tuxona |
| fallback | Noto Sans |
| fonty zgodności | 15 zatwierdzonych rodzin ([Typography System §8](../design-language/typography/TYPOGRAPHY-SYSTEM.md#8-fonty-zgodności-dokumenty-zatwierdzone)) |
| aliasy | Fontconfig, w pakiecie `tuxon-fonts` |
| weryfikacja | licencja, pochodzenie i wersja każdego fontu; testy polskich znaków i zgodności metrycznej |
| pakiety Debiana | wykorzystanie istniejących pakietów, jeśli dostarczają odpowiednie fonty; bez dublowania plików pakietów systemowych |
| zależność | docelowy pakiet `tuxon-desktop` wymaga `tuxon-fonts` |

**Granice:**
- TuxonUI nie osadza fontów i nie modyfikuje globalnego Fontconfig; wybiera font po nazwie rodziny.
- Projekt nie należy do M55.
- Projekt nie jest rozpoczęty; rozpoczęcie wymaga osobnej decyzji Project Ownera.

**Powiązania:**
- [`D-VC-01`](../design-language/VISUAL-CONSISTENCY-PRINCIPLE.md): wspólna typografia wszystkich technologii.
- **Cross-Toolkit Visual Integration** (§5): Qt Widgets, GTK i inne technologie korzystają z tych samych rodzin przez `tuxon-fonts` oraz z tokenów typografii.

## 4. Gallery

Gallery to trwałe narzędzie projektowe, demonstracyjne i testowe, a także narzędzie kontroli regresji wizualnych. Nie jest produktem.

- **Zakres:**
  - wszystkie komponenty P0 i P1 we wszystkich stanach;
  - przełącznik Light / Dark / System ze statusem środowiska;
  - materiały Opaque i Tinted;
  - typografia z polskimi znakami w Selawiku i Noto Sans;
  - skale ekranu 100–200% oraz powiększenie samego tekstu;
  - fokus i nawigacja klawiaturą;
  - reduced motion i reduced transparency;
  - przykładowe układy aplikacji.
- **Granice:** ustawienia są lokalne dla Gallery i nie zmieniają wyglądu systemu.
- **Uruchamianie:**
  - `tuxonui-gallery`;
  - `tuxonui-gallery --offscreen --screenshot <dir>` do zrzutów w testach regresji.
- **Pakiet:** `tuxonui-gallery` (MIT); żaden pakiet środowiska Tuxon od niego nie zależy.

## 5. Po M55

| Etap | Zakres | Stan |
|---|---|---|
| **M56 — Tuxon Desktop Visual Integration** | stopniowa integracja TuxonUI z powierzchniami Tuxon Desktop; powłoka przechodzi na tryb System dopiero po Appearance Service | po M55, osobna autoryzacja |
| pierwsza aplikacja na TuxonUI | Tuxon System Monitor: stopniowa migracja (tokeny, Theme Runtime, styl, komponenty, typografia), każdy krok z możliwością cofnięcia | po M55, osobna autoryzacja |
| **M57 — Tuxon UI Applications Foundation** | fundament przyszłych aplikacji Tuxona, w tym Control Center | planowany |
| **`tuxon-fonts`** (§3) | typografia systemowa i zgodność dokumentów | nierozpoczęty; poza M55 |
| **TuxonUI — Cross-Toolkit Visual Integration** | motywy GTK2, GTK3 i GTK4; styl Qt Widgets; integracja libadwaita; wspólne motywy ikon i kursorów; integracja z TDE Appearance Service; aplikacje Flatpak; dekoracje okien w granicach ograniczeń technologii; testy spójności wizualnej | zaplanowany po M55; niezatwierdzony do realizacji; numer etapu do ustalenia |

## 6. Strategia testowania (skrót)

- **Środowisko testów automatycznych:** wszystkie przechodzą z `QT_QPA_PLATFORM=offscreen` i bez kompozytora.
- **Testy automatyczne obejmują:**
  - resolver motywu i Effects;
  - źródła preferencji na prywatnej magistrali D-Bus, w tym fallback `Read`;
  - generator i walidację tokenów;
  - publiczne API;
  - import z katalogu instalacji;
  - zmianę motywu;
  - skalowanie ekranu i tekstu;
  - kontrast rzeczywistych komponentów;
  - regresję wizualną zrzutów Gallery;
  - klawiaturę i `Accessible`;
  - zakaz literałów kolorów i kopii stylów Qt.
- **Testy ręczne** (nie blokują odbioru, ale rzeczywistych problemów się nie pomija):
  - czytnik ekranu Orca;
  - przezroczystość okna w Tuxon Desktop;
  - portal z rzeczywistą preferencją Dark.
- **Ocena wizualna Project Ownera w Gallery** jest warunkiem odbioru.
