# Color Accessibility & Validation 1.4

**Część:** [Tuxon Color System 1.4](COLOR-SYSTEM.md)
**Wymaganie docelowe:** WCAG 2.2, poziom **AA** (ZATWIERDZONE)
**Status walidacji:** obliczono kontrast par tokenów; **walidacja w renderowanym UI: NOT VALIDATED**
**Data dokumentu:** 2026-12-18; wersja 1.1: 2026-12-31 (pary dla tokenów uzupełnionych w D-24); wersja 1.2: 2026-12-31 (D-25: nowe wartości `state.hover`/`state.pressed`, kategoria K dla `state.indicator`); wersja 1.3: 2027-01-01 (D-26: Dark `accent.pressed`, kategoria L dla `border.control`, reguła R-10); wersja 1.4: 2027-01-01 (D-27: przyciemnienie modalne `surface.scrim`, §4.5)

## 1. Zasady

1. Żadna kombinacja kolorów **nie jest z założenia** uznawana za zgodną z WCAG.
2. Obliczony współczynnik kontrastu jest cechą **pary kolorów**. Zgodność komponentu zależy też od rozmiaru i grubości tekstu, kontekstu, stanu i sposobu renderowania — dlatego każda pozycja macierzy ma osobną kolumnę „Walidacja w UI”, obecnie zawsze `NOT VALIDATED`.
3. **Nie zmienia się zatwierdzonych kolorów tylko po to, by test przeszedł.** Wyniki negatywne są opisane jako rekomendacje `R-xx` dla Project Ownera (§5).
4. Wyniki są reprodukowalne: `python3 docs/design-language/color/tools/validate_color_tokens.py --matrix`.

## 2. Kryteria WCAG 2.2 AA istotne dla koloru

| Kryterium | Wymaganie | Zastosowanie w Color System |
|---|---|---|
| 1.4.3 Contrast (Minimum) | tekst ≥ **4.5:1**; tekst duży (≥ 18 pt lub ≥ 14 pt pogrubiony) ≥ **3:1** | `text.*`, `accent.text`, `accent.foreground`, `status.*` jako tekst, zaznaczenie tekstu |
| 1.4.11 Non-text Contrast | elementy UI i grafika niezbędne do zrozumienia ≥ **3:1** wobec sąsiednich kolorów; dotyczy też wizualnych wskaźników stanu | obramowania wyznaczające granice kontrolek, wskaźnik fokusu, wypełnienia akcentowe, ikony statusu, wskazanie stanu selected |
| 1.4.1 Use of Color | kolor nie może być jedynym nośnikiem informacji | statusy, stan selected, błędy walidacji pól |
| 2.4.7 Focus Visible | fokus klawiatury musi być widoczny | `state.focus`, `border.focus` |
| 2.4.11 Focus Not Obscured (Minimum) | element z fokusem nie może być całkowicie zasłonięty | nakładki, glass, `surface.backdrop` |
| Wyjątki | elementy nieaktywne (disabled) i czysto dekoracyjne nie mają wymogu kontrastu | `text.disabled`, `state.disabled`, `border.subtle` (jeśli dekoracyjny) |

Wzór kontrastu: `(L1 + 0.05) / (L2 + 0.05)`, gdzie L to luminancja względna sRGB wg WCAG 2.x. 2.4.13 Focus Appearance jest kryterium AAA — poza wymaganiem docelowym, może służyć jako wytyczna.

## 3. Zakres walidacji

| # | Obszar | Metoda w tym dokumencie | Status |
|---|---|---|---|
| V-1 | Kontrast tekstu podstawowego i drugorzędnego (oraz trzeciorzędnego) na tłach i powierzchniach | obliczenie (kat. A) | obliczono; UI: NOT VALIDATED |
| V-2 | Kontrast tekstu na powierzchniach stanów i akcentach | obliczenie (kat. B, C) | obliczono; UI: NOT VALIDATED |
| V-3 | Kontrast tekstu na powierzchniach statusów | obliczenie (kat. D) | obliczono; UI: NOT VALIDATED |
| V-4 | Kontrast granic i elementów UI | obliczenie (kat. E, G) | obliczono; zależność od roli obramowania — UI: NOT VALIDATED |
| V-5 | Widoczność focus indicator | obliczenie (kat. F) | obliczono; grubość, odstęp i kształt wskaźnika — NOT VALIDATED |
| V-6 | Stany hover, pressed, selected, disabled | obliczenie (kat. B, H, I) | obliczono; dodatkowe wskaźniki stanu — NOT VALIDATED |
| V-7 | Kompozycja alfa powierzchni glass | obliczenie analityczne z granicami (§4.3) | obliczono; podłoża rzeczywiste — NOT VALIDATED |
| V-8 | Zachowanie przy wyłączonym blur (Opaque Surface, Tinted Surface) | wymaga koloru Opaque Surface (`TBD-G01`) | **NOT VALIDATED** |
| V-9 | Zachowanie przy reduced transparency (Opaque Surface) | wymaga koloru Opaque Surface i sygnału (`TBD-G01`, `TBD-G05`) | **NOT VALIDATED** |
| V-10 | Walidacja w renderowanym UI (zrzuty, pomiar, czytnik ekranu, skalowanie) | wymaga implementacji; metoda `TBD-V01` | **NOT VALIDATED** |

## 4. Macierz walidacji — wyniki obliczeń

Legenda kolumn:

- **Ratio** — obliczony kontrast WCAG 2.x pary (zaokrąglony do 0,01; ocena wg wartości niezaokrąglonej).
- **Próg** — 4.5:1 dla tekstu, 3:1 dla elementów nietekstowych; `—` dla par bez wymogu (disabled, informacyjne).
- **Wynik obliczeń** — `PASS`/`FAIL` wobec progu; `info` — para informacyjna.
- **Walidacja w UI** — `NOT VALIDATED` dla wszystkich pozycji (brak implementacji).

