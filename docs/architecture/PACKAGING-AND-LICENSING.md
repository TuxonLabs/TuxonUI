# TuxonUI — pakietowanie i licencjonowanie

**Wersja:** 1.0 (2026-12-31)
**Status:** **ZATWIERDZONY** przez Project Ownera (etap M55). Pakiety zrealizowano w M55.5 i M55.5A (§7) i wydano w TuxonUI 0.1.0; instrukcja: [INSTALL](../library/INSTALL.md).

To analiza techniczna, a **nie opinia prawna**. Podstawa: [polityka licencyjna](../LICENSING-POLICY.md) (decyzja PO-2) i [raport wprowadzenia polityki](../PO-2-IMPLEMENTATION-REPORT.md) §9; dokument ich nie powtarza. Powiązane: [architektura](ARCHITECTURE.md), [roadmapa](ROADMAP.md).

## 1. Pakiety — **ZATWIERDZONE**

| Pakiet | Arch | Zawartość | Licencja | Zależności |
|---|---|---|---|---|
| `libtuxonui0` | any | `/usr/lib/<multiarch>/libTuxonUI.so.0.N.M` (runtime C++: Theme Runtime, źródła, Effects, wygenerowane tokeny) | LGPL-3.0-or-later | `${shlibs:Depends}` (Qt 6 Core, Gui, Qml, Quick, DBus z Debiana) |
| `qml6-module-tuxon-ui` | any | `/usr/lib/<multiarch>/qt6/qml/Tuxon/UI/`, `…/UI/Style/`, `…/UI/Components/`: `qmldir`, wtyczki `.so`, `*.qmltypes`; QML skompilowany przez `qmlcachegen` w bibliotece | LGPL-3.0-or-later | `libtuxonui0 (= ${binary:Version})`, `qml6-module-qtquick-controls`, `qml6-module-qtquick-templates`, `qml6-module-qtquick-layouts`; **Recommends:** `fonts-noto-core`. Relacja do przyszłego pakietu `tuxon-fonts` (Selawik), decyzja Project Ownera M55.5: brak relacji w 0.1.0, docelowo `Recommends: tuxon-fonts`; w oficjalnej dystrybucji Selawik zapewnia `tuxon-desktop`, który wymaga `tuxon-fonts` |
| `libtuxonui-dev` | any | `/usr/include/TuxonUI/`, `libTuxonUI.so`, `/usr/lib/<multiarch>/cmake/TuxonUI/` | LGPL-3.0-or-later | `libtuxonui0 (= ${binary:Version})`, `qml6-module-tuxon-ui (= ${binary:Version})`, `qt6-base-dev`, `qt6-declarative-dev` |
| `tuxonui-tokens` | all | `/usr/share/tuxonui/tokens/tuxon-color-tokens-1.4.json` (Color System 1.4, źródło biblioteki), `tuxon-foundation-tokens-1.0.json` (źródło `docs/design-language/foundation/`). Plik `tuxon-color-tokens-1.0.json` zostaje w repozytorium dla dotychczasowych konsumentów; pakiet go **nie** instaluje (decyzja Project Ownera M55.5) | MIT | — |
| `tuxonui-gallery` | any | `/usr/bin/tuxonui-gallery`, `.desktop`, ikona | MIT | `qml6-module-tuxon-ui (= ${binary:Version})`; żaden pakiet środowiska Tuxon od niego nie zależy |

