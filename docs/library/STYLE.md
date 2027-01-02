# TuxonUI 0.1 — styl Qt Quick Controls (M55.3, M55.4): `Tuxon.UI.Style`

Status: kontrolki P0 **odebrane przez Project Ownera** (M55.3); kontrolki P1 **odebrane przez Project Ownera** (M55.4, 2027-01-02). Wersja biblioteki 0.x: API nie jest stabilne ([architektura §5.3](../architecture/ARCHITECTURE.md#53-wersjonowanie)).

Dokument opisuje, jak aplikacja włącza styl Tuxona dla standardowych kontrolek `QtQuick.Controls`. Mapy stan → token: [CONTROLS-P0](../design-language/components/CONTROLS-P0.md) i [COMPONENTS-P1](../design-language/components/COMPONENTS-P1.md). Komponenty złożone (`Tuxon.UI.Components`): [COMPONENTS-API](COMPONENTS-API.md). Fundamenty (`Theme`, `Typography`, `Effects`, `Surface` i inne): [FOUNDATION-API](FOUNDATION-API.md).

## 1. Włączenie stylu

Aplikacja wybiera styl **przed** załadowaniem pierwszego pliku QML:

```cpp
#include <TuxonUI/runtime.h>

int main(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
    TuxonUI::initializeStyle();   // QQuickStyle::setStyle("Tuxon.UI.Style")
    QQmlApplicationEngine engine;
    // ...
}
```

- `TuxonUI::styleName()` zwraca `"Tuxon.UI.Style"`.
- `TuxonUI::initializeStyle()` nie nadpisuje stylu wybranego jawnie zmienną `QT_QUICK_CONTROLS_STYLE`. Zwraca `true`, gdy aktywny jest styl Tuxona.
- Bez C++ styl wybiera zmienna środowiska: `QT_QUICK_CONTROLS_STYLE=Tuxon.UI.Style`.
- Plik QML importuje standardowo `import QtQuick.Controls`, bez nazwy stylu i bez numeru wersji.

## 2. Kontrolki

| Kontrolka | Warianty i zachowanie |
|---|---|
| `Label` | `text.primary`, nieaktywna `text.disabled`, odnośniki `accent.text` |
| `Button` | standardowy; akcentowy (`highlighted`); destrukcyjny (`DialogButtonBox.buttonRole: DialogButtonBox.DestructiveRole`); płaski (`flat`); przełączany (`checkable`). Enter, klawiatura numeryczna Enter i Spacja aktywują przycisk |
| `ToolButton` | płaski, kwadratowy dla samej ikony; przycisk z samą ikoną pokazuje `text` w dymku i ma go jako nazwę dostępności |
| `TextField` | powierzchnia inset; fokus edycji; pierścień przy fokusie z klawiatury; obramowanie `status.error`, gdy walidator odrzuca tekst |
| `ScrollBar`, `ScrollView` | pasek widoczny, gdy treść się nie mieści; uchwyt pogrubia się po wskazaniu |
| `ItemDelegate` | wiersz listy; bieżący lub zaznaczony ma tło `state.selected` i pasek zaznaczenia `state.indicator`; pierścień fokusu wewnątrz wiersza także `state.indicator` |
| `ToolTip` | `surface.overlay`, rola `caption` |
| `Popup` | `surface.overlay`, obramowanie, promień `radius.card`; popup modalny przyciemnia tło kolorem `surface.scrim` (Color System 1.4, D-27), niemodalny nie przyciemnia |

Kontrolki P1 (M55.4, [COMPONENTS-P1](../design-language/components/COMPONENTS-P1.md)):

| Kontrolka | Warianty i zachowanie |
|---|---|
| `CheckBox` | zaznaczenie znakiem, stan nieokreślony (`tristate`) z kreską; granica `border.control`; Spacja |
| `Switch` | położenie uchwytu pokazuje stan; Spacja; lustrzany w RTL |
| `Slider` | poziomy i pionowy; strzałki, PageUp i PageDown, Home i End (każda zmiana emituje `moved()`) |
| `ComboBox` | zamknięty jak przycisk standardowy, edytowalny jak pole tekstowe; lista bez przyciemnienia; pozycja bieżąca zaznaczona, wskazana z warstwą hover |
| `Dialog`, `DialogButtonBox` | `surface.overlay`, tytuł `heading`; modalny przyciemnia `surface.scrim`; Escape odrzuca; fokus na bezpiecznym przycisku, gdy treść go nie ustawi; `AcceptRole` i `YesRole` akcentowe, `DestructiveRole` destrukcyjny |
| `Menu`, `MenuItem`, `MenuSeparator` | bez przyciemnienia; mnemoniki (`&`), skróty z `Action.shortcut`, znacznik, podmenu, ikony; strzałki, Enter, Escape |
| `ProgressBar` | określony i nieokreślony; przy ograniczonym ruchu statyczny wzór przerywany |
| `BusyIndicator` | 8 kropek; przy ograniczonym ruchu bez obrotu; ukryty, gdy `running: false` |

Pozostałe kontrolki `QtQuick.Controls` (np. `RadioButton`, `SpinBox`, `TabBar`, `TextArea`) pochodzą ze stylu Basic (fallback). Nie są dostosowane do TDL i nie należą do zakresu M55 (P3, [komponenty §3](../architecture/COMPONENTS.md#3-kontrolki-styl-qqc2)).

### 2.1 Styl zapasowy

Gdy styl Tuxona jest aktywny, biblioteka buduje paletę i font aplikacji z tokenów. Kontrolki stylu Basic używają więc kolorów i typografii Tuxona, choć nie mają jego geometrii ani stanów. Nie są przedstawiane jako w pełni wystylizowane.

| Rola palety (Active, Inactive) | Token | Rola palety (Disabled) | Token |
|---|---|---|---|
| `Window` | `background.primary` | `Window` | `background.primary` |
| `WindowText`, `Text`, `ButtonText`, `ToolTipText` | `text.primary` | `WindowText`, `Text`, `ButtonText`, `PlaceholderText`, `Link` | `text.disabled` |
| `Base`, `Button`, `Light` | `surface.base` | `Base`, `Button`, `Light`, `Midlight`, `Highlight`, `Accent` | `state.disabled` |
| `AlternateBase` | `background.secondary` | `AlternateBase` | `background.secondary` |
| `PlaceholderText` | `text.secondary` | `Mid`, `Dark`, `Shadow` | `border.subtle` |
| `Highlight`, `Accent` | `accent.primary` | `ToolTipBase` | `surface.overlay` |
| `HighlightedText`, `BrightText` | `accent.foreground` | | |
| `Link`, `LinkVisited` | `accent.text` | | |
| `ToolTipBase` | `surface.overlay` | | |
| `Midlight` | `state.hover` | | |
| `Mid`, `Dark` | `border.control` | | |
| `Shadow` | `border.strong` | | |

- Font aplikacji to rola `body` Typography Runtime, razem ze skalą tekstu.
- Paleta i font podążają za zmianą motywu i skali tekstu. Qt dostarcza zmianę palety kontrolkom w następnej iteracji pętli zdarzeń.
- Przy innym aktywnym stylu Qt Quick Controls mechanizm nic nie robi.
- Sprawdzenie: `tests/style/tst_p1_controls.qml` (`test_70_fallback`: RadioButton, SpinBox, TextArea, TabBar w Light i Dark, przy skali tekstu 1,5, z pomiarem wyrenderowanej etykiety).

Właściwości o nazwach zaczynających się od `_tuxon` są wewnętrzne i nie należą do API.

## 3. Zasady

- Kolory, wymiary, promienie, czcionki i czasy animacji pochodzą wyłącznie z tokenów (`Theme`, `Typography`). Styl nie zawiera literałów kolorów (sprawdza to `tools/check_color_literals.py`).
- Wymiary są minimalne, a nie stałe: kontrolka rośnie z tekstem (`Theme.textScale`) i ze skalą Qt.
- `Theme.reducedMotion` wyłącza przejścia kolorów i animacje popupów.
- Podświetlenie hover jest osobną warstwą nad stanem spoczynkowym; animowane jest tylko jej krycie (wejście `motion.fast`, wyjście `motion.normal`), a warstwa pressed jest natychmiastowa. Kontrakt sprawdza `tests/style/tst_hover.qml` (m.in. wskaźnik nad kontrolką przez 10 s).
- Rozróżnialność stanów normal / hover / pressed / selected / focused / disabled i kontrast wskaźników (≥ 3:1) sprawdza macierz `tests/style/tst_state_matrix.qml` (Button, ToolButton, ItemDelegate na `surface.base` i w nawigacji, Light i Dark; 20 przypadków). Zrzut stanu jest wykonywany synchronicznie (`grabImage`), bez czekania na klatkę, której kontrolka w danym stanie może nie narysować.
- Granice funkcjonalne (R-04): przycisk standardowy i destrukcyjny oraz pole tekstowe mają w stanach aktywnych `border.control`; `tests/style/tst_style.qml` (`test_12_controlBoundary`) mierzy wyrenderowaną granicę wobec sześciu powierzchni (≥ 3:1).
- Tekst na `state.hover` i `state.pressed` ma kolor `text.primary` (R-10); `test_13_textOnStateSurfaces` sprawdza rolę i kontrast etykiet kontrolek P0. Komponenty P1 stosują tę regułę i sprawdzają ją w swoich testach ([CONTROLS-P0.md §2](../design-language/components/CONTROLS-P0.md#2-elementy-wspólne)).
- Zmiana motywu działa na żywo, bez ponownego tworzenia kontrolek.
- Styl jest napisany od podstaw na `QtQuick.Templates`. Nie kopiuje stylów Qt (sprawdza to `tools/check_style_not_copied.py`) i nie zależy od KDE, Plasmy, GTK ani Wayfire.

## 4. TuxonUI Gallery

[`gallery/`](../../gallery/) to osobna aplikacja (MIT), która pokazuje fundamenty, kontrolki P0 i P1, komponenty `Tuxon.UI.Components` i ich stany. Strony:

- Przegląd;
- Kolory;
- Typografia;
- Fundamenty;
- Kontrolki;
- Wybór i dane;
- Nawigacja i okna;
- Komunikaty i stany;
- Przykładowa aplikacja (pełna kompozycja);
- Wygląd (powierzchnie i efekty);
- Skalowanie i dostępność (skala tekstu, ograniczony ruch).

Gallery korzysta wyłącznie z zainstalowanej biblioteki (jak każda aplikacja zewnętrzna). Z pakietu Debiana `tuxonui-gallery` uruchamia się ją poleceniem `tuxonui-gallery` albo z menu; opcje: `man tuxonui-gallery` ([INSTALL §6](INSTALL.md#6-gallery-z-pakietu)). Budowanie do prywatnego prefiksu, bez uprawnień administratora i bez instalacji w systemie:

```sh
gallery/run-gallery.sh                 # buduje przy pierwszym uruchomieniu, potem startuje
gallery/run-gallery.sh --scale 1.5     # skala Qt 150% tylko dla tego uruchomienia
gallery/run-gallery.sh --rebuild       # przebudowanie po zmianach w kodzie
gallery/run-gallery.sh -- --mode dark --page 4
```

Domyślny prefiks to `../TuxonUI-gallery-prefix` obok repozytorium, a program to `bin/tuxonui-gallery`. Opcje programu wypisuje `tuxonui-gallery --help`. Skala Qt (`--scale`, `QT_SCALE_FACTOR`) działa od startu programu. Skala tekstu (`Theme.textScale`) zmienia się w trakcie pracy na stronie „Skalowanie i dostępność”. Gallery nie zmienia ustawień systemu.

### 4.1 Regresja wizualna Gallery

Test `gallery_visual_regression` porównuje zrzuty stron Gallery (Light i Dark, skala tekstu 1,0 i 2,0) z zapisanymi wzorcami w [`gallery/tests/references/`](../../gallery/tests/references/). Warunki są kontrolowane:
- renderer programowy, offscreen;
- fontconfig tylko z Selawikiem, Noto i DejaVu;
- `C.UTF-8`, prywatna magistrala D-Bus;
- motyw ikon Adwaita.

Maski ([`gallery/tests/masks.json`](../../gallery/tests/masks.json)) wyłączają obszary zależne od środowiska: wersję, diagnostykę fontów i wartości środowiska. Piksel różni się, gdy któryś kanał odbiega o więcej niż 16. Strona nie przechodzi, gdy różnych pikseli jest więcej niż 0,05%. Obszary ścisłe (`strict` w `masks.json`) chronią drobne szczegóły poniżej tego limitu, np. narożniki zaokrąglonego obramowania okna przykładowej aplikacji: jeden piksel odbiegający ponad tolerancję obszaru oblewa stronę. Dla stron niezgodnych test zapisuje obrazy `*-diff.png`.

```sh
cmake -S gallery -B build-gallery -DTUXONUI_GALLERY_VISUAL_TEST=ON -DCMAKE_PREFIX_PATH=<prefiks>
cmake --build build-gallery -j2 && ctest --test-dir build-gallery
gallery/tests/run_visual_check.sh GALLERY COMPARE SELAWIK_DIR WORKDIR --update   # nowe wzorce
```

Test wymaga fontu Selawik, a bez niego jest pomijany. Wzorce zmienia się wyłącznie po zaakceptowanej zmianie wyglądu.