Kategorie: **A** tekst na tłach/powierzchniach · **B** tekst na stanach i `accent.subtle` · **C** akcent · **D** statusy · **E** obramowania · **F** fokus · **G** wypełnienie akcentowe jako element UI · **H** wskazanie stanu tłem (tło stanu vs `surface.base`) · **I** disabled · **J** para odwrócona (brak tokenu powierzchni odwróconej, `TBD-C05`) · **K** wskaźnik na powierzchniach stanów (`state.indicator`, od 1.2) · **L** funkcjonalna granica kontrolki (`border.control` wobec każdej powierzchni, od 1.3).

W wersji 1.1 `accent.strong`, `accent.bright` i `accent.pressed` mają wartości w obu motywach (D-24); macierz zawiera ich pary z `accent.foreground` w obu motywach.

W wersji 1.2 (D-25) pary z `state.hover` i `state.pressed` przeliczono dla nowych wartości. Tło stanów jest wyraźniej widoczne (kat. H: Light 1.40–1.64:1, Dark 1.98–2.42:1, wcześniej 1.14–1.22 i 1.41–1.62), a `text.secondary` na tych stanach traci AA w trzech parach (R-10). Kategoria K: `state.indicator` na `state.selected`/`hover`/`pressed` i na tłach — co najmniej 3.49:1. Na wypełnieniach akcentowych (`accent.primary`/`hover`/`pressed`) i `status.error` `state.indicator` daje 1.00–2.65:1, dlatego nie jest tam stosowany; wskaźniki przy takich wypełnieniach pozostają `state.focus` z odstępem (R-05).

W wersji 1.3 (D-26) Dark `accent.pressed` = `#2984EA`: `accent.foreground` na nim 4.60:1 (kat. C, R-03 rozwiązane). Kategoria L: `border.control` wobec sześciu powierzchni — Light 3.26–3.84:1, Dark 3.31–4.91:1 (R-04). Kategoria E pozostaje bez zmian: `border.subtle`, `border.default` i `border.strong` nie są granicami funkcjonalnymi i nie muszą osiągać 3:1.


### 4.1 Modern Light — pary nieprzezroczyste

