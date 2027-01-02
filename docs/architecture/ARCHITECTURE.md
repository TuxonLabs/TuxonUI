# TuxonUI — architektura biblioteki

**Wersja:** 1.0 (2026-12-31)
**Status:** **ZATWIERDZONA** przez Project Ownera (etap M55). Implementacja zaczyna się w M55.2.
**Zakres:** natywna biblioteka komponentów Qt 6/QML TuxonUI (LEVEL 1 według [zasady spójności wizualnej](../design-language/VISUAL-CONSISTENCY-PRINCIPLE.md)).

Powiązane dokumenty:
- [Tuxon Color System 1.4](../design-language/color/COLOR-SYSTEM.md) i [Adaptive Glass](../design-language/color/ADAPTIVE-GLASS.md);
- [Foundation Tokens](../design-language/foundation/FOUNDATION-TOKENS.md) i [Typography System 1.0](../design-language/typography/TYPOGRAPHY-SYSTEM.md);
- [komponenty](COMPONENTS.md), [pakietowanie i licencje](PACKAGING-AND-LICENSING.md), [roadmapa](ROADMAP.md);
- [polityka licencyjna](../LICENSING-POLICY.md).

## 1. Zasady

1. **TuxonUI jest jedynym źródłem tokenów.** Aplikacje nie generują ani nie kopiują palet.
2. **Biblioteka stosuje stan, nie zarządza nim.** Rozstrzyga motyw dla jednej aplikacji. Nie zapisuje globalnych preferencji, niczego nie publikuje w portalu i nie jest usługą (Color System D-19, D-23).
3. **Opaque działa zawsze** (D-17). Przezroczystość włącza się tylko wtedy, gdy środowisko jawnie zgłosi taką możliwość.
4. **Bez KDE, Plasma, Wayfire i prywatnego API Qt** (D-16). Jedyne zależności to publiczne Qt 6.8 z Debiana 13.
5. **Standardowa semantyka kontrolek.** Klawiatura, fokus i `Accessible` pochodzą z `QtQuick.Templates`, a biblioteka ich nie reimplementuje.
6. **Bez pollingu.** Zmiany docierają przez sygnały.
7. **Dostępność od pierwszego komponentu**, z kryteriami odbioru w [dokumencie komponentów](COMPONENTS.md).

## 2. Granice odpowiedzialności

```
 ┌──────────────────────── Aplikacja ───────────────────────────────────────────────────────────┐
 │ logika, modele, operacje systemowe; opcjonalny lokalny wybór motywu i jego zapis              │
 └───────────────┬───────────────────────────────────────────────────────────────────────────────┘
                 │ import Tuxon.UI / Tuxon.UI.Components; styl QQC2 Tuxon.UI.Style
 ┌───────────────▼────────────── TuxonUI (biblioteka, LGPL-3.0-or-later) ──────────────────────┐
 │ Tokens (generowane z JSON)  ·  Theme Runtime (resolver + źródła)  ·  Effects Resolver         │
 │ Typography · Metrics · FocusIndicator · Surface · styl QQC2 · komponenty złożone              │
 └───────┬──────────────────────────────┬──────────────────────────────────┬────────────────────┘
         │ źródło wstrzyknięte          │ źródła standardowe               │ adapter możliwości
 ┌───────▼────────────┐       ┌─────────▼──────────────────┐     ┌──────────▼──────────────────┐
 │ TDE Appearance     │       │ org.freedesktop.portal.     │     │ środowisko lub aplikacja:   │
 │ Service            │       │ Settings (tylko odczyt),    │     │ przezroczystość okna,       │
 │ (planowana)        │       │ potem Qt QStyleHints        │     │ reduced transparency        │
 └────────────────────┘       └─────────────────────────────┘     └─────────────────────────────┘
```

Tuxon Desktop pozostaje właścicielem:
- globalnych preferencji i Appearance Service;
- publikacji w portalu;
- sesji i kompozytora.

Biblioteka niczego z tego nie zastępuje.

## 3. Token Runtime — ZATWIERDZONE