- **Bez osobnego pakietu dokumentacji** w M55. Dokumentacja jest w repozytorium (CC-BY-4.0). Pakiet `-doc` ma sens dopiero przy generowanej dokumentacji API.
- `tuxonui-tokens` jest osobno, bo czysto oddziela MIT od LGPL i daje stałą ścieżkę narzędziom spoza QML. Biblioteka **nie czyta** go w czasie działania, bo tokeny są wkompilowane. Dlatego `libtuxonui0` od niego nie zależy.
- Pakiet źródłowy: `tuxonui`, jeden dla wszystkich pakietów binarnych.
- `<multiarch>` to triplet Debiana (`x86_64-linux-gnu` na amd64), wyznaczany przez `CMAKE_INSTALL_LIBDIR` i `debhelper`, a nie wpisany na stałe.
- **Fonty nie są częścią tych pakietów.** Selawik, Noto Sans (fallback) i fonty zgodności dostarczy przyszły, niezależny projekt `tuxon-fonts` (pakiet `tuxon-fonts`, `all`), po weryfikacji licencji, pochodzenia i wersji ([roadmapa §3](ROADMAP.md#3-przyszły-projekt-tuxon-fonts)). Projektu nie rozpoczęto; nie jest częścią M55.
- **Wymagane testy pakietów:**
  - czysta instalacja, aktualizacja i odinstalowanie;
  - podmiana biblioteki bez rekompilacji zgodnej aplikacji (§6).

  Wykonuje się je w chroot lub kontenerze. Instalacja na hoście wymaga osobnej autoryzacji.

## 2. Wykrywanie, aktualizacja, wersje — **ZATWIERDZONE**

| Sprawa | Rozwiązanie |
|---|---|
| Wykrywanie modułu QML | domyślna ścieżka importu Qt w Debianie (`QLibraryInfo::QmlImportsPath`); bez `QML_IMPORT_PATH` |
| Wykrywanie w CMake | `find_package(TuxonUI 0.N REQUIRED)` daje target `TuxonUI::TuxonUI` i makro inicjalizacji stylu |
| Aktualizacja | przez APT. W 0.x nie deklaruje się automatycznej zgodności ABI; zależności odzwierciedlają rzeczywistą zgodność API i ABI, domyślnie `(>= 0.N), (<< 0.N+1)` |
| SONAME | zmienia się według zgodności ABI, a nie według numeru wydania. Start: `libTuxonUI.so.0`, pakiet `libtuxonui0`. Zmiana łamiąca ABI w 0.x wymaga nowego SONAME i nowej nazwy pakietu albo zawężenia zależności; wybór dokumentuje raport etapu. Plik `symbols` najpóźniej od 1.0 |
| 1.0 | dopiero po przyjęciu stabilnego API i udanej integracji z rzeczywistymi aplikacjami; zamknięcie M55 nie oznacza 1.0 |
| Wersja tokenów | niezależna od wersji biblioteki |
| Zgodność aplikacji i biblioteki | `Theme.libraryVersion` i `Theme.tokensVersion`; wersja główna modułu QML zgodna z SONAME |
| Brak biblioteki | aplikacja z pakietu nie zainstaluje się bez zależności. Uruchomiona ręcznie: błąd importu QML z komunikatem; biblioteka nie ma trybu „bez TuxonUI” |
| Niezgodna wersja | `import Tuxon.UI` z wersją główną spoza zakresu daje błąd ładowania; zależności DEB nie dopuszczają takiej instalacji |

## 3. Obowiązki licencyjne w pakietach

- `debian/copyright` w formacie DEP-5: osobne stanzy dla biblioteki (LGPL-3.0-or-later), tokenów (MIT), Gallery i przykładów (MIT) oraz dokumentacji w źródłach (CC-BY-4.0). Właściciel: `2026 Michał Mazur (TuxonLabs)`.
- LGPL-3 i GPL-3 są wskazane przez `/usr/share/common-licenses/LGPL-3` i `GPL-3`; MIT w pełnym brzmieniu.
- `tuxonui-tokens` instaluje notę MIT obok pliku (wymóg MIT dla konsumentów kopiujących tokeny).
- REUSE w repozytorium:
  - nagłówki SPDX w QML, C++, CMake i Pythonie;
  - nowe wąskie reguły `REUSE.toml` tylko dla plików bez komentarzy (np. `qmldir`);
  - `reuse lint` jako test.
- **Teksty licencji (ZATWIERDZONE):**
  - pełny tekst LGPL-3.0 w `LICENSES/LGPL-3.0-or-later.txt`;
  - pełny tekst GPL-3.0 w `COPYING`.
  - Zgodność z REUSE: specyfikacja REUSE 3.3 traktuje `COPYING` jako plik licencji pomijany przy wymaganiu nagłówków. Wstępna próba (2026-12-31, `reuse lint` 6.3.0 na kopii repozytorium z `COPYING` i `LICENSES/LGPL-3.0-or-later.txt`) dała wynik zgodny z REUSE 3.3.
  - Ostateczne potwierdzenie daje `reuse lint` w pierwszym commicie M55.2. Gdyby wynik był negatywny, przedstawia się Project Ownerowi oficjalnie zalecaną alternatywę REUSE. Licencji plików nie zmienia się w celu usunięcia ostrzeżeń, a macierz PO-2 zostaje bez zmian.
- **Źródła:**
  - repozytorium jest publiczne;
  - przy dystrybucji binariów przez repozytorium APT publikuje się też pakiet źródłowy w tej samej wersji (GPL §6, przez LGPL §4d i §4e);
  - binaria budowane wyłącznie z otagowanych źródeł.

## 4. Techniczne aspekty LGPL

| Temat | Rozwiązanie | Uzasadnienie |
|---|---|---|
| Linkowanie | wyłącznie dynamiczne (`libTuxonUI.so.0`, wtyczki QML jako `.so`) | najprostsza droga §4d1 (biblioteka już jest w systemie odbiorcy) |
| QML w `qrc` | zasoby QML wkompilowane w **wtyczki biblioteki**, nigdy w aplikację | podmiana `.so` podmienia też QML (PO-2 §9.2) |
| `qmlcachegen` | kompilacja QML biblioteki wewnątrz jej `.so`; aplikacje mogą kompilować **własny** QML | skutki dla kodu aplikacji odwołującego się do typów biblioteki do potwierdzenia testem §6 i w konsultacji prawnej (PO-2 §9.3 p. 2). Walidacja wykonalności (M55.1): aplikacja z QML skompilowanym raz przez `qmlcachegen` działała po wymianie biblioteki na wariant zgodny ABI; to jedna para wariantów, a nie ogólna gwarancja |
| `qmltc` i bezpośrednie linkowanie z wygenerowanymi klasami biblioteki | **niewspierane** dla konsumentów | wiązałoby aplikację z układem wnętrza konkretnej wersji |
| Nagłówki | krótkie, bez dużych funkcji inline, makr i szablonów ponad 10 wierszy; implementacja w `.cpp` | LGPL §3 |
| Statyczne budowanie | wyłączone w CMake (`BUILD_SHARED_LIBS` wymuszone) | §4d0 nakłada wtedy obowiązki dostarczenia materiałów do ponownego złożenia |
| Aplikacje zamknięte | wzór informacji o licencji i zależność od pakietu systemowego, bez dołączania kopii biblioteki | polityka §5 |
| Dynamiczne linkowanie a obowiązki | **nie wystarcza samo w sobie**: dochodzą informacja o bibliotece, teksty licencji, dostęp do źródeł i brak zakazu modyfikacji i inżynierii wstecznej | LGPL §4 |
| Qt | osobne obowiązki: moduły Qt z Debiana na LGPL-3 lub GPL; kompilator QML (`qmlcompiler`) GPL-3 z wyjątkiem | PO-2 §9.1 |
| Podwójne licencjonowanie w przyszłości | wymaga wyłącznych praw do całego kodu: bez kopii plików Qt, bez zewnętrznych kontrybucji przed CLA; istniejący kod innych projektów Tuxona tylko z listy zatwierdzonej przez Project Ownera, po niezależnej weryfikacji pochodzenia; licencje oryginałów bez zmian | polityka §6, §7 |

## 5. Zgodność z PO-2

| Wymaganie PO-2 | Realizacja w M55 |
|---|---|
| biblioteka i styl: LGPL-3.0-or-later | wszystkie pliki `libTuxonUI`, wtyczek, stylu i komponentów |
| tokeny: MIT | JSON bez zmian; kod wygenerowany w bibliotece według zasad biblioteki (polityka §2) |
| przykłady i dema: MIT | Gallery i aplikacja przykładowa |
| narzędzia: MIT | generator tokenów i rozszerzenia walidatora |
| teksty LGPL i GPL z pierwszym plikiem biblioteki | pierwszy commit M55.2 |
| przyjmowanie zewnętrznego kodu wstrzymane | brak zależności od kodu osób trzecich poza Qt; bez kopiowania stylów Qt |
| materiały AI oznaczane i przedstawiane Project Ownerowi | dotyczy grafik i ikon Gallery: tylko ikony z motywu systemowego, bez generowanych grafik |

## 6. Test podmiany biblioteki

**Cel:** wykazać, że odbiorca może użyć zmienionej wersji biblioteki z niezmienioną aplikacją (§4d1).

1. Zbudować TuxonUI w wersji `0.N` i zainstalować do katalogu A (prefiks testowy).
2. Zbudować aplikację przykładową (MIT) z `qmlcachegen` dla jej QML i C++ API TuxonUI.
3. Zbudować **zmienioną** bibliotekę `0.N` (zmiana w QML komponentu, np. tekst lub stała wizualna, i w C++, np. komunikat diagnostyczny) do katalogu B, z tym samym SONAME.
4. Uruchomić **tę samą** binarkę aplikacji z `LD_LIBRARY_PATH` i `QML_IMPORT_PATH` wskazującymi B (offscreen).
5. **Oczekiwane:** aplikacja startuje bez błędów, a zmiana jest widoczna (zrzut i log).
6. Wariant pakietowy: instalacja zmienionego `.deb` z tą samą wersją i powtórzenie kroku 4 bez zmiennych środowiska.
7. Wynik negatywny dla któregokolwiek wariantu jest blokerem M55.5.

**Wstępny wynik (walidacja wykonalności M55.1):**
- wariant prefiksowy wykonany na prototypie: `RUNPATH` aplikacji na prywatny prefiks zamiast `LD_LIBRARY_PATH`;
- sha256 aplikacji bez zmian, a załadowane biblioteki odpowiadają wariantowi;
- zmiana A→B→A widoczna w C++ i w QML stylu;
- symbole, SONAME, qmltypes i nagłówki A i B identyczne.

Ograniczenia: jedna para wariantów, ten sam kompilator i Qt, brak `abidiff`, brak wariantu pakietowego. Wynik nie jest ogólną gwarancją ABI. Pełny test należy do M55.5.

## 7. Realizacja w M55.5

Decyzje Project Ownera (M55.5):
- `Maintainer: Michał Mazur (TuxonLabs) <michal.mazur@tuxon.eu>`;
- format `3.0 (quilt)`, wersja `0.1.0-1`, dystrybucja `trixie`;
- plik `.desktop` Gallery `org.tuxonlabs.TuxonUIGallery`, ikona z motywu systemowego, bez nowej grafiki;
- tokeny bez pliku 1.0;
- brak relacji do `tuxon-fonts` w 0.1.0.

Uzupełnienia wykonawcze względem tabeli §1, wynikające z rzeczywistego użycia:

| Pakiet | Uzupełnienie | Powód |
|---|---|---|
| `qml6-module-tuxon-ui` | `Depends`: `qml6-module-qtqml`, `qml6-module-qtquick` (obok zatwierdzonych modułów Controls, Templates, Layouts) oraz `qt6-svg-plugins` (decyzja Project Ownera M55.5A: przeniesione z `Recommends`) | importy QML biblioteki; ikony motywów są w SVG i bez wtyczki Qt ich nie wczytuje — `Icon` i ikony kontrolek nie działałyby przy instalacji bez pakietów zalecanych. Konkretny motyw ikon nie jest zależnością |
| `qml6-module-tuxon-ui` | `qt6-declarative-private-abi (= <wersja Qt>)` dodawane automatycznie przez `dh_shlibdeps` | wtyczki stylu korzystają z prywatnego API Qt Quick Templates; przy zmianie wersji Qt pakiety trzeba przebudować |
| `tuxonui-gallery` | `Depends`: `qml6-module-qtquick-window`, `qt6-svg-plugins`; `Recommends`: `adwaita-icon-theme`; strona `man` | importy i ikony nawigacji |
| `tuxonui-tokens` | nota MIT `/usr/share/tuxonui/tokens/NOTICE` | §3 |
| wszystkie | brak `RUNPATH` w instalacji systemowej (`CMAKE_SKIP_INSTALL_RPATH`); prefiks prywatny zachowuje `RUNPATH` | biblioteka leży w domyślnej ścieżce wyszukiwania |

Kryteria z roadmapy:
- `lintian`: 0 błędów; ostrzeżenia sklasyfikowane, bez nadpisań;
- zależności `(>= 0.1.0), (<< 0.2~)` w pliku `shlibs`;
- test podmiany biblioteki (§6), wariant pakietowy: **PASS**.
  - Ta sama binarka aplikacji po instalacji zmienionych pakietów tego samego SONAME wykazała zmianę w C++ i QML stylu.
  - Po powrocie do wersji oryginalnej zmiana zniknęła.
  - Ograniczenia jak w §6: jedna para wariantów, bez `abidiff`.

Testy czystej instalacji, aktualizacji i odinstalowania wykonano w czystym Debianie 13 (chroot w przestrzeni nazw użytkownika): [INSTALL §7](../library/INSTALL.md#7-wyniki-walidacji-m555).
- Poprzednie wydanie nie istnieje, więc aktualizację sprawdzono względem lokalnego buildu testowego.
- Instalacja `qml6-module-tuxon-ui` z `--no-install-recommends` instaluje wtyczki SVG; aplikacja rysuje kontrolowaną ikonę SVG bez motywu Adwaita, a po wymuszonym usunięciu wtyczek — nie (kontrola negatywna, M55.5A).
- Publikacja pakietów (repozytorium APT, tag wydania) wymaga osobnej decyzji Project Ownera.