| Kat. | Pierwszy plan | Tło | Ratio | Próg | Wynik obliczeń | Walidacja w UI |
|---|---|---|---:|---:|---|---|
| A text/surface | `text.primary` #17283A | `background.primary` #F4F8FC | 14.05:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.primary` #17283A | `background.secondary` #EDF3F9 | 13.41:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.primary` #17283A | `surface.base` #FFFFFF | 14.99:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.primary` #17283A | `surface.raised` #EAF1F8 | 13.16:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.primary` #17283A | `surface.inset` #E6EDF5 | 12.70:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.primary` #17283A | `surface.overlay` #FFFFFF | 14.99:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.secondary` #52657A | `background.primary` #F4F8FC | 5.62:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.secondary` #52657A | `background.secondary` #EDF3F9 | 5.37:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.secondary` #52657A | `surface.base` #FFFFFF | 6.00:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.secondary` #52657A | `surface.raised` #EAF1F8 | 5.27:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.secondary` #52657A | `surface.inset` #E6EDF5 | 5.08:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.secondary` #52657A | `surface.overlay` #FFFFFF | 6.00:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.tertiary` #65788D | `background.primary` #F4F8FC | 4.26:1 | 4.5:1 | FAIL | NOT VALIDATED |
| A text/surface | `text.tertiary` #65788D | `background.secondary` #EDF3F9 | 4.06:1 | 4.5:1 | FAIL | NOT VALIDATED |
| A text/surface | `text.tertiary` #65788D | `surface.base` #FFFFFF | 4.54:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.tertiary` #65788D | `surface.raised` #EAF1F8 | 3.99:1 | 4.5:1 | FAIL | NOT VALIDATED |
| A text/surface | `text.tertiary` #65788D | `surface.inset` #E6EDF5 | 3.85:1 | 4.5:1 | FAIL | NOT VALIDATED |
| A text/surface | `text.tertiary` #65788D | `surface.overlay` #FFFFFF | 4.54:1 | 4.5:1 | PASS | NOT VALIDATED |
| B text/state | `text.primary` #17283A | `state.hover` #C4DDF7 | 10.73:1 | 4.5:1 | PASS | NOT VALIDATED |
| B text/state | `text.secondary` #52657A | `state.hover` #C4DDF7 | 4.29:1 | 4.5:1 | FAIL | NOT VALIDATED |
| B text/state | `text.primary` #17283A | `state.pressed` #ACCEF0 | 9.17:1 | 4.5:1 | PASS | NOT VALIDATED |
| B text/state | `text.secondary` #52657A | `state.pressed` #ACCEF0 | 3.67:1 | 4.5:1 | FAIL | NOT VALIDATED |
| B text/state | `text.primary` #17283A | `state.selected` #DCEBFC | 12.37:1 | 4.5:1 | PASS | NOT VALIDATED |
| B text/state | `text.secondary` #52657A | `state.selected` #DCEBFC | 4.95:1 | 4.5:1 | PASS | NOT VALIDATED |
| B text/state | `text.primary` #17283A | `accent.subtle` #E3F0FF | 12.97:1 | 4.5:1 | PASS | NOT VALIDATED |
| B text/state | `text.secondary` #52657A | `accent.subtle` #E3F0FF | 5.19:1 | 4.5:1 | PASS | NOT VALIDATED |
| B text/state | `state.selection.foreground` #17283A | `state.selection.background` #D5E8FC | 11.98:1 | 4.5:1 | PASS | NOT VALIDATED |
| C accent | `accent.foreground` #FFFFFF | `accent.strong` #185FA8 | 6.48:1 | 4.5:1 | PASS | NOT VALIDATED |
| C accent | `accent.foreground` #FFFFFF | `accent.primary` #2676D2 | 4.56:1 | 4.5:1 | PASS | NOT VALIDATED |
| C accent | `accent.foreground` #FFFFFF | `accent.hover` #1F6FC1 | 5.12:1 | 4.5:1 | PASS | NOT VALIDATED |
| C accent | `accent.foreground` #FFFFFF | `accent.pressed` #185FA8 | 6.48:1 | 4.5:1 | PASS | NOT VALIDATED |
| C accent | `accent.foreground` #FFFFFF | `accent.bright` #3698E6 | 3.09:1 | 4.5:1 | FAIL | NOT VALIDATED |
| C accent | `accent.text` #185FA8 | `background.primary` #F4F8FC | 6.07:1 | 4.5:1 | PASS | NOT VALIDATED |
| C accent | `accent.text` #185FA8 | `surface.base` #FFFFFF | 6.48:1 | 4.5:1 | PASS | NOT VALIDATED |
| C accent | `accent.text` #185FA8 | `surface.raised` #EAF1F8 | 5.69:1 | 4.5:1 | PASS | NOT VALIDATED |
| C accent | `accent.text` #185FA8 | `accent.subtle` #E3F0FF | 5.61:1 | 4.5:1 | PASS | NOT VALIDATED |
| C accent | `accent.text` #185FA8 | `state.selected` #DCEBFC | 5.35:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `status.success` #176B3A | `status.success.surface` #E7F5EC | 5.83:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `text.primary` #17283A | `status.success.surface` #E7F5EC | 13.33:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `status.success` #176B3A | `surface.base` #FFFFFF | 6.56:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `status.success` #176B3A | `background.primary` #F4F8FC | 6.15:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `status.warning` #815400 | `status.warning.surface` #FFF3D9 | 5.96:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `text.primary` #17283A | `status.warning.surface` #FFF3D9 | 13.61:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `status.warning` #815400 | `surface.base` #FFFFFF | 6.56:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `status.warning` #815400 | `background.primary` #F4F8FC | 6.15:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `status.error` #A52D36 | `status.error.surface` #FCE9E9 | 5.93:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `text.primary` #17283A | `status.error.surface` #FCE9E9 | 12.83:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `status.error` #A52D36 | `surface.base` #FFFFFF | 6.93:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `status.error` #A52D36 | `background.primary` #F4F8FC | 6.50:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `status.info` #185FA8 | `status.info.surface` #E5F1FC | 5.65:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `text.primary` #17283A | `status.info.surface` #E5F1FC | 13.08:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `status.info` #185FA8 | `surface.base` #FFFFFF | 6.48:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `status.info` #185FA8 | `background.primary` #F4F8FC | 6.07:1 | 4.5:1 | PASS | NOT VALIDATED |
| E border | `border.subtle` #E5EBF2 | `background.primary` #F4F8FC | 1.12:1 | 3.0:1 | FAIL | NOT VALIDATED |
| E border | `border.subtle` #E5EBF2 | `surface.base` #FFFFFF | 1.20:1 | 3.0:1 | FAIL | NOT VALIDATED |
| E border | `border.subtle` #E5EBF2 | `surface.raised` #EAF1F8 | 1.05:1 | 3.0:1 | FAIL | NOT VALIDATED |
| E border | `border.default` #D3DDE8 | `background.primary` #F4F8FC | 1.29:1 | 3.0:1 | FAIL | NOT VALIDATED |
| E border | `border.default` #D3DDE8 | `surface.base` #FFFFFF | 1.37:1 | 3.0:1 | FAIL | NOT VALIDATED |
| E border | `border.default` #D3DDE8 | `surface.raised` #EAF1F8 | 1.21:1 | 3.0:1 | FAIL | NOT VALIDATED |
| E border | `border.strong` #AABBCD | `background.primary` #F4F8FC | 1.84:1 | 3.0:1 | FAIL | NOT VALIDATED |
| E border | `border.strong` #AABBCD | `surface.base` #FFFFFF | 1.96:1 | 3.0:1 | FAIL | NOT VALIDATED |
| E border | `border.strong` #AABBCD | `surface.raised` #EAF1F8 | 1.72:1 | 3.0:1 | FAIL | NOT VALIDATED |
| F focus | `state.focus` #2676D2 | `background.primary` #F4F8FC | 4.27:1 | 3.0:1 | PASS | NOT VALIDATED |
| F focus | `state.focus` #2676D2 | `surface.base` #FFFFFF | 4.56:1 | 3.0:1 | PASS | NOT VALIDATED |
| F focus | `state.focus` #2676D2 | `surface.raised` #EAF1F8 | 4.00:1 | 3.0:1 | PASS | NOT VALIDATED |
| F focus | `state.focus` #2676D2 | `accent.subtle` #E3F0FF | 3.95:1 | 3.0:1 | PASS | NOT VALIDATED |
| F focus | `state.focus` #2676D2 | `state.selected` #DCEBFC | 3.76:1 | 3.0:1 | PASS | NOT VALIDATED |
| F focus | `border.focus` #2676D2 | `background.primary` #F4F8FC | 4.27:1 | 3.0:1 | PASS | NOT VALIDATED |
| F focus | `border.focus` #2676D2 | `surface.base` #FFFFFF | 4.56:1 | 3.0:1 | PASS | NOT VALIDATED |
| F focus | `border.focus` #2676D2 | `surface.raised` #EAF1F8 | 4.00:1 | 3.0:1 | PASS | NOT VALIDATED |
| F focus | `border.focus` #2676D2 | `accent.subtle` #E3F0FF | 3.95:1 | 3.0:1 | PASS | NOT VALIDATED |
| F focus | `border.focus` #2676D2 | `state.selected` #DCEBFC | 3.76:1 | 3.0:1 | PASS | NOT VALIDATED |
| G component | `accent.primary` #2676D2 | `background.primary` #F4F8FC | 4.27:1 | 3.0:1 | PASS | NOT VALIDATED |
| G component | `accent.primary` #2676D2 | `surface.base` #FFFFFF | 4.56:1 | 3.0:1 | PASS | NOT VALIDATED |
| H state indication | `state.hover` #C4DDF7 | `surface.base` #FFFFFF | 1.40:1 | 3.0:1 | FAIL | NOT VALIDATED |
| H state indication | `state.pressed` #ACCEF0 | `surface.base` #FFFFFF | 1.64:1 | 3.0:1 | FAIL | NOT VALIDATED |
| H state indication | `state.selected` #DCEBFC | `surface.base` #FFFFFF | 1.21:1 | 3.0:1 | FAIL | NOT VALIDATED |
| K indicator | `state.indicator` #185FA8 | `state.selected` #DCEBFC | 5.35:1 | 3.0:1 | PASS | NOT VALIDATED |
| K indicator | `state.indicator` #185FA8 | `state.hover` #C4DDF7 | 4.64:1 | 3.0:1 | PASS | NOT VALIDATED |
| K indicator | `state.indicator` #185FA8 | `state.pressed` #ACCEF0 | 3.96:1 | 3.0:1 | PASS | NOT VALIDATED |
| K indicator | `state.indicator` #185FA8 | `background.secondary` #EDF3F9 | 5.80:1 | 3.0:1 | PASS | NOT VALIDATED |
| K indicator | `state.indicator` #185FA8 | `surface.base` #FFFFFF | 6.48:1 | 3.0:1 | PASS | NOT VALIDATED |
| L control boundary | `border.control` #6685A5 | `background.primary` #F4F8FC | 3.60:1 | 3.0:1 | PASS | NOT VALIDATED |
| L control boundary | `border.control` #6685A5 | `background.secondary` #EDF3F9 | 3.44:1 | 3.0:1 | PASS | NOT VALIDATED |
| L control boundary | `border.control` #6685A5 | `surface.base` #FFFFFF | 3.84:1 | 3.0:1 | PASS | NOT VALIDATED |
| L control boundary | `border.control` #6685A5 | `surface.raised` #EAF1F8 | 3.37:1 | 3.0:1 | PASS | NOT VALIDATED |
| L control boundary | `border.control` #6685A5 | `surface.inset` #E6EDF5 | 3.26:1 | 3.0:1 | PASS | NOT VALIDATED |
| L control boundary | `border.control` #6685A5 | `surface.overlay` #FFFFFF | 3.84:1 | 3.0:1 | PASS | NOT VALIDATED |
| I disabled | `text.disabled` #8796A7 | `surface.base` #FFFFFF | 3.02:1 | — | info | NOT VALIDATED |
| I disabled | `text.disabled` #8796A7 | `state.disabled` #E9EDF2 | 2.57:1 | — | info | NOT VALIDATED |
| J inverse | `text.inverse` #F3F7FC | `text.primary` #17283A | 13.93:1 | — | info | NOT VALIDATED |