- **Źródła prawdy:**
  - kolory: [`tuxon-color-tokens-1.4.json`](../design-language/color/tokens/tuxon-color-tokens-1.4.json) (Color System 1.4, format D-14 i D-15). Pliki 1.3, 1.2, 1.1 i 1.0 pozostają bez zmian dla dotychczasowych konsumentów;
  - tokeny niekolorowe: osobny plik `docs/design-language/foundation/tuxon-foundation-tokens-1.0.json` ([specyfikacja](../design-language/foundation/FOUNDATION-TOKENS.md)). Plik powstaje w M55.2.
- **Postać API:** zagnieżdżone, typowane, tylko do odczytu. Grupy `QObject` z `Q_PROPERTY` są generowane z JSON. Ścieżki QML odpowiadają ścieżkom JSON, np. `Theme.colors.surface.base`, `Theme.colors.border.default`, `Theme.foundation.space.md`.
- **Pełność:** każdy publiczny token ma wartość we wszystkich obsługiwanych motywach. Nie ma niejawnych fallbacków ani `undefined`; generator odrzuca token bez wartości w którymkolwiek motywie.
- **Generator** (Python ze standardowej biblioteki, uruchamiany przez CMake) ma dwa etapy:
  1. odczyt i walidacja JSON do modelu pośredniego;
  2. emiter formatu wyjściowego.

  W M55 jedynym emiterem są struktury C++ biblioteki. Emitery dla innych technologii (np. CSS dla GTK) mogą dojść później bez zmiany pierwszego etapu. Wygenerowany kod jest częścią biblioteki (LGPL), a JSON pozostaje na MIT.
- **Instalacja JSON:** `/usr/share/tuxonui/tokens/`, dla narzędzi i konsumentów spoza QML.

Walidacja wykonalności (M55.1) potwierdziła tę postać w Qt 6.8.2:
- grupy przechodzą przez `qmltyperegistrar`, `qmllint` i `qmlcachegen`;
- klucz `default` działa jako nazwa właściwości;
- zapis z QML kończy się błędem typu;
- moduł wymaga zależności od `QtQuick`.

## 4. Theme Runtime — ZATWIERDZONE

### 4.1 Model

