# TuxonUI 0.1 — styl Qt Quick Controls (M55.3): `Tuxon.UI.Style`

Status: **zaimplementowane, oczekuje na odbiór wizualny Project Ownera** (M55.3). Wersja biblioteki 0.x: API nie jest stabilne ([architektura §5.3](../architecture/ARCHITECTURE.md#53-wersjonowanie)).

Dokument opisuje, jak aplikacja włącza styl Tuxona dla standardowych kontrolek `QtQuick.Controls`. Mapy stan → token: [CONTROLS-P0](../design-language/components/CONTROLS-P0.md). Fundamenty (`Theme`, `Typography`, `Effects`, `Surface` i inne): [FOUNDATION-API](FOUNDATION-API.md).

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
| `Popup` | `surface.overlay`, obramowanie, promień `radius.card`; popup modalny nie przyciemnia tła (TBD-C04) |

Pozostałe kontrolki `QtQuick.Controls` pochodzą ze stylu Basic (fallback). Nie są jeszcze dostosowane do TDL. Komponenty P1 powstaną w kolejnych etapach.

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

[`gallery/`](../../gallery/) to osobna aplikacja (MIT), która pokazuje fundamenty, kontrolki P0 i ich stany. Budowanie do prywatnego prefiksu, bez uprawnień administratora i bez instalacji w systemie:

```sh
gallery/run-gallery.sh                 # buduje przy pierwszym uruchomieniu, potem startuje
gallery/run-gallery.sh --scale 1.5     # skala Qt 150% tylko dla tego uruchomienia
gallery/run-gallery.sh --rebuild       # przebudowanie po zmianach w kodzie
gallery/run-gallery.sh -- --mode dark --page 4
```

Domyślny prefiks to `../TuxonUI-gallery-prefix` obok repozytorium, a program to `bin/tuxonui-gallery`. Opcje programu wypisuje `tuxonui-gallery --help`. Skala Qt (`--scale`, `QT_SCALE_FACTOR`) działa od startu programu. Skala tekstu (`Theme.textScale`) zmienia się w trakcie pracy na stronie „Skalowanie i dostępność”. Gallery nie zmienia ustawień systemu.