### 4.2 Dark Elegant — pary nieprzezroczyste

| Kat. | Pierwszy plan | Tło | Ratio | Próg | Wynik obliczeń | Walidacja w UI |
|---|---|---|---:|---:|---|---|
| A text/surface | `text.primary` #F3F7FC | `background.primary` #0F1B2C | 16.09:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.primary` #F3F7FC | `background.secondary` #14243A | 14.53:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.primary` #F3F7FC | `surface.base` #182A40 | 13.52:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.primary` #F3F7FC | `surface.raised` #223A54 | 10.84:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.primary` #F3F7FC | `surface.inset` #101F32 | 15.44:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.primary` #F3F7FC | `surface.overlay` #1B304A | 12.45:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.secondary` #C0CDDC | `background.primary` #0F1B2C | 10.72:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.secondary` #C0CDDC | `background.secondary` #14243A | 9.68:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.secondary` #C0CDDC | `surface.base` #182A40 | 9.01:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.secondary` #C0CDDC | `surface.raised` #223A54 | 7.22:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.secondary` #C0CDDC | `surface.inset` #101F32 | 10.29:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.secondary` #C0CDDC | `surface.overlay` #1B304A | 8.29:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.tertiary` #A8B8CC | `background.primary` #0F1B2C | 8.56:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.tertiary` #A8B8CC | `background.secondary` #14243A | 7.74:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.tertiary` #A8B8CC | `surface.base` #182A40 | 7.20:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.tertiary` #A8B8CC | `surface.raised` #223A54 | 5.77:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.tertiary` #A8B8CC | `surface.inset` #101F32 | 8.22:1 | 4.5:1 | PASS | NOT VALIDATED |
| A text/surface | `text.tertiary` #A8B8CC | `surface.overlay` #1B304A | 6.63:1 | 4.5:1 | PASS | NOT VALIDATED |
| B text/state | `text.primary` #F3F7FC | `state.hover` #365979 | 6.82:1 | 4.5:1 | PASS | NOT VALIDATED |
| B text/state | `text.secondary` #C0CDDC | `state.hover` #365979 | 4.54:1 | 4.5:1 | PASS | NOT VALIDATED |
| B text/state | `text.primary` #F3F7FC | `state.pressed` #42668A | 5.58:1 | 4.5:1 | PASS | NOT VALIDATED |
| B text/state | `text.secondary` #C0CDDC | `state.pressed` #42668A | 3.72:1 | 4.5:1 | FAIL | NOT VALIDATED |
| B text/state | `text.primary` #F3F7FC | `state.selected` #1D4164 | 9.80:1 | 4.5:1 | PASS | NOT VALIDATED |
| B text/state | `text.secondary` #C0CDDC | `state.selected` #1D4164 | 6.53:1 | 4.5:1 | PASS | NOT VALIDATED |
| B text/state | `text.primary` #F3F7FC | `accent.subtle` #183957 | 11.08:1 | 4.5:1 | PASS | NOT VALIDATED |
| B text/state | `text.secondary` #C0CDDC | `accent.subtle` #183957 | 7.38:1 | 4.5:1 | PASS | NOT VALIDATED |
| B text/state | `state.selection.foreground` #FFFFFF | `state.selection.background` #244A70 | 9.18:1 | 4.5:1 | PASS | NOT VALIDATED |
| C accent | `accent.foreground` #0F1B2C | `accent.strong` #65B4F5 | 7.75:1 | 4.5:1 | PASS | NOT VALIDATED |
| C accent | `accent.foreground` #0F1B2C | `accent.primary` #3698E6 | 5.60:1 | 4.5:1 | PASS | NOT VALIDATED |
| C accent | `accent.foreground` #0F1B2C | `accent.hover` #55A9EF | 6.85:1 | 4.5:1 | PASS | NOT VALIDATED |
| C accent | `accent.foreground` #0F1B2C | `accent.pressed` #2984EA | 4.60:1 | 4.5:1 | PASS | NOT VALIDATED |
| C accent | `accent.foreground` #0F1B2C | `accent.bright` #55A9EF | 6.85:1 | 4.5:1 | PASS | NOT VALIDATED |
| C accent | `accent.text` #65B4F5 | `background.primary` #0F1B2C | 7.75:1 | 4.5:1 | PASS | NOT VALIDATED |
| C accent | `accent.text` #65B4F5 | `surface.base` #182A40 | 6.51:1 | 4.5:1 | PASS | NOT VALIDATED |
| C accent | `accent.text` #65B4F5 | `surface.raised` #223A54 | 5.22:1 | 4.5:1 | PASS | NOT VALIDATED |
| C accent | `accent.text` #65B4F5 | `accent.subtle` #183957 | 5.34:1 | 4.5:1 | PASS | NOT VALIDATED |
| C accent | `accent.text` #65B4F5 | `state.selected` #1D4164 | 4.72:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `status.success` #65D69A | `status.success.surface` #173C32 | 6.73:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `text.primary` #F3F7FC | `status.success.surface` #173C32 | 11.29:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `status.success` #65D69A | `surface.base` #182A40 | 8.06:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `status.success` #65D69A | `background.primary` #0F1B2C | 9.59:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `status.warning` #F3C66D | `status.warning.surface` #49391F | 6.94:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `text.primary` #F3F7FC | `status.warning.surface` #49391F | 10.34:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `status.warning` #F3C66D | `surface.base` #182A40 | 9.08:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `status.warning` #F3C66D | `background.primary` #0F1B2C | 10.80:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `status.error` #FF858A | `status.error.surface` #49272F | 5.56:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `text.primary` #F3F7FC | `status.error.surface` #49272F | 12.09:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `status.error` #FF858A | `surface.base` #182A40 | 6.21:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `status.error` #FF858A | `background.primary` #0F1B2C | 7.40:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `status.info` #75B9F5 | `status.info.surface` #193956 | 5.69:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `text.primary` #F3F7FC | `status.info.surface` #193956 | 11.09:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `status.info` #75B9F5 | `surface.base` #182A40 | 6.93:1 | 4.5:1 | PASS | NOT VALIDATED |
| D status | `status.info` #75B9F5 | `background.primary` #0F1B2C | 8.25:1 | 4.5:1 | PASS | NOT VALIDATED |
| E border | `border.subtle` #293B50 | `background.primary` #0F1B2C | 1.51:1 | 3.0:1 | FAIL | NOT VALIDATED |
| E border | `border.subtle` #293B50 | `surface.base` #182A40 | 1.27:1 | 3.0:1 | FAIL | NOT VALIDATED |
| E border | `border.subtle` #293B50 | `surface.raised` #223A54 | 1.02:1 | 3.0:1 | FAIL | NOT VALIDATED |
| E border | `border.default` #3A506A | `background.primary` #0F1B2C | 2.09:1 | 3.0:1 | FAIL | NOT VALIDATED |
| E border | `border.default` #3A506A | `surface.base` #182A40 | 1.76:1 | 3.0:1 | FAIL | NOT VALIDATED |
| E border | `border.default` #3A506A | `surface.raised` #223A54 | 1.41:1 | 3.0:1 | FAIL | NOT VALIDATED |
| E border | `border.strong` #617991 | `background.primary` #0F1B2C | 3.83:1 | 3.0:1 | PASS | NOT VALIDATED |
| E border | `border.strong` #617991 | `surface.base` #182A40 | 3.22:1 | 3.0:1 | PASS | NOT VALIDATED |
| E border | `border.strong` #617991 | `surface.raised` #223A54 | 2.58:1 | 3.0:1 | FAIL | NOT VALIDATED |
| F focus | `state.focus` #55A9EF | `background.primary` #0F1B2C | 6.85:1 | 3.0:1 | PASS | NOT VALIDATED |
| F focus | `state.focus` #55A9EF | `surface.base` #182A40 | 5.75:1 | 3.0:1 | PASS | NOT VALIDATED |
| F focus | `state.focus` #55A9EF | `surface.raised` #223A54 | 4.61:1 | 3.0:1 | PASS | NOT VALIDATED |
| F focus | `state.focus` #55A9EF | `accent.subtle` #183957 | 4.72:1 | 3.0:1 | PASS | NOT VALIDATED |
| F focus | `state.focus` #55A9EF | `state.selected` #1D4164 | 4.17:1 | 3.0:1 | PASS | NOT VALIDATED |
| F focus | `border.focus` #55A9EF | `background.primary` #0F1B2C | 6.85:1 | 3.0:1 | PASS | NOT VALIDATED |
| F focus | `border.focus` #55A9EF | `surface.base` #182A40 | 5.75:1 | 3.0:1 | PASS | NOT VALIDATED |
| F focus | `border.focus` #55A9EF | `surface.raised` #223A54 | 4.61:1 | 3.0:1 | PASS | NOT VALIDATED |
| F focus | `border.focus` #55A9EF | `accent.subtle` #183957 | 4.72:1 | 3.0:1 | PASS | NOT VALIDATED |
| F focus | `border.focus` #55A9EF | `state.selected` #1D4164 | 4.17:1 | 3.0:1 | PASS | NOT VALIDATED |
| G component | `accent.primary` #3698E6 | `background.primary` #0F1B2C | 5.60:1 | 3.0:1 | PASS | NOT VALIDATED |
| G component | `accent.primary` #3698E6 | `surface.base` #182A40 | 4.70:1 | 3.0:1 | PASS | NOT VALIDATED |
| H state indication | `state.hover` #365979 | `surface.base` #182A40 | 1.98:1 | 3.0:1 | FAIL | NOT VALIDATED |
| H state indication | `state.pressed` #42668A | `surface.base` #182A40 | 2.42:1 | 3.0:1 | FAIL | NOT VALIDATED |
| H state indication | `state.selected` #1D4164 | `surface.base` #182A40 | 1.38:1 | 3.0:1 | FAIL | NOT VALIDATED |
| K indicator | `state.indicator` #91CCFA | `state.selected` #1D4164 | 6.13:1 | 3.0:1 | PASS | NOT VALIDATED |
| K indicator | `state.indicator` #91CCFA | `state.hover` #365979 | 4.27:1 | 3.0:1 | PASS | NOT VALIDATED |
| K indicator | `state.indicator` #91CCFA | `state.pressed` #42668A | 3.49:1 | 3.0:1 | PASS | NOT VALIDATED |
| K indicator | `state.indicator` #91CCFA | `background.secondary` #14243A | 9.10:1 | 3.0:1 | PASS | NOT VALIDATED |
| K indicator | `state.indicator` #91CCFA | `surface.base` #182A40 | 8.46:1 | 3.0:1 | PASS | NOT VALIDATED |
| L control boundary | `border.control` #748BA2 | `background.primary` #0F1B2C | 4.91:1 | 3.0:1 | PASS | NOT VALIDATED |
| L control boundary | `border.control` #748BA2 | `background.secondary` #14243A | 4.44:1 | 3.0:1 | PASS | NOT VALIDATED |
| L control boundary | `border.control` #748BA2 | `surface.base` #182A40 | 4.13:1 | 3.0:1 | PASS | NOT VALIDATED |
| L control boundary | `border.control` #748BA2 | `surface.raised` #223A54 | 3.31:1 | 3.0:1 | PASS | NOT VALIDATED |
| L control boundary | `border.control` #748BA2 | `surface.inset` #101F32 | 4.71:1 | 3.0:1 | PASS | NOT VALIDATED |
| L control boundary | `border.control` #748BA2 | `surface.overlay` #1B304A | 3.80:1 | 3.0:1 | PASS | NOT VALIDATED |
| I disabled | `text.disabled` #77899F | `surface.base` #182A40 | 4.06:1 | — | info | NOT VALIDATED |
| I disabled | `text.disabled` #77899F | `state.disabled` #263548 | 3.48:1 | — | info | NOT VALIDATED |
| J inverse | `text.inverse` #17283A | `text.primary` #F3F7FC | 13.93:1 | — | info | NOT VALIDATED |

