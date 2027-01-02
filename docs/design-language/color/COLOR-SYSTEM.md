# Tuxon Color System 1.4 — specyfikacja

**Obszar:** Tuxon Design Language (TDL) → kolor
**Wersja:** 1.4 (2027-01-01: token przyciemnienia modalnego `surface.scrim`, D-27); wersja 1.3: 2027-01-01 (Dark `accent.pressed` i token `border.control`, D-26); wersja 1.2: 2026-12-31 (kolory stanów hover i pressed oraz token `state.indicator`, D-25); wersja 1.1: 2026-12-31 (uzupełnienie trzech tokenów akcentu, D-24); wersja 1.0: 2026-12-18
**Status:** zatwierdzone przez Project Ownera (wartości, zasady, struktura JSON, kontrakt Adaptive Glass, kontrakt trybów); kwestie otwarte oznaczone `TBD`
**Data dokumentu:** 2026-12-18 (konsolidacja F-02 / F-03 / F-06: 2026-12-18)
**Charakter:** formalizacja decyzji projektowych podjętych przez Project Ownera. Dokument nie wprowadza nowych kolorów, tokenów ani decyzji.

## Dokumenty Color System 1.4

| Dokument | Zawartość |
|---|---|
| **COLOR-SYSTEM.md** (ten plik) | architektura, format JSON i mapowanie na QML, kontrakt trybów motywu, lista kwestii otwartych |
| [tokens/tuxon-color-tokens-1.4.json](tokens/tuxon-color-tokens-1.4.json) | **źródło prawdy** definicji kolorów (D-15) i maszynowy manifest TBD (wersja 1.4.0) |
| [tokens/tuxon-color-tokens-1.3.json](tokens/tuxon-color-tokens-1.3.json) | artefakt wersji 1.3.0, **zachowany bez zmian** dla dotychczasowych konsumentów; 1.4 nie zmienia żadnej wartości, dodaje tylko token z D-27 (sprawdza walidator) |
| [tokens/tuxon-color-tokens-1.2.json](tokens/tuxon-color-tokens-1.2.json) | artefakt wersji 1.2.0, **zachowany bez zmian** dla dotychczasowych konsumentów; w 1.3 zmieniono wyłącznie wartość wymienioną w D-26 (sprawdza walidator) |
| [tokens/tuxon-color-tokens-1.1.json](tokens/tuxon-color-tokens-1.1.json) | artefakt wersji 1.1.0, **zachowany bez zmian** dla dotychczasowych konsumentów; w 1.2 zmieniono wyłącznie wartości wymienione w D-25 (sprawdza walidator) |
| [tokens/tuxon-color-tokens-1.0.json](tokens/tuxon-color-tokens-1.0.json) | artefakt wersji 1.0.0, **zachowany bez zmian** dla dotychczasowych konsumentów; wszystkie jego wartości występują identycznie w 1.1 (sprawdza walidator) |
| [COLOR-TOKENS.md](COLOR-TOKENS.md) | tabele tokenów Modern Light i Dark Elegant (prezentacja wartości z JSON) |
| [ADAPTIVE-GLASS.md](ADAPTIVE-GLASS.md) | Adaptive Glass: wartości alfa, kontrakt Opaque / Tinted / Full Glass, rozstrzyganie efektów |
| [COLOR-ACCESSIBILITY.md](COLOR-ACCESSIBILITY.md) | wymagania WCAG 2.2 AA, macierz walidacji, wyniki obliczeń |
| [tools/validate_color_tokens.py](tools/validate_color_tokens.py) | walidator: schemat zagnieżdżonego JSON, kompletność tokenów, manifest TBD (§6 ↔ JSON `pending`), ścieżki tokenów, zgodność dokumentacji z JSON, odnośniki, obliczenia kontrastu |
| [tools/test_validate_color_tokens.py](tools/test_validate_color_tokens.py) | testy walidatora na kopiach dokumentacji (fixture) |

**Hierarchia źródeł:** wartości i decyzje zatwierdza Project Owner. **Źródłem prawdy definicji kolorów jest plik JSON** (D-15). Tabele w `COLOR-TOKENS.md` i `ADAPTIVE-GLASS.md` przedstawiają te same wartości w formie czytelnej dla człowieka i są automatycznie porównywane z JSON przez walidator. Nie istnieje drugie, równoległe źródło definicji tokenów. Rozbieżność JSON ↔ tabele jest błędem walidacji; wartości w JSON nie wolno zmieniać bez decyzji Project Ownera.

---

## 1. Kontekst

TuxonUI dostarcza warstwę wizualną Tuxon Desktop Environment (Qt 6, Qt Quick / QML, Qt Quick Controls 2): Design Language, design tokens, palety, motywy i komponenty. TDE odpowiada za logikę sesji, Wayfire, backendy, usługi i integrację systemową.

Zasada nadrzędna:

> „Projektujemy desktop nowej generacji, który użytkownik Windowsa rozumie intuicyjnie, ale którego wygląd i jakość wykonania wykraczają poza dzisiejsze standardy”.

Kierunek wizualny — **Clean Modern + Soft Glass** — jest ustalony. Color System 1.0 jest jego realizacją w warstwie koloru i nie otwiera ponownie dyskusji o kierunku.

**Izolacja (D-16):** TuxonUI nie jest sprzężony z Wayfire IPC, KDE Plasma ani backendami TDE. Integracja z TDE odbywa się wyłącznie przez jawne kontrakty i adaptery.

## 2. Decyzje zatwierdzone

Poniższe decyzje są obowiązujące (status: **ZATWIERDZONE**). D-14…D-22 zostały zatwierdzone przez Project Ownera na etapie konsolidacji (findingi F-02, F-03, F-06 audytu Codexa); D-23 — przy rozstrzyganiu sprzężenia zwrotnego portalu (`TBD-M01`); D-24 — przy wersji 1.1 (2026-12-31); D-25 — przy wersji 1.2 (2026-12-31, po ocenie wizualnej w TuxonUI Gallery).