| Element | Rola |
|---|---|
| `Theme.mode` | wybór dla tej aplikacji: `System` (domyślnie), `Light`, `Dark`. Ustawia go i zapisuje aplikacja; biblioteka go tylko interpretuje i **niczego nie zapisuje na dysku** |
| `Theme.resolvedScheme` | `Light` albo `Dark`: wynik reguły [Color System §5.3 i §5.9](../design-language/color/COLOR-SYSTEM.md#53-tryby-użytkownika-i-priorytet) |
| `Theme.environmentStatus` | `ok` / `no-preference` / `source-unavailable` / `read-error` / `unknown-value` (Color System §5.6, diagnostyka) |
| `AppearanceSource` (C++) | interfejs źródła preferencji środowiska; implementacje dla portalu i Qt, w przyszłości adapter TDE Appearance Service |
| resolver | czysta funkcja `(mode, environmentPreference) → resolvedScheme`, bez stanu globalnego |

### 4.2 Hierarchia źródeł

1. Jawny wybór `Light` albo `Dark` w aplikacji.
2. W trybie System **wstrzyknięte, autorytatywne źródło** (C++ API), jeśli istnieje. Wyklucza portal i Qt; brak wartości z tego źródła daje `Light`. Tędy przejdzie przyszły kontrakt TDE Appearance Service.
3. W przeciwnym razie `org.freedesktop.portal.Settings`, jeśli zwraca prawidłową, konkretną preferencję (1 albo 2).
4. W przeciwnym razie `QStyleHints::colorScheme()` (Light albo Dark).
5. Fallback `Light` z rozróżnionym `environmentStatus` i diagnostyką.

**Reguły:**
- Bez wstrzykniętego źródła portal ma pierwszeństwo przed Qt, gdy zwraca prawidłową, konkretną wartość. Sprzeczność odnotowuje diagnostyka.
- TDE Appearance Service jest docelowym, nadrzędnym źródłem globalnych preferencji Tuxona. Portal jest kanałem publikacji, a nie właścicielem preferencji.
- Biblioteka tylko czyta, więc nie ma sprzężenia zwrotnego.

**Wymagania dla odczytu portalu** (obowiązkowe w pierwszym wydaniu biblioteki):
- asynchroniczne `ReadOne`, a przy jego braku starsze wywołanie `Read`;
- walidacja typu i wartości odpowiedzi;
- sygnał `SettingChanged` i obsługa zmiany właściciela usługi (utrata, restart);
- odrzucanie spóźnionych odpowiedzi;
- bez niepotrzebnej aktywacji usługi przez D-Bus: przed wywołaniem sprawdza się, czy nazwa ma właściciela;
- biblioteka nie zapisuje preferencji.

**Powłoka Tuxon Desktop** zostaje przy Light do czasu udostępnienia Appearance Service i jego kontraktu (Color System §5.2).

### 4.3 Przypadki brzegowe

| Sytuacja | Zachowanie |
|---|---|
| poza Tuxon Desktop (inne środowiska) | portal albo Qt; pełne działanie |
| brak portalu albo brak interfejsu Settings | `Light`, `source-unavailable` albo `read-error`, bez błędu dla użytkownika |
| wartość spoza 0/1/2, zły typ, zagnieżdżony wariant | `unknown-value`, `Light` |
| restart lub zniknięcie portalu | reset i ponowny odczyt; spóźnione odpowiedzi odrzucane |
| sprzeczne wartości portalu i Qt | portal; wpis w diagnostyce. W Tuxon Desktop decyduje źródło wstrzyknięte |
| jawny wybór Light lub Dark | ma pierwszeństwo; zmiany środowiska go nie zmieniają |
| zmiana motywu | jedna właściwość z NOTIFY; wszystkie wiązania przeliczają się bez restartu (D-7, D-22) |

**Poza zakresem biblioteki:** zapis preferencji globalnych, publikacja w portalu, osobna usługa motywów.

### 4.4 Pozostałe sygnały środowiska

- **Wysoki kontrast:** sygnał może być udostępniony jako właściwość. Color System nie definiuje palety wysokiego kontrastu.
- **Ograniczenie ruchu:** `Theme.reducedMotion`, ustawiane przez aplikację lub adapter. Wyłącza animacje niekonieczne.
- **Ograniczenie przezroczystości:** wejście `Effects.reducedTransparency`; źródło sygnału jest otwarte (`TBD-G05`).

## 5. Moduły i API — ZATWIERDZONE

### 5.1 Moduły

| URI | Zawartość | Zależy od |
|---|---|---|
| `Tuxon.UI` | `Theme`, `Typography`, `Metrics`, `Effects`, `Surface`, `FocusIndicator`, `Separator`, `Icon` | QtQuick |
| `Tuxon.UI.Style` | styl Qt Quick Controls 2: kontrolki standardowe na `QtQuick.Templates` | `Tuxon.UI`, QtQuick.Templates |
| `Tuxon.UI.Components` | komponenty złożone (M55.4): ListHeader, Card, PageHeader, Section, NavigationItem, NavigationSidebar, SearchField, SegmentedControl, InfoBanner, EmptyState, ErrorState, LoadingState, StatusIndicator ([API](../library/COMPONENTS-API.md)) | `Tuxon.UI`, QtQuick.Controls, QtQuick.Layouts |
| `Tuxon.UI.impl` | elementy wewnętrzne; **nie jest API** (konwencja Qt `.impl`): glify i symbole statusu w QML oraz pomocnicze typy C++ (`MnemonicText` — mnemoniki i skróty menu, `ModelEntry` — odczyt ról modelu), bo kompilator AOT Qt 6.8 nie kompiluje metod `String` ani odczytu pól z `var` | — |

Podział:
- styl QQC2 musi być osobnym modułem;
- powierzchnie powłoki mogą korzystać z fundamentów bez stylu;
- aplikacja z innym stylem może użyć tylko tokenów.

Nazewnictwo komponentów: nazwy bez prefiksu w module `Tuxon.UI.Components` (decyzja Project Ownera M55.4-PO-1, zgodnie z [zasadą spójności, §10, K-7](../design-language/VISUAL-CONSISTENCY-PRINCIPLE.md#10-rozstrzygnięcia-wdrożeniowe-michał-mazur-2026-12-31)). Typy C++ mają przestrzeń nazw `TuxonUI`.

**Rejestracja i instalacja:**
- `qt_add_qml_module`, typy rejestrowane przez `QML_ELEMENT`, `QML_SINGLETON` i `QML_UNCREATABLE`;
- jedna współdzielona biblioteka `libTuxonUI.so.N` i wtyczki QML;
- instalacja w domyślnej ścieżce importu Qt w Debianie;
- `TuxonUIConfig.cmake` dla `find_package(TuxonUI)`. Konsument wyłącznie QML nie potrzebuje CMake TuxonUI.

### 5.2 Publiczne API

- **Publiczne są:**
  - właściwości, sygnały i metody opisane w dokumentacji modułu;
  - typy C++ z `include/TuxonUI/`;
  - nazwy plików i ścieżki tokenów.
- **Wewnętrzne są:**
  - `Tuxon.UI.impl`;
  - wszystko poza `include/TuxonUI/`;
  - obiekty pomocnicze stylu.
- **C++ API jest celowo małe:**
  - inicjalizacja stylu przed utworzeniem silnika QML;
  - wstrzyknięcie `AppearanceSource` i źródła możliwości efektów;
  - wersja biblioteki i tokenów.

Nagłówki są krótkie, bez dużych funkcji inline i szablonów, a implementacja jest w `.cpp`.

### 5.3 Wersjonowanie

- **M55 dostarcza wersje 0.x.** Nie deklaruje się automatycznej zgodności ABI wszystkich wersji 0.x. Zależności pakietów odzwierciedlają rzeczywistą zgodność; domyślnie `>= 0.N, << 0.N+1`.
- **SONAME** zmienia się według zgodności ABI, a nie według numeru wydania.
- **1.0** powstanie dopiero po przyjęciu stabilnego API i udanej integracji z rzeczywistymi aplikacjami. Od 1.0 obowiązuje SemVer.
- **Wersje plików tokenów** (kolory `1.1.0`, foundation `1.0.0`) są niezależne od wersji biblioteki i dostępne jako `Theme.tokensVersion`.
- Statycznego budowania i osadzania komponentów w aplikacji oficjalnie się nie wspiera.

## 6. Qt Quick Controls 2 — ZATWIERDZONE

- **Styl `Tuxon.UI.Style`** dla kontrolek standardowych, pisany od zera na `QtQuick.Templates`.
- **Zalecana konwencja w aplikacjach:** standardowy `import QtQuick.Controls`. Styl wybiera się przed załadowaniem QML (`QQuickStyle::setStyle` albo `QT_QUICK_CONTROLS_STYLE`); późniejsze wywołanie Qt ignoruje.
- **`Tuxon.UI.Components`** dla elementów, których Qt Quick Controls nie ma.
- **Zakaz kopiowania stylów Qt** (Basic, Universal, Fusion i innych). Ich pliki mają inne licencje, a kopia zmieniłaby licencję części biblioteki.
- Stan, klawiatura i `Accessible` pochodzą z Templates. Styl definiuje tylko `background`, `contentItem`, `indicator`, wymiary i kolory.
- **Kontrolki spoza zakresu stylu:**
  - korzystają z udokumentowanego i przetestowanego stylu zapasowego `QtQuick.Controls.Basic`, importowanego w `qmldir` stylu **bez numeru wersji**;
  - dokumentacja nie przedstawia ich jako w pełni wystylizowanych;
  - zgodność ich kolorów i typografii zapewnia paleta i font aplikacji z tokenów, sprawdzane w testach od M55.4 ([STYLE §2.1](../library/STYLE.md#21-styl-zapasowy)).
- **Informacja techniczna:** przy `import QtQuick.Controls` styl jest znany dopiero w czasie działania, więc `qmlcachegen` aplikacji nie kompiluje do C++ wiązań na właściwościach kontrolek. Działanie jest poprawne. Nie jest to powód do zmiany konwencji importu.

## 7. Adaptive Glass — ZATWIERDZONE

- **Materiały:**
  - Opaque jest obowiązkowy;
  - Tinted to osobny materiał, dopuszczalny warunkowo po potwierdzeniu możliwości środowiska;
  - Full Glass jest poza M55.
- **Kiedy obowiązuje Opaque:**
  - wyłączenie efektów, reduced transparency albo nieznana możliwość środowiska wymuszają Opaque;
  - Tinted nie zastępuje niejawnie Full Glass.
- **Ograniczenia:** bez symulacji rozmycia w QML i bez zależności od kompozytora.
- **Otwarte:** mapowanie poziomów jakości efektów na materiały ([zasada spójności, §10, K-4](../design-language/VISUAL-CONSISTENCY-PRINCIPLE.md#10-rozstrzygnięcia-wdrożeniowe-michał-mazur-2026-12-31)).

| Warstwa | Odpowiada | W M55 |
|---|---|---|
| definicja materiału: `glass.surface`, `glass.border`, kolor Opaque | TuxonUI, tokeny | Opaque = `surface.base` jako wartość robocza; `TBD-G01` otwarte |
| przezroczystość komponentu (Tinted) | TuxonUI rysuje, adapter zgłasza możliwość | warunkowo, tylko gdy `Effects.transparencyAllowed` |
| efekty w scenie aplikacji | TuxonUI | nie |
| rozmycie treści **za** oknem | wyłącznie kompozytor | nie (`TBD-G06`) |
| reduced transparency | źródło: `TBD-G05` | wymusza Opaque |

Resolver efektów stosuje regułę [ADAPTIVE-GLASS §6.1](../design-language/color/ADAPTIVE-GLASS.md): efekt tylko wtedy, gdy chce go użytkownik **i** system go gwarantuje. Nieznana możliwość liczy się jako brak. Domyślnie biblioteka daje Opaque, więc działa bez kompozytora i poza Tuxon Desktop.

## 8. Dostępność

| Obszar | Rozwiązanie |
|---|---|
| klawiatura | semantyka Templates; kolejność Tab zgodna z układem; Enter i Spacja na przyciskach; Escape zamyka popupy |
| widoczny fokus | `FocusIndicator` (`state.focus`), widoczny przy `visualFocus`, oddalony od krawędzi kontrolki |
| `Accessible` | rola i nazwa w każdej kontrolce; `Accessible.ignored` dla dekoracji |
| czytniki ekranu | AT-SPI przez Qt; test ręczny z Orca |
| kontrast | gwarantują tokeny (COLOR-ACCESSIBILITY, WCAG 2.2 AA); na Tinted tylko `text.primary` (R-06) |
| skalowanie | wartości w pikselach logicznych przy 100%, skalowane przez Qt; osobno `Theme.textScale` dla samego tekstu ([Typography System §5](../design-language/typography/TYPOGRAPHY-SYSTEM.md#5-skalowanie--zatwierdzone)); kontrolki rosną z tekstem |
| reduced motion | `Theme.reducedMotion` wyłącza animacje niekonieczne; animacje niosące stan zastępuje zmiana natychmiastowa |
| reduced transparency | wymusza Opaque (§7) |
| stany | disabled, hovered, pressed, focused, checked i selected są rozróżnialne nie tylko kolorem |

## 9. Typografia — ZATWIERDZONE

Typografię opisuje [Typography System 1.0](../design-language/typography/TYPOGRAPHY-SYSTEM.md). Najważniejsze zasady:
- **Rodziny:** font interfejsu Selawik; hierarchia Selawik → Noto Sans → font systemowy Qt, z diagnostyką wyboru rodziny.
- **Role** (rozmiar / interlinia / waga, piksele logiczne przy 100%):
  - `caption` 12/16/400;
  - `body` 14/20/400;
  - `bodyLarge` 18/24/400;
  - `heading` 20/28/600;
  - `title` 28/36/600.
- **Tokeny:** wagi i interlinie są tokenami (`typeWeight.*`, `typeLineHeight.*`), a nie stałymi biblioteki.
- **Skalowanie:** `Theme.textScale` (domyślnie 1,0) skaluje rozmiar i interlinię, niezależnie od skalowania HiDPI.
- **Fonty poza biblioteką:** biblioteka nie dołącza plików fontów i nie zmienia globalnego Fontconfig. Fonty dostarczy przyszły projekt `tuxon-fonts` ([roadmapa](ROADMAP.md#3-przyszły-projekt-tuxon-fonts)).

## 10. Pakietowanie i licencje

Pięć pakietów: `libtuxonui0`, `qml6-module-tuxon-ui`, `libtuxonui-dev`, `tuxonui-tokens`, `tuxonui-gallery`.
- Qt z Debiana jest linkowane dynamicznie.
- QML jest kompilowany wewnątrz biblioteki.
- Wymagany jest test podmiany biblioteki pod niezmienioną aplikacją.

Szczegóły: [PACKAGING-AND-LICENSING.md](PACKAGING-AND-LICENSING.md).

## 11. Walidacja wykonalności (M55.1)

Przed implementacją przeprowadzono jednorazowe eksperymenty techniczne na Qt 6.8.2 (Debian 13). Ich wyniki przyjęto w niezależnej weryfikacji:

| Obszar | Wynik |
|---|---|
| typowane grupy tokenów | działają z `qmllint` i `qmlcachegen`, w tym klucz `default`; generator odrzuca tokeny bez wartości w którymś motywie |
| styl `Tuxon.UI.Style` | nazwa z kropką działa; kontrolka na Templates; fallback Basic bez numeru wersji |
| zmiana motywu w locie | 200 kontrolek, 600 przełączeń bez niezgodności i ostrzeżeń |
| podmiana biblioteki | jedna para wariantów zgodnych ABI pod aplikacją skompilowaną raz: zmiana widoczna w C++ i QML |
| źródła preferencji | testowy portal na prywatnej magistrali D-Bus: hierarchia z §4.2, spóźnione odpowiedzi, restart usługi, brak aktywacji |

**Ograniczenia wyników:**
- platforma offscreen i renderer programowy;
- jedna para ABI, więc to nie jest ogólna gwarancja ABI;
- testowy portal, a nie pełna integracja z Tuxon Desktop;
- brak TDE Appearance Service;
- fallback `Read` nie był testowany; jest wymaganiem M55.2.

Kod eksperymentów nie jest częścią biblioteki.

## 12. Spójność wizualna i przyszła integracja cross-toolkit

TuxonUI jest referencyjną, natywną implementacją TDL (LEVEL 1). Etap „TuxonUI — Cross-Toolkit Visual Integration” jest zaplanowany po M55 ([roadmapa](ROADMAP.md)). Zatwierdzona architektura go nie blokuje:

| Element | Wpływ na przyszłą integrację | Warunek realizacji |
|---|---|---|
| tokeny w JSON i dwuetapowy generator | motywy GTK i styl Qt Widgets potrzebują tych samych tokenów w innych postaciach | nowe emitery dochodzą bez zmiany etapu odczytu i walidacji; JSON instalowany w `/usr/share/tuxonui/tokens/` |
| typowane API QML | dotyczy tylko QML; inne technologie korzystają z JSON | brak |
| styl QQC2 i komponenty | Qt Widgets i GTK nie użyją stylu QQC2 | mapowanie stan → token każdej kontrolki jest dokumentowane poza QML ([komponenty, K-11](COMPONENTS.md#11-wymaganie-dokumentacyjne-k-11-mapowanie-stanów-na-tokeny)) |
| Theme Runtime | aplikacje GTK, libadwaita i Electron czytają preferencje z portalu | zależy od backendu portalu i Appearance Service w Tuxon Desktop, a nie od biblioteki |
| typografia | inne toolkity widzą Selawik przez Fontconfig | fonty i aliasy w `tuxon-fonts`, wspólne dla wszystkich toolkitów |