### 4.3 Glass — kompozycja alfa

Kompozycja *source-over* `glass.surface` na podłożu (bez blur, przestrzeń sRGB-gamma, 8 bit). Podłoża `#000000` i `#FFFFFF` to analityczne granice najgorszego przypadku dla dowolnego podłoża (uzasadnienie: [ADAPTIVE-GLASS.md §4](ADAPTIVE-GLASS.md#4-kompozycja-alfa)). Próg tekstu: 4.5:1. Walidacja w UI: **NOT VALIDATED** dla wszystkich pozycji.

**Modern Light — `glass.surface` `#D1FFFFFF`**

| Podłoże | Kolor wynikowy | `text.primary` | `text.secondary` | `text.tertiary` |
|---|---|---:|---:|---:|
| `background.primary` | `#FDFEFE` | 14.83:1 PASS | 5.94:1 PASS | 4.49:1 FAIL |
| `surface.base` | `#FFFFFF` | 14.99:1 PASS | 6.00:1 PASS | 4.54:1 PASS |
| `#000000` (granica) | `#D1D1D1` | 9.82:1 PASS | 3.93:1 FAIL | 2.97:1 FAIL |
| `#FFFFFF` (granica) | `#FFFFFF` | 14.99:1 PASS | 6.00:1 PASS | 4.54:1 PASS |

**Dark Elegant — `glass.surface` `#D1182A40`**

| Podłoże | Kolor wynikowy | `text.primary` | `text.secondary` | `text.tertiary` |
|---|---|---:|---:|---:|
| `background.primary` | `#16273C` | 14.05:1 PASS | 9.36:1 PASS | 7.48:1 PASS |
| `surface.base` | `#182A40` | 13.52:1 PASS | 9.01:1 PASS | 7.20:1 PASS |
| `#000000` (granica) | `#142234` | 14.92:1 PASS | 9.94:1 PASS | 7.94:1 PASS |
| `#FFFFFF` (granica) | `#425062` | 7.64:1 PASS | 5.09:1 PASS | 4.07:1 FAIL |

**`glass.border`** (kompozycja na podłożu; kontrast wobec skomponowanej powierzchni glass i wobec podłoża):

| Motyw | Podłoże | Kolor wynikowy krawędzi | vs glass.surface (skomponowany) | vs podłoże |
|---|---|---|---:|---:|
| Light `#A6FFFFFF` | `background.primary` | `#FBFDFE` | 1.01:1 | 1.05:1 |
| Light `#A6FFFFFF` | `surface.base` | `#FFFFFF` | 1.00:1 | 1.00:1 |
| Dark `#1FFFFFFF` | `background.primary` | `#2C3746` | 1.25:1 | 1.44:1 |
| Dark `#1FFFFFFF` | `surface.base` | `#344457` | 1.46:1 | 1.46:1 |

`glass.border` nie osiąga 3:1 — jest więc krawędzią **dekoracyjną** i nie może być jedynym wyznacznikiem granicy powierzchni, jeśli ta granica jest potrzebna do zrozumienia interfejsu (1.4.11). W Light na jasnych podłożach jest praktycznie niewidoczny; jego rola ujawnia się na ciemniejszych podłożach.

### 4.4 Stany bez wartości — NOT VALIDATED

| Obszar | Powód |
|---|---|
| Opaque Surface (blur wyłączony, reduced transparency) | brak zatwierdzonego koloru Opaque Surface (`TBD-G01`) |
| Tinted Surface (tint bez blur) na rzeczywistych podłożach | znane tylko granice analityczne (§4.3); rzeczywiste podłoża — po implementacji |
| Tekst na powierzchni odwróconej | brak tokenu powierzchni (`TBD-C05`) |
| Wskaźnik fokusu jako całość (grubość ≥ 2 px, odstęp, kształt) | parametry geometryczne poza Color System; wymaga specyfikacji komponentów |
| Wskaźnik fokusu na wypełnieniu akcentowym | Light: `state.focus` = `accent.primary` (`#2676D2`) — kontrast 1:1 wobec przycisku akcentowego; widoczność zależy od odstępu (offset) między pierścieniem a wypełnieniem — R-05 |

### 4.5 Przyciemnienie modalne `surface.scrim` (D-27, wersja 1.4)

`surface.scrim` to kolor `surface.backdrop` z kryciem (Light 40%, Dark 56%) nałożony na treść pod modalnym dialogiem. Wartości poniżej to kompozycja source-over w przestrzeni sRGB na trzech typowych podłożach. Kolumny: przyciemnione podłoże; odcięcie dialogu (`surface.overlay`) i jego obramowania (`border.default`) od przyciemnionego podłoża; czytelność przyciemnionej treści (`text.primary` pod warstwą wobec przyciemnionego podłoża).

| Motyw | Podłoże | Po przyciemnieniu | `surface.overlay` | `border.default` | treść pod warstwą |
|---|---|---|---|---|---|
| Light | `background.primary` #F4F8FC | #9CA5AE | 2.50:1 | 1.82:1 | 6.00:1 |
| Light | `background.secondary` #EDF3F9 | #97A2AD | 2.60:1 | 1.89:1 | 5.77:1 |
| Light | `surface.base` #FFFFFF | #A2A9B0 | 2.38:1 | 1.73:1 | 6.31:1 |
| Dark | `background.primary` #0F1B2C | #09121F | 1.40:1 | 2.27:1 | 3.93:1 |
| Dark | `background.secondary` #14243A | #0C1625 | 1.36:1 | 2.19:1 | 3.80:1 |
| Dark | `surface.base` #182A40 | #0D1927 | 1.32:1 | 2.14:1 | 3.71:1 |

Przyciemnienie jest dekoracją: treść pod modalem jest nieaktywna, więc nie podlega wymogowi kontrastu tekstu. Granica dialogu nie jest elementem interaktywnym; w Light wyznacza ją głównie kolor powierzchni, w Dark — obramowanie. Tabela jest obliczeniem par kolorów, nie walidacją renderowanego UI (ta: testy komponentów TuxonUI).

## 5. Rekomendacje dla Project Ownera

Status: **PROPOZYCJE — nie zmieniają palety**, o ile wiersz nie wskazuje rozstrzygnięcia. Każda wymaga decyzji Project Ownera; R-03, R-04 i R-10 rozstrzygnięto decyzją D-26 (wersja 1.3). Opcje są przykładowe; wybór należy do PO.

| ID | Ustalenie (z obliczeń) | Wpływ | Możliwe kierunki decyzji |
|---|---|---|---|
| R-01 | Light `text.tertiary` `#65788D`: 4.54:1 tylko na `#FFFFFF`; na `background.primary` 4.26, `background.secondary` 4.06, `surface.raised` 3.99, `surface.inset` 3.85 (FAIL 4.5:1; PASS 3:1 dla tekstu dużego). Dark `text.tertiary` przechodzi wszędzie. | Tekst trzeciorzędny w Light nie spełnia AA poza białymi powierzchniami. | (a) ograniczyć użycie do `surface.base`/`surface.overlay` i tekstu dużego; (b) traktować jako nieprzeznaczony do treści istotnych; (c) skorygować wartość w Light. |
| R-02 | Light `accent.bright` `#3698E6` z `accent.foreground` `#FFFFFF`: 3.09:1 (FAIL 4.5:1, PASS 3:1). | `accent.bright` nie może być tłem dla zwykłego tekstu `accent.foreground`. | (a) zdefiniować `accent.bright` jako kolor nietekstowy (np. wskaźniki); (b) dopuścić tylko tekst duży; (c) inna para foreground. Związane z `TBD-C02`. |
| R-03 | **Rozwiązane w 1.3 (D-26):** Dark `accent.pressed` `#2984EA`, 4.60:1. Stan w 1.2: Dark `accent.pressed` `#2676D2` z `accent.foreground` `#0F1B2C`: 3.79:1 (FAIL 4.5:1, PASS 3:1). | Etykieta przycisku akcentowego w stanie pressed w Dark nie spełnia 4.5:1 dla zwykłego tekstu. Stan pressed jest chwilowy, ale WCAG nie przewiduje dla niego wyjątku. | (a) skorygować `accent.pressed` w Dark; (b) zdefiniować osobny foreground dla stanu pressed; (c) świadomie zaakceptować ryzyko z uzasadnieniem. |
| R-04 | **Rozwiązane w 1.3 (D-26, kierunek a):** token `border.control` (kat. L, ≥ 3.26:1) dla granic kontrolek interaktywnych; pozostałe obramowania bez zmian. Stan w 1.2: obramowania: Light — żadne (`subtle` 1.05–1.20, `default` 1.21–1.37, `strong` 1.72–1.96) nie osiąga 3:1; Dark — tylko `border.strong` na `background.primary` (3.83) i `surface.base` (3.22), na `surface.raised` 2.58. | Kontrolki, których granicę wyznacza wyłącznie obramowanie (np. pole tekstowe, checkbox bez wypełnienia), nie spełnią 1.4.11. Obramowania dekoracyjne nie mają wymogu. | (a) określić, który token obramowania (jeśli którykolwiek) wyznacza granice kontrolek interaktywnych i dla niego zapewnić 3:1; (b) wymagać w specyfikacjach komponentów dodatkowego wyznacznika granicy (wypełnienie `surface.inset`, podkreślenie akcentem); (c) skorygować `border.strong`. |
| R-05 | Light `state.focus` = `accent.primary` = `#2676D2`. Na tłach 3.76–4.56:1 (PASS 3:1), ale wobec wypełnienia akcentowego 1:1. | Pierścień fokusu przylegający do przycisku akcentowego jest niewidoczny. | Specyfikacja komponentów: pierścień z odstępem (offset) w kolorze tła; alternatywnie osobny kolor fokusu dla elementów akcentowych. |
| R-06 | Glass Light: na najciemniejszym podłożu `text.secondary` 3.93:1 i `text.tertiary` 2.97:1 (FAIL); na `background.primary` `text.tertiary` 4.49:1 (FAIL). | Na glass w Light tylko `text.primary` ma gwarantowany kontrast AA niezależnie od podłoża. | (a) dopuścić na glass tylko `text.primary` (i tekst duży); (b) ustalić wyższe krycie/fallback dla powierzchni z tekstem drugorzędnym (`TBD-G01`, `TBD-G04`); (c) gwarantować podłoże przez blur kompozytora — niezgodne z G-3, więc niezalecane. |
| R-07 | Glass Dark: na najjaśniejszym podłożu `text.tertiary` 4.07:1 (FAIL); `text.primary` i `text.secondary` PASS. | Na glass w Dark `text.tertiary` nie ma gwarancji AA. | jak R-06 (a)/(b) dla `text.tertiary`. |
| R-08 | Wskazanie stanu tłem: `state.hover`/`pressed`/`selected` vs `surface.base` — wersja 1.2: Light 1.21–1.64:1, Dark 1.38–2.42:1 (1.1: Light 1.14–1.22, Dark 1.38–1.62). | Hover/pressed nie podlegają wymogowi 3:1, ale **stan selected**, jeśli jest informacją, nie może być przekazany wyłącznie subtelnym tłem (1.4.1, 1.4.11). | Specyfikacje komponentów: stan selected z dodatkowym wskaźnikiem (pasek, ikona, pogrubienie). **Od 1.2 (D-25):** wskaźnik zaznaczenia i fokusu na powierzchniach stanów ma kolor `state.indicator` (kat. K, ≥ 3.49:1). |
| R-10 | **Reguła obowiązująca od 1.3 (D-26, kierunek a):** na `state.hover` i `state.pressed` zwykły tekst używa `text.primary`; `text.secondary` tylko po potwierdzeniu kontrastu z rzeczywistą powierzchnią w teście komponentu ([COLOR-SYSTEM.md §4](COLOR-SYSTEM.md#4-zasady-stosowania), zasada 8). Ustalenie: wersja 1.2 (D-25): `text.secondary` na Light `state.hover` 4.29:1 i `state.pressed` 3.67:1 oraz na Dark `state.pressed` 3.72:1 (FAIL 4.5:1; w 1.1: 5.25, 4.90 i 5.56 — PASS). `text.primary` na tych stanach: ≥ 5.58:1. | Tekst drugorzędny w elemencie hover/pressed (np. opis w wierszu listy) nie spełnia AA dla zwykłego tekstu. Kontrolki P0 TuxonUI używają na tych stanach `text.primary`. | (a) w specyfikacjach komponentów: na `state.hover`/`state.pressed` tylko `text.primary`; (b) osobny token tekstu drugorzędnego na stanach; (c) świadome przyjęcie dla stanów chwilowych. |
| R-09 | `text.disabled` (Light 3.02:1, Dark 4.06:1 na `surface.base`) — brak wymogu WCAG. | Brak naruszenia; informacyjnie. | Brak działania wymaganego. |

Pozycje PASS nie wymagają decyzji, ale pozostają `NOT VALIDATED` w UI do czasu walidacji V-10.