| # | Decyzja |
|---|---|
| D-1 | Nowa paleta granatowo-błękitna **zastępuje** wcześniejszą grafitową paletę TDE. |
| D-2 | **Tuxon Blue** jest kolorem identyfikacyjnym i akcentowym. |
| D-3 | Modern Light i Dark Elegant korzystają ze **wspólnego semantycznego systemu tokenów**. |
| D-4 | Light i Dark zapewniają **równoważną funkcjonalność** (żaden tryb nie jest „drugiej kategorii”). |
| D-5 | **Zakaz wartości kolorystycznych bezpośrednio w komponentach QML** (żadnych hardcoded theme colors). |
| D-6 | Komponenty korzystają z **tokenów semantycznych**, nie z prymitywów palety. |
| D-7 | Motyw musi być **zmienialny bez restartu** aplikacji. |
| D-8 | System kolorów ma **cztery warstwy** (§3). |
| D-9 | Zatwierdzone palety: **Modern Light** i **Dark Elegant** — wartości w [JSON](tokens/tuxon-color-tokens-1.4.json), prezentowane w [COLOR-TOKENS.md](COLOR-TOKENS.md). |
| D-10 | **Adaptive Glass** jest elementem języka wizualnego; wstępnie zatwierdzone wartości `glass.surface` i `glass.border` — [ADAPTIVE-GLASS.md](ADAPTIVE-GLASS.md). |
| D-11 | Tryby motywu: **Light, Dark, System**; kolejność prac projektowych: Light → Dark → System (§5). |
| D-12 | Wymaganie docelowe dostępności: **WCAG 2.2 AA** — [COLOR-ACCESSIBILITY.md](COLOR-ACCESSIBILITY.md). |
| D-13 | Dark `accent.foreground` = `#0F1B2C` (ciemny, nie biały) — **celowo**, dla kontrastu z jasnym akcentem `#3698E6`. |
| D-14 | **Zagnieżdżona struktura JSON** odwzorowuje hierarchię API QML. Klucze nie zawierają kropek; węzeł mający własny kolor i warianty przechowuje własny kolor pod kluczem `value` (§3.3). |
| D-15 | **JSON jest źródłem prawdy** definicji kolorów. |
| D-16 | TuxonUI **nie jest sprzężony** z Wayfire IPC, KDE Plasma ani backendami TDE; integracja przez **jawne kontrakty i adaptery**. |
| D-17 | Każda powierzchnia Adaptive Glass ma **obowiązkowy wariant Opaque Surface**; Tinted Surface i Full Glass są opcjonalne; blur i przezroczystość nie mogą wpływać na czytelność ani funkcjonalność — [ADAPTIVE-GLASS.md §5](ADAPTIVE-GLASS.md#5-kontrakt-wariantów-powierzchni). |
| D-18 | Efekty rozstrzyga się z **User Preferences** i **System Capabilities** do **Resolved Effects**; TuxonUI definiuje wygląd i warianty, TDE lub jawny adapter dostarcza preferencje i możliwości, resolver wybiera bezpieczny wariant — [ADAPTIVE-GLASS.md §6](ADAPTIVE-GLASS.md#6-architektura-odpowiedzialności-i-rozstrzyganie-efektów). |
| D-19 | **TDE Appearance Service** jest właścicielem preferencji wyglądu Tuxona. **XDG Desktop Portal Settings** jest standardowym interfejsem odczytu dla klientów, nie miejscem zapisu preferencji TDE (§5.1). |
| D-20 | Tryby użytkownika `system` / `light` / `dark`; jawny wybór ma pierwszeństwo; `system` podąża za środowiskiem; przy braku rozstrzygającej informacji **fallback `light`**, z rozróżnieniem diagnostycznym przyczyn (§5.3–§5.6). |
| D-21 | **Trwale zapisywany jest wybór użytkownika** (`appearance.colorScheme`), nigdy motyw wynikowy; wybór przetrwa restart TDE, wylogowanie i restart komputera (§5.7). |
| D-22 | Zmiana preferencji środowiska aktualizuje motyw **bez restartu** aplikacji i sesji, wyłącznie w trybie `system` (§5.8). |
| D-23 | **TDE Appearance Service jest jedynym wewnętrznym źródłem prawdy** o `colorScheme`, `environmentPreference` i `resolvedScheme`. XDG Desktop Portal Settings jest **interfejsem publikacji** motywu wynikowego dla aplikacji zewnętrznych; TDE **nie odczytuje własnej publikacji** jako preferencji środowiska. `environmentPreference` pochodzi z **niezależnego źródła**; jego brak = No preference; fallback `light`. Portal publikuje zawsze `2` (`light`) lub `1` (`dark`), nigdy `0` jako tryb `system`. Zmiana wyboru użytkownika lub niezależnej preferencji aktualizuje motyw i publikację bez restartu (§5.2–§5.9). |
| D-24 | **Uzupełnienie asymetrii akcentu (wersja 1.1, 2026-12-31):** Dark `accent.strong` = `#65B4F5`, Dark `accent.bright` = `#55A9EF`, Light `accent.pressed` = `#185FA8`. Są to wartości już zatwierdzone w rampie akcentu; żadna istniejąca wartość się nie zmienia. Zamyka `TBD-C01`…`TBD-C03` (§6.1). Kontrast par z `accent.foreground`: [COLOR-ACCESSIBILITY.md §4](COLOR-ACCESSIBILITY.md#4-macierz-walidacji--wyniki-obliczeń). |
| D-25 | **Stany interakcji (wersja 1.2, 2026-12-31):** `state.hover` = Light `#C4DDF7`, Dark `#365979` (było `#E8F1FA`, `#29425F`); `state.pressed` = Light `#ACCEF0`, Dark `#42668A` (było `#DCEAF8`, `#304B6A`). Nowy token **`state.indicator`** = Light `#185FA8`, Dark `#91CCFA`: kolor wskaźników zaznaczenia i fokusu rysowanych na neutralnych powierzchniach stanów selected, hover i pressed (np. pasek zaznaczenia i pierścień fokusu wewnątrz wiersza listy). Nie zastępuje `accent.primary` ani `state.focus` i nie jest używany na wypełnieniach akcentowych ani destrukcyjnych (tam nie osiąga 3:1). Pozostałe wartości bez zmian. Kontrast: [COLOR-ACCESSIBILITY.md §4](COLOR-ACCESSIBILITY.md#4-macierz-walidacji--wyniki-obliczeń) (kat. B, H, K). |
| D-26 | **Dostępność kontrolek (wersja 1.3, 2027-01-01):** Dark `accent.pressed` = `#2984EA` (było `#2676D2`): `accent.foreground` osiąga na nim 4.60:1 zamiast 3.79:1 (R-03); `accent.foreground`, pozostałe tokeny akcentu i paleta Light bez zmian. Nowy token **`border.control`** = Light `#6685A5`, Dark `#748BA2`: funkcjonalna granica kontrolki interaktywnej, którą rozpoznaje się wyłącznie po obramowaniu (WCAG 2.2, 1.4.11); co najmniej 3:1 wobec każdej powierzchni tła (R-04). `border.subtle`, `border.default` i `border.strong` zachowują wartości i funkcje; karty, okna, panele i separatory nie używają `border.control`. Reguła R-10: zwykły tekst na `state.hover` i `state.pressed` używa `text.primary`; `text.secondary` tylko po potwierdzeniu kontrastu z rzeczywistą powierzchnią. Kontrast: [COLOR-ACCESSIBILITY.md §4](COLOR-ACCESSIBILITY.md#4-macierz-walidacji--wyniki-obliczeń) (kat. C, L). |
| D-27 | **Przyciemnienie modalne (wersja 1.4, 2027-01-01, zamyka `TBD-C04`):** nowy token **`surface.scrim`** = kolor `surface.backdrop` z kryciem, zapis `#AARRGGBB`: Light `#6617283A` (40%), Dark `#8F050B14` (56%). Wartość `surface.backdrop` bez zmian. Zakres: wyłącznie warstwa pod modalnym dialogiem i modalnym popupem; menu, listy rozwijane, dymki i popupy niemodalne nie przyciemniają tła. Przyciemnienie nie jest efektem Adaptive Glass: nie zależy od trybu Opaque, ograniczenia przezroczystości ani kompozytora. W Dark odcięcie dialogu od przyciemnionego tła jest niewielkie (ok. 1.4:1), dlatego granicę dialogu nadal wyznaczają kolor `surface.overlay` i obramowanie. Kontrast: [COLOR-ACCESSIBILITY.md §4.5](COLOR-ACCESSIBILITY.md#45-przyciemnienie-modalne-surfacescrim-d-27-wersja-14). |

Termin „publikacja” w D-23 oznacza udostępnienie wartości przez implementację backendu `org.freedesktop.impl.portal.Settings`, a nie zapis przez read-only interfejs klienta `org.freedesktop.portal.Settings` (§5.5).

## 3. Architektura — cztery warstwy

```
┌──────────────────────────────────────────────────────────┐
│ 4. Components      komponenty QML / styl QQC2            │  używają WYŁĄCZNIE warstwy 2
├──────────────────────────────────────────────────────────┤
│ 3. Resolved Theme  aktywna konfiguracja motywu           │  Light | Dark (System → jeden z nich)
├──────────────────────────────────────────────────────────┤
│ 2. Semantic tokens role kolorów: background.primary, …   │  wspólne nazwy dla Light i Dark
├──────────────────────────────────────────────────────────┤
│ 1. Palette primitives  bazowe wartości kolorystyczne     │  wartości HEX
└──────────────────────────────────────────────────────────┘
```

1. **Palette primitives** — bazowe wartości kolorystyczne (HEX). Prymitywy nie są używane bezpośrednio przez komponenty.
2. **Semantic tokens** — semantyczne role kolorów (np. `text.primary`, `surface.raised`, `state.focus`). Zestaw nazw jest wspólny dla obu motywów (D-3).
3. **Resolved Theme** — aktywna konfiguracja: przypisanie każdemu tokenowi semantycznemu wartości z motywu wynikowego (§5). Zmiana motywu podmienia Resolved Theme w czasie działania (D-7).
4. **Components** — komponenty QML i styl Qt Quick Controls 2. Odczytują kolory wyłącznie z tokenów semantycznych Resolved Theme (D-5, D-6).

**Stan warstwy 1 w wersji 1.0:** zatwierdzone palety zostały przekazane jako przypisania *token semantyczny → HEX* dla każdego motywu. Osobna, nazwana warstwa prymitywów (np. rampa `blue-500`) **nie została zdefiniowana** — `TBD-A02`. Do czasu decyzji wartości HEX z JSON pełnią rolę prymitywów.

### 3.1 Kontrakt API

Status: **struktura ścieżek ZATWIERDZONA (D-14)**; techniczna realizacja typu QML — `TBD-A01` (nie jest implementowana w tym etapie).

Ścieżka QML odpowiada 1:1 ścieżce w JSON: `themes.<motyw wynikowy>.colors.<…>` ↔ `TuxonTheme.colors.<…>`.

```
TuxonTheme.colors.background.primary
TuxonTheme.colors.surface.base
TuxonTheme.colors.surface.raised
TuxonTheme.colors.text.primary
TuxonTheme.colors.text.secondary
TuxonTheme.colors.accent.primary
TuxonTheme.colors.accent.hover
TuxonTheme.colors.status.success.value
TuxonTheme.colors.status.success.surface
TuxonTheme.colors.status.error.value
TuxonTheme.colors.border.default
TuxonTheme.colors.state.focus
TuxonTheme.colors.state.selection.background
TuxonTheme.colors.glass.surface
```

Wszystkie powyższe ścieżki istnieją w obu motywach (sprawdza walidator).

### 3.2 Grupy tokenów semantycznych

| Grupa | Przeznaczenie |
|---|---|
| `background` | tła najniższego poziomu (okno, obszar roboczy) |
| `surface` | powierzchnie komponentów i warstw (karty, panele, menu, nakładki, tło zaciemniające); przyciemnienie modalne z kanałem alfa (`surface.scrim`, od 1.4) |
| `text` | kolory tekstu i ikon tekstowych |
| `accent` | Tuxon Blue: akcent, wypełnienia akcentowe, tekst akcentowy |
| `state` | stany interakcji: hover, pressed, selected, focus, wskaźnik na powierzchniach stanów (`state.indicator`, od 1.2), disabled, zaznaczenie tekstu |
| `status` | komunikaty statusu: success, warning, error, info (kolor + powierzchnia) |
| `border` | obramowania i separatory; funkcjonalna granica kontrolek interaktywnych (`border.control`, od 1.3) |
| `glass` | powierzchnie Adaptive Glass (kolory z kanałem alfa) |

### 3.3 Format JSON i mapowanie na QML (D-14, D-15)

Struktura pliku [tokens/tuxon-color-tokens-1.4.json](tokens/tuxon-color-tokens-1.4.json) (identyczna w wersjach 1.0–1.3):

```
{
  "name", "version", "status", "description", "notation",
  "themes": {
    "light": { "id", "displayName", "colors": { <grupa>: { … } } },
    "dark":  { "id", "displayName", "colors": { <grupa>: { … } } }
  },
  "pendingNote", "pending": [ <pozycje manifestu TBD, §6> ]
}
```

Reguły drzewa kolorów (`colors`):

1. **Hierarchia = obiekty.** Każdy poziom ścieżki to osobny obiekt JSON. Klucze zawierają wyłącznie małe litery `a–z`; **kropka nigdy nie występuje w kluczu**.
2. **Węzeł jest albo obiektem, albo liściem koloru** — nigdy jednym i drugim. Liść to ciąg HEX.
3. **Klucz zarezerwowany `value`.** Jeżeli rola ma własny kolor *i* warianty, jest obiektem, a jej własny kolor znajduje się pod `value`. `value` jest zawsze liściem i nie służy do innych celów.
4. **Nazwa semantyczna tokenu** to ścieżka bez końcowego `.value`. Nazwy w tabelach dokumentacji, macierzy kontrastu i rekomendacjach są nazwami semantycznymi.
5. **Grupy** (§3.2) są obiektami na pierwszym poziomie `colors`; zestaw grup jest wspólny dla obu motywów.
6. **Notacja**: `#RRGGBB` dla wszystkich grup poza `glass`; `#AARRGGBB` (alfa pierwsza, notacja Qt) w grupie `glass` — [ADAPTIVE-GLASS.md §3.1](ADAPTIVE-GLASS.md#31-notacja-aarrggbb).

Przykład (wartości z palety Modern Light):

```json
"status": {
  "success": { "value": "#176B3A", "surface": "#E7F5EC" }
},
"state": {
  "selection": { "background": "#D5E8FC", "foreground": "#17283A" }
}
```

Tokeny, których nazwa semantyczna różni się od ścieżki JSON/QML (pełna lista, sprawdzana przez walidator):

| Nazwa semantyczna | Ścieżka JSON / QML |
|---|---|
| `status.success` | `status.success.value` |
| `status.warning` | `status.warning.value` |
| `status.error` | `status.error.value` |
| `status.info` | `status.info.value` |

Pozostałe tokeny mają ścieżkę identyczną z nazwą semantyczną (np. `state.selection.background`, `background.primary`).

Token bez wartości w danym motywie nie występuje w drzewie tego motywu; plik nie zawiera `null` ani wartości zastępczych. W wersji 1.0 dotyczyło to `TBD-C01`…`TBD-C03`; w wersjach 1.1–1.4 wszystkie tokeny mają wartości w obu motywach (D-24, D-25, D-26, D-27). Reguła obowiązuje dla przyszłych tokenów. Zachowanie API dla takich ścieżek należy do `TBD-A01`.

## 4. Zasady stosowania

1. **Tokeny, nie wartości.** Komponent nie zawiera literałów koloru motywu (`"#2676D2"`, `Qt.rgba(...)`, `Qt.lighter(...)` na wartościach motywu itp.). Każdy kolor pochodzi z tokenu semantycznego.
2. **Semantyka, nie wygląd.** Wybór tokenu wynika z roli elementu (np. tekst drugorzędny → `text.secondary`), a nie z pożądanego odcienia.
3. **Wspólne nazwy.** Komponent nie rozgałęzia logiki na „jeśli dark, to …” w celu wyboru koloru. Różnice między motywami istnieją wyłącznie w wartościach tokenów.
4. **Równoważność trybów.** Każda funkcja dostępna w Light jest dostępna w Dark i odwrotnie. Asymetrie w palecie (tokeny zdefiniowane tylko w jednym motywie) są oznaczone `TBD` i wymagają decyzji (§6).
5. **Zmiana w locie.** Zmiana motywu nie wymaga restartu; komponenty reagują na zmianę Resolved Theme.
6. **Efekty są opcjonalne.** Czytelność i działanie nie mogą zależeć od blur ani przezroczystości — każda powierzchnia glass ma Opaque Surface (D-17).
7. **Dostępność jest weryfikowana, nie zakładana.** Para kolorów nie jest uznawana za zgodną z WCAG bez obliczenia i walidacji w kontekście — [COLOR-ACCESSIBILITY.md](COLOR-ACCESSIBILITY.md).
8. **Tekst na powierzchniach stanów (R-10, D-26).** Zwykły tekst na `state.hover` i `state.pressed` używa `text.primary`. `text.secondary` (i słabsze role tekstu) jest dozwolony na tych powierzchniach wyłącznie po potwierdzeniu kontrastu ≥ 4.5:1 z rzeczywistą powierzchnią, w teście komponentu. Dotyczy istniejących i przyszłych komponentów.
9. **Granice funkcjonalne (R-04, D-26).** Kontrolka interaktywna, której obszaru nie wyznacza wypełnienie kontrastujące z tłem, ma w stanie aktywnym granicę `border.control`. Hover i pressed nie osłabiają tej granicy. Stan nieaktywny używa `border.subtle`. Granice kart, okien, paneli i separatorów pozostają przy `border.default` i `border.subtle`.

Zasady 1–3 są przygotowane do automatycznej kontroli (lint) w przyszłej implementacji; narzędzie lintujące nie jest częścią tego etapu.

## 5. Tryby motywu — kontrakt System Color Scheme

Status: **ZATWIERDZONE** (D-11, D-19…D-23). Kolejność prac projektowych: **Light → Dark → System**; Light jest pierwszym projektowanym wariantem. Ten rozdział opisuje kontrakt, a nie implementację: usługa TDE, backend portalu i mechanizm QML nie są częścią tego etapu.

> **Status specyfikacji.** Ten rozdział (F-06, D-19…D-23) określa **zasady i granice architektoniczne** trybu System. **Nie jest kompletną specyfikacją implementacyjną.** Pozycja `TBD-M01` pozostaje otwarta.

| Zatwierdzone na poziomie architektury | Otwarte przed implementacją (`TBD-M01`) |
|---|---|
| TDE Appearance Service jako właściciel preferencji i jedyne wewnętrzne źródło prawdy o `colorScheme`, `environmentPreference`, `resolvedScheme` | **właściciel i mechanizm** (kanał) niezależnego źródła `environmentPreference` |
| rozdzielenie wejścia (preferencja środowiska) od wyjścia (publikacja dla aplikacji zewnętrznych); zakaz odczytu własnej publikacji | **sposób zapewnienia niezależności** tego źródła od publikacji portalowej TDE — samo określenie „niezależne” nie jest gwarancją techniczną |
| priorytet `light`/`dark` > `system`; fallback `light`; brak źródła = No preference | **kontrakt TDE Appearance Service → TuxonUI** (interfejs, transport, adapter) |
| publikacja wyniku: `light` → `2`, `dark` → `1`, nigdy `0` jako tryb `system` | **reprezentacja stanów, błędów i braku dostępności źródła** w kontrakcie |
| trwały zapis wyłącznie `colorScheme`; aktualizacja bez restartu | szczegóły integracji i aktualizacji |

**Warunek rozpoczęcia implementacji trybu System:** osobne rozstrzygnięcie wszystkich pozycji z prawej kolumny. Ten dokument celowo nie wybiera mechanizmu technicznego ani nie projektuje API. Nazwy pól i przyczyn w §5.6 i §5.10 są robocze.

### 5.1 Odpowiedzialność

| Strona | Odpowiada za | Nie odpowiada za |
|---|---|---|
| **TDE Appearance Service** | **jedyne wewnętrzne źródło prawdy** o `colorScheme` (wybór użytkownika), `environmentPreference` (preferencja środowiska) i `resolvedScheme` (motyw wynikowy) — D-23; trwały zapis wyboru użytkownika (§5.6); pozyskanie `environmentPreference` z **niezależnego źródła** (§5.4); rozstrzygnięcie motywu wynikowego wg §5.3; udostępnienie stanu TuxonUI **bezpośrednio przez kontrakt TDE**; dostarczanie i aktualizacja wynikowej wartości `color-scheme` w **implementacji backendu** portalu (`org.freedesktop.impl.portal.Settings`, §5.5) | wygląd i wartości kolorów; **odczyt własnej publikacji portalowej** jako wejścia (zakaz, D-23); zapis przez interfejs klienta `org.freedesktop.portal.Settings` (jest read-only) |
| **TuxonUI** | palety, tokeny, Resolved Theme; zastosowanie stanu dostarczonego przez kontrakt TDE (lub adapter) bez restartu | odczyt portalu, zapis preferencji, rozstrzyganie trybu System, logika sesji; brak zależności od Wayfire IPC, KDE Plasma i backendów TDE (D-16) |
| **XDG Desktop Portal Settings — implementacja backendu** (`org.freedesktop.impl.portal.Settings`) | interfejs, przez który backend dostarcza frontendowi portalu wartości ustawień; po stronie TDE udostępnia wynikową wartość `color-scheme` (przestrzeń `org.freedesktop.appearance`) i sygnalizuje jej zmiany | nie jest wewnętrznym źródłem prawdy TDE ani miejscem zapisu preferencji użytkownika |
| **XDG Desktop Portal Settings — interfejs klienta** (`org.freedesktop.portal.Settings`) | **read-only** interfejs dla aplikacji zewnętrznych: odczyt `color-scheme`, sygnał `SettingChanged` | **nie jest interfejsem zapisu**; nie jest wejściem `environmentPreference` dla TDE |
| **Aplikacje zewnętrzne** (GTK, Qt, Flatpak) | odczyt opublikowanego schematu przez `org.freedesktop.portal.Settings`; odbiór zmian przez `SettingChanged` | — |

### 5.2 Rozdzielenie odczytu od publikacji

Wejście (preferencja środowiska) i wyjście (publikacja portalowa) są rozdzielone:

```
  niezależne źródło preferencji środowiska ─── odczyt ───┐        (mechanizm: TBD-M01)
                                                         ▼
  wybór użytkownika (colorScheme, trwały) ──▶  TDE Appearance Service
                                               colorScheme · environmentPreference · resolvedScheme
                                               resolver (§5.3)
                                                │                         │
                                     kontrakt TDE (bezpośrednio)   dostarczenie resolvedScheme
                                                ▼                         ▼
                                             TuxonUI           implementacja backendu (po stronie TDE)
                                                               org.freedesktop.impl.portal.Settings
                                                               color-scheme: 2 (light) / 1 (dark)
                                                                          │
                                                                          ▼
                                                               frontend xdg-desktop-portal
                                                               org.freedesktop.portal.Settings (read-only)
                                                                          │  odczyt + SettingChanged
                                                                          ▼
                                                                aplikacje zewnętrzne
                                                                          ╳
                     publikacja TDE NIE wraca jako environmentPreference; TDE nie zapisuje
                     przez org.freedesktop.portal.Settings
```

Zasady (D-23):

1. TDE **nie odczytuje własnej publikacji portalowej** jako wejściowej preferencji środowiska. Wyklucza to sprzężenie zwrotne, w którym w trybie `system` TDE czytałby wartość, którą sam publikuje.
2. Portal nie jest wewnętrznym źródłem prawdy dla TDE.
3. TuxonUI otrzymuje stan bezpośrednio z kontraktu TDE, nie przez portal.
4. Nie istnieje drugi system preferencji, osobne ustawienie „Desktop Color Scheme” ani alternatywny resolver.

### 5.3 Tryby użytkownika i priorytet

| Wartość `colorScheme` | Znaczenie |
|---|---|
| `system` | Tuxon podąża za preferencją środowiska |
| `light` | zawsze Modern Light |
| `dark` | zawsze Dark Elegant |

Innych wartości nie ma. Motyw wynikowy (`resolvedScheme`) przyjmuje wyłącznie `light` lub `dark`.

Priorytet:

1. Jawny wybór użytkownika `light` lub `dark` ma **pierwszeństwo** przed preferencją środowiska.
2. W trybie `system` Tuxon **podąża za preferencją środowiska**.
3. Przy braku rozstrzygającej informacji stosowany jest **fallback `light`**.

Rozstrzygnięcie wykonuje TDE Appearance Service (jedyne źródło prawdy o `resolvedScheme`). Forma, w jakiej stan trafia do TuxonUI, należy do kontraktu technicznego (`TBD-M01`).

### 5.4 Preferencja środowiska — niezależne źródło

- `environmentPreference` pochodzi z **niezależnego źródła**, niezależnego od publikacji TDE do XDG Desktop Portal (D-23). Konkretny mechanizm dostarczania jest otwarty (`TBD-M01`).
- Jeśli TDE **nie ma dostępu** do takiego źródła, stan jest interpretowany jako **No preference**. Nie tworzy się dodatkowego mechanizmu preferencji tylko po to, by uniknąć tego przypadku.
- Logiczne wartości `environmentPreference`: `dark`, `light`, brak preferencji. Jeżeli niezależne źródło przekazuje wartość w semantyce XDG `color-scheme`, obowiązuje interpretacja:

| Wartość źródła | Znaczenie | `environmentPreference` | Wynik w trybie `system` |
|---|---|---|---|
| `0` | No preference | brak | `light` (fallback) |
| `1` | Prefer dark | `dark` | `dark` |
| `2` | Prefer light | `light` | `light` |
| inna | nieznana wartość — brak rozstrzygającej preferencji | brak | `light` (fallback) |

**Samodzielne środowisko TDE.** Gdy TDE działa jako jedyne środowisko sesji i nie ma niezależnego źródła preferencji:

1. brak niezależnego źródła oznacza **No preference**;
2. No preference prowadzi do **fallbacku `light`** (w trybie `system`), a backend portalu udostępnia `2`;
3. **nie wolno** używać własnej publikacji portalowej TDE (ani odczytu `color-scheme` przez `org.freedesktop.portal.Settings`, które zwróciłoby tę publikację) jako źródła `environmentPreference`.

Użytkownik uzyskuje ciemny motyw jawnym wyborem `dark`.

### 5.5 Publikacja motywu wynikowego dla aplikacji zewnętrznych

Backend portalu publikuje **zawsze konkretny motyw wynikowy** (D-23). „Publikacja” oznacza udostępnienie wartości przez implementację backendu, a nie zapis przez interfejs klienta:

1. TDE Appearance Service rozstrzyga `resolvedScheme` (§5.3).
2. TDE dostarcza lub aktualizuje wynikową wartość `color-scheme` poprzez implementację backendu XDG Desktop Portal Settings — zgodnie z rolą interfejsu `org.freedesktop.impl.portal.Settings`.
3. Aplikacje zewnętrzne odczytują wartość przez `org.freedesktop.portal.Settings`.
4. Aplikacje zewnętrzne otrzymują zmiany przez sygnał `SettingChanged`.
5. TDE **nie zapisuje** wartości przez read-only interfejs klienta `org.freedesktop.portal.Settings`.
6. TDE **nie odczytuje** własnej publikacji jako `environmentPreference`.

Który komponent TDE realizuje implementację backendu i jak jest zarejestrowany, należy do szczegółów integracji (`TBD-M01`).


| `resolvedScheme` | XDG `color-scheme` |
|---|---:|
| `light` | `2` |
| `dark` | `1` |

- Wartość `0` **nie jest publikowana** jako reprezentacja trybu `system`. `0` oznacza No preference, a nie automatyczny tryb TDE.
- Publikowany jest wynik, nie wybór użytkownika: przy `colorScheme = system` i No preference publikowane jest `2` (wynik `light`).
- Zmiana publikowanej wartości dociera do aplikacji zewnętrznych jako `SettingChanged` (przestrzeń `org.freedesktop.appearance`, klucz `color-scheme`) z interfejsu `org.freedesktop.portal.Settings`.

### 5.6 Fallback i diagnostyka

Fallback `light` obowiązuje w trybie `system`, gdy:

| Sytuacja | Wynik wizualny | Publikacja | Przyczyna diagnostyczna (nazwa robocza) |
|---|---|---:|---|
| źródło zwraca No preference | `light` | `2` | `no-preference` |
| brak niezależnego źródła (interpretowany jako No preference) | `light` | `2` | `source-unavailable` |
| błąd odczytu źródła | `light` | `2` | `read-error` |
| wartość nieznana | `light` | `2` | `unknown-value` |

Sytuacje te prowadzą do tego samego wyniku wizualnego, ale **muszą pozostać rozróżnialne diagnostycznie** (np. w logach lub stanie kontraktu). Nazwy przyczyn są robocze; sposób reprezentacji stanów i błędów w kontrakcie należy do `TBD-M01`.

### 5.7 Trwałość

Trwale zapisywany jest **wyłącznie wybór użytkownika**:

```json
{
  "appearance": {
    "colorScheme": "system"
  }
}
```

- Dozwolone wartości `colorScheme`: `system`, `light`, `dark`.
- **Motyw wynikowy nie jest zapisywany** jako preferencja — jest obliczany dynamicznie z wyboru użytkownika, preferencji środowiska i reguły fallbacku. Wartość publikowana w portalu również nie jest preferencją.
- Wybór przetrwa restart TDE, wylogowanie i restart komputera.
- Właścicielem zapisu jest TDE Appearance Service (D-19). Powyższy fragment opisuje logiczną postać preferencji; lokalizacja i format nośnika — `TBD-M03`.

### 5.8 Aktualizacja w czasie działania

- Zmiana **wyboru użytkownika** lub **niezależnej preferencji środowiska** powoduje ponowne rozstrzygnięcie `resolvedScheme`, aktualizację stanu dla TuxonUI i aktualizację publikowanej wartości — **bez restartu TDE ani aplikacji** (D-22, D-23).
- W trybie `light` lub `dark` zmiana preferencji środowiska **nie wpływa** na wygląd Tuxona ani na publikowaną wartość.
- Ponowne wybranie `system` przywraca podążanie za preferencją środowiska (z jej bieżącą wartością).
- Sygnał `SettingChanged`, wynikający ze zmiany wartości w backendzie TDE, informuje aplikacje zewnętrzne; TDE nie traktuje go jako wejścia.

### 5.9 Tabela rozstrzygania motywu

| `colorScheme` | Stan preferencji środowiska | `resolvedScheme` | Publikacja `color-scheme` | Przyczyna |
|---|---|---|---:|---|
| `light` | dowolny | `light` | `2` | wybór użytkownika |
| `dark` | dowolny | `dark` | `1` | wybór użytkownika |
| `system` | Prefer dark | `dark` | `1` | preferencja środowiska |
| `system` | Prefer light | `light` | `2` | preferencja środowiska |
| `system` | No preference | `light` | `2` | `no-preference` |
| `system` | brak niezależnego źródła | `light` | `2` | `source-unavailable` |
| `system` | błąd odczytu | `light` | `2` | `read-error` |
| `system` | wartość nieznana | `light` | `2` | `unknown-value` |

### 5.10 Logiczny model stanu (nazwy robocze)

Stan, którego jedynym wewnętrznym źródłem prawdy jest TDE Appearance Service (D-23). Kontrakt TDE → TuxonUI musi umożliwiać jego przekazanie; forma techniczna, w tym reprezentacja stanów i błędów — `TBD-M01`.

| Pole | Wartości | Uwagi |
|---|---|---|
| `colorScheme` | `system` / `light` / `dark` | wybór użytkownika (trwały) |
| `environmentPreference` | `dark` / `light` / brak | z niezależnego źródła; nigdy z własnej publikacji portalowej |
| `environmentStatus` | `ok` / `no-preference` / `source-unavailable` / `read-error` / `unknown-value` | rozróżnienie diagnostyczne |
| `resolvedScheme` | `light` / `dark` | wybiera paletę Resolved Theme i wartość publikacji (`2` / `1`); nie jest trwały |

### 5.11 Kwestie otwarte trybów

| ID | Rozstrzygnięte | Pozostaje otwarte |
|---|---|---|
| `TBD-M01` | D-19: właściciel, rola portalu, kanał do TuxonUI; D-23: jedyne źródło prawdy, portal jako publikacja, zakaz odczytu własnej publikacji, niezależne źródło, fallback `light`, publikacja `1`/`2` | właściciel i mechanizm niezależnego źródła `environmentPreference` oraz gwarancja jego niezależności od publikacji portalowej TDE; kontrakt techniczny TDE Appearance Service → TuxonUI; reprezentacja stanów, błędów i braku dostępności źródła; szczegóły integracji i aktualizacji — **warunek rozpoczęcia implementacji trybu System** |
| `TBD-M02` | D-20: fallback `light` i rozróżnienie diagnostyczne | brak zakresu merytorycznego — formalne zamknięcie wymaga potwierdzenia Project Ownera |
| `TBD-M03` | D-21: co i jak długo jest zapisywane, właściciel zapisu | lokalizacja i format nośnika; obsługa nieprawidłowej zapisanej wartości |

## 6. Kwestie oczekujące na decyzję (manifest TBD)

Status wszystkich pozycji: **TBD — wymaga decyzji Project Ownera.** Kolumna „Decyzje częściowe” wskazuje decyzje, które rozstrzygnęły część zakresu pozycji; pozycja pozostaje otwarta do formalnego zamknięcia przez Project Ownera. Ten manifest jest odwzorowany w JSON (`pending`) i porównywany przez walidator.

| ID | Kwestia | Dokument | Decyzje częściowe | Pozostaje otwarte |
|---|---|---|---|---|
| `TBD-A01` | Ostateczna postać kontraktu API `TuxonTheme.colors.*` (w tym konwencja dla tokenów z wariantami potomnymi) | §3.1 | D-14 | Realizacja typu QML (obiekt motywu, typy właściwości, sposób podmiany Resolved Theme) oraz zachowanie ścieżek tokenów bez wartości w jednym motywie (`TBD-C01`…`TBD-C03`) |
| `TBD-A02` | Czy wprowadzić osobną, nazwaną warstwę prymitywów palety (rampy), czy prymitywami pozostają wartości HEX tokenów | §3 | — | całość |
| `TBD-C05` | `text.inverse` — brak sparowanej „powierzchni odwróconej” | [COLOR-TOKENS.md](COLOR-TOKENS.md) | — | całość |
| `TBD-G01` | Nieprzezroczysty fallback powierzchni glass | [ADAPTIVE-GLASS.md](ADAPTIVE-GLASS.md) | D-17 | Kolor Opaque Surface dla Light i Dark (przypisanie istniejącego tokenu nieprzezroczystego albo inna wartość; wspólny dla wszystkich powierzchni czy per rodzaj powierzchni) |
| `TBD-G02` | `glass.highlight` | [ADAPTIVE-GLASS.md](ADAPTIVE-GLASS.md) | — | całość |
| `TBD-G03` | `glass.scrim` | [ADAPTIVE-GLASS.md](ADAPTIVE-GLASS.md) | — | całość |
| `TBD-G04` | Poziomy intensywności glass (subtle / standard / prominent) i ich przypisanie do rodzajów powierzchni | [ADAPTIVE-GLASS.md](ADAPTIVE-GLASS.md) | — | całość |
| `TBD-G05` | Źródło sygnału reduced transparency i mechanizm przełączenia | [ADAPTIVE-GLASS.md](ADAPTIVE-GLASS.md) | D-16, D-18 | Konkretny sygnał reduced transparency dostarczany przez TDE lub adapter, jego relacja do przełącznika przezroczystości oraz forma techniczna kontraktu |
| `TBD-G06` | Parametry i wykonawca blur (promień, kompozytor Wayfire czy scena Qt Quick) | [ADAPTIVE-GLASS.md](ADAPTIVE-GLASS.md) | D-16, D-18 | Promień/siła blur oraz wykonawca efektu (kompozytor czy scena Qt Quick) w granicach izolacji D-16 |
| `TBD-M01` | Źródło preferencji systemowej | §5 | D-19, D-23 | Właściciel i konkretny mechanizm (kanał) niezależnego źródła `environmentPreference` oraz sposób zapewnienia jego niezależności od publikacji portalowej TDE; dokładny kontrakt techniczny TDE Appearance Service → TuxonUI; sposób reprezentacji stanów, błędów i braku dostępności źródła w kontrakcie; szczegóły integracji i aktualizacji |
| `TBD-M02` | Zachowanie przy braku sygnału systemowego | §5 | D-20 | Brak otwartego zakresu merytorycznego; formalne zamknięcie pozycji wymaga potwierdzenia Project Ownera |
| `TBD-M03` | Mechanizm zapisu preferencji użytkownika | §5 | D-21 | Lokalizacja i format nośnika zapisu oraz obsługa nieprawidłowej zapisanej wartości `appearance.colorScheme` |
| `TBD-V01` | Metoda i narzędzia walidacji w renderowanym UI (zrzuty, pomiar, testy z czytnikiem ekranu) | [COLOR-ACCESSIBILITY.md](COLOR-ACCESSIBILITY.md) | — | całość |

Rekomendacje dostępności wynikające z obliczeń kontrastu (np. `text.tertiary` w Light) są opisane osobno w [COLOR-ACCESSIBILITY.md §5](COLOR-ACCESSIBILITY.md#5-rekomendacje-dla-project-ownera) jako `R-xx`. Są to propozycje, nie zmiany palety.

### 6.1 Pozycje zamknięte

Pozycje zamknięte decyzją Project Ownera. Nie należą do manifestu otwartych pozycji ani do JSON `pending`; ich identyfikatory pozostają zarezerwowane.

| ID | Kwestia | Zamknięcie | Decyzja |
|---|---|---|---|
| `TBD-C01` | `accent.strong` — brak odpowiednika w Dark Elegant | 2026-12-31, wersja 1.1 | D-24: Dark `#65B4F5` |
| `TBD-C02` | `accent.bright` — brak odpowiednika w Dark Elegant | 2026-12-31, wersja 1.1 | D-24: Dark `#55A9EF` |
| `TBD-C03` | `accent.pressed` — brak odpowiednika w Modern Light | 2026-12-31, wersja 1.1 | D-24: Light `#185FA8` |
| `TBD-C04` | `surface.backdrop` — sposób użycia (krycie warstwy zaciemniającej, zakres zastosowań) | 2027-01-01, wersja 1.4 | D-27: token `surface.scrim` (Light 40%, Dark 56%), tylko pod modalnym dialogiem i popupem |

## 7. Poza zakresem wersji 1.0

Ten dokument nie definiuje: implementacji QML/C++, singletonów, stylu Qt Quick Controls 2, usługi TDE Appearance Service, backendu XDG Desktop Portal, zmian w TDE, typografii, spacingu, promieni, elewacji ani ruchu. Te obszary są dokumentowane lub implementowane osobno.
