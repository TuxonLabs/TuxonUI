# Tuxon Foundation Tokens 1.0 — specyfikacja

**Wersja:** 1.0 (2026-12-31)
**Status:** specyfikacja **ZATWIERDZONA** przez Project Ownera. Plik `tuxon-foundation-tokens-1.0.json` i jego walidator powstają w etapie M55.2. Do tego czasu ten dokument jest jedynym opisem wartości.

Powiązane:
- [Tuxon Color System 1.3](../color/COLOR-SYSTEM.md): konwencje formatu D-14 i D-15;
- [Typography System 1.0](../typography/TYPOGRAPHY-SYSTEM.md);
- [architektura TuxonUI](../../architecture/ARCHITECTURE.md);
- [polityka licencyjna](../../LICENSING-POLICY.md): tokeny na MIT.

| Element | Status |
|---|---|
| wartości | **ZATWIERDZONE**; ruch jako **WARTOŚĆ ROBOCZA** |
| nazwy grup `space`, `radius`, `size`, `type`, `typeWeight`, `typeLineHeight`; ścieżka pliku | **ZATWIERDZONE** |
| ścieżki `border.width`, `focus.width`, `focus.gap`, `motion.fast`, `motion.normal`; reguły walidacji (§5) | specyfikacja wykonawcza, zgodna z zatwierdzonymi wartościami |
| plik JSON | [`tuxon-foundation-tokens-1.0.json`](tuxon-foundation-tokens-1.0.json) (M55.2); walidator [`tools/validate_foundation_tokens.py`](tools/validate_foundation_tokens.py) |

## 1. Cel i granice

- **Jeden plik** z tokenami niekolorowymi: odstępy, zaokrąglenia, wysokości kontrolek, ikony, obramowanie, fokus, ruch i typografia. Jest źródłem prawdy tak samo jak JSON kolorów.
- **Niezależny od motywu.** Wartości są wspólne dla Light i Dark, więc każdy token ma wartość w każdym motywie.
- **Jednostki:**
  - wymiary to wartości referencyjne w **pikselach logicznych przy skali 100%**, liczby całkowite;
  - skalowanie ekranu wykonuje Qt, a rozmiar tekstu dodatkowo idzie za preferencją użytkownika ([Typography System §5](../typography/TYPOGRAPHY-SYSTEM.md#5-skalowanie--zatwierdzone));
  - czasy są w milisekundach.
- **Wysokości kontrolek są minimalne:** kontrolka może rosnąć z tekstem i zawartością.
- **Typografia w pliku:** rodzina, rozmiary, wagi i interlinie ról. Wagi i interlinie nie mogą być zaszyte w kodzie biblioteki.
- **Poza zakresem wersji 1.0:**
  - nowe role typograficzne;
  - font monospace;
  - kolejne rodziny zapasowe: hierarchię Selawik → Noto Sans → font systemowy Qt określa [Typography System §4](../typography/TYPOGRAPHY-SYSTEM.md#4-dostępność-fontów-i-fallback--zatwierdzone);
  - mapy stan → token: ich miejscem jest dokumentacja komponentów ([K-11](../../architecture/COMPONENTS.md#11-wymaganie-dokumentacyjne-k-11-mapowanie-stanów-na-tokeny)).

## 2. Licencja i położenie

| Sprawa | Ustalenie |
|---|---|
| licencja pliku JSON | **MIT** |
| ścieżka w repozytorium | `docs/design-language/foundation/tuxon-foundation-tokens-1.0.json` |
| REUSE | JSON nie ma komentarzy, więc potrzebna jest wąska reguła `REUSE.toml` dla `docs/design-language/foundation/*.json` (MIT) |
| instalacja | `/usr/share/tuxonui/tokens/tuxon-foundation-tokens-1.0.json` w pakiecie `tuxonui-tokens` |
| dokument czytelniczy | ten plik (CC-BY-4.0); po powstaniu JSON jego tabele są walidowane względem pliku |

## 3. Struktura

Konwencje z pliku kolorów:
- zagnieżdżone obiekty odpowiadają hierarchii API;
- klucze są bez kropek i zaczynają się małą literą (wymóg nazw właściwości QML);
- węzeł jest obiektem albo liściem.

```json
{
  "name": "Tuxon Foundation Tokens",
  "version": "1.0.0",
  "status": "approved",
  "description": "…",
  "units": { "length": "logical px at 100% scale", "duration": "ms" },
  "foundation": {
    "space":  { "xs": 4, "sm": 8, "md": 12, "lg": 16, "xl": 24, "xxl": 32 },
    "radius": { "item": 6, "card": 12, "surface": 16 },
    "size":   { "compact": 32, "standard": 36, "large": 44, "icon": 20 },
    "border": { "width": 1 },
    "focus":  { "width": 2, "gap": 2 },
    "motion": { "fast": 120, "normal": 180 },
    "type": {
      "family":    "Selawik",
      "caption":   12,
      "body":      14,
      "bodyLarge": 18,
      "heading":   20,
      "title":     28
    },
    "typeWeight":     { "caption": 400, "body": 400, "bodyLarge": 400, "heading": 600, "title": 600 },
    "typeLineHeight": { "caption": 16,  "body": 20,  "bodyLarge": 24,  "heading": 28,  "title": 36 }
  }
}
```

- **Wagi** są liczbami w skali OpenType: 400 = Regular, 600 = Semibold, 700 = Bold. Skala jest niezależna od technologii: Qt 6 `QFont::Weight`, CSS i Fontconfig mają odpowiedniki.
- **Interlinia** jest w pikselach logicznych przy 100% i skaluje się razem z rozmiarem tekstu.
- **API QML:** `Theme.foundation.<grupa>.<rola>`, analogicznie do `Theme.colors.*`. Przykłady: `Theme.foundation.space.md`, `Theme.foundation.type.body`, `Theme.foundation.typeLineHeight.body`.
- **Rozmiar tekstu:** `type.<rola>` jest liściem z rozmiarem. Wagi i interlinie są osobnymi grupami, więc ich dodanie nie zmienia istniejących ścieżek.

## 4. Wartości

| Ścieżka | Wartość | Status |
|---|---|---|
| `space.xs`, `sm`, `md`, `lg`, `xl`, `xxl` | 4, 8, 12, 16, 24, 32 | zatwierdzone |
| `radius.item`, `card`, `surface` | 6, 12, 16 | zatwierdzone |
| `size.compact`, `standard`, `large` | 32, 36, 44 | zatwierdzone (wysokości minimalne) |
| `size.icon` | 20 | zatwierdzone |
| `border.width` | 1 | zatwierdzone |
| `focus.width`, `focus.gap` | 2, 2 | zatwierdzone |
| `motion.fast`, `motion.normal` | 120, 180 | **WARTOŚĆ ROBOCZA**, do oceny w Gallery |
| `type.caption`, `body`, `bodyLarge`, `heading`, `title` | 12, 14, 18, 20, 28 | zatwierdzone |
| `type.family` | Selawik | zatwierdzone |
| `typeWeight.caption`, `body`, `bodyLarge`, `heading`, `title` | 400, 400, 400, 600, 600 | zatwierdzone |
| `typeLineHeight.caption`, `body`, `bodyLarge`, `heading`, `title` | 16, 20, 24, 28, 36 | zatwierdzone |

Wszystkie wartości podlegają ocenie w Gallery. Zmiana wartości wymaga decyzji Project Ownera i podnosi wersję pliku. Wersja pliku jest niezależna od wersji biblioteki.

## 5. Walidacja

Walidację wykona narzędzie na licencji MIT, rozszerzające istniejący walidator Color System.

1. **Struktura:**
   - obecne pola `name`, `version` (SemVer), `status`, `units` i `foundation`;
   - brak kluczy spoza schematu;
   - klucze zgodne z `^[a-z][A-Za-z0-9]*$`;
   - komplet ścieżek z §4.
2. **Wartości:**
   - wymiary, czasy i interlinie to dodatnie liczby całkowite;
   - wagi to liczby całkowite od 100 do 900, wielokrotności 100;
   - `type.family` to niepusty ciąg znaków.
3. **Spójność:**
   - `space`: `xs < sm < md < lg < xl < xxl`;
   - `size`: `compact < standard < large`;
   - `radius`: `item ≤ card ≤ surface`;
   - `type`: `caption < body < bodyLarge < heading < title`;
   - `typeWeight` i `typeLineHeight` mają dokładnie te same role co `type`;
   - `typeLineHeight.<rola> ≥ type.<rola>` dla każdej roli.
4. **Zgodność dokumentu:** tabele tego dokumentu są równe zawartości JSON.
5. **Testy jednostkowe** dla każdej reguły: plik poprawny oraz pliki z pojedynczym błędem.

## 6. Zachowanie w bibliotece

- **Reduced motion** (`Theme.reducedMotion`): animacje niekonieczne mają czas 0 albo nie startują. Animacje niosące informację o stanie zastępuje zmiana natychmiastowa.
- **Fokus:** wskaźnik o szerokości `focus.width`, w odstępie `focus.gap` od krawędzi kontrolki, w kolorze `state.focus` (R-05).
- **Brak Selawika:** hierarchia Selawik → Noto Sans → font systemowy Qt, z diagnostyką wyboru. Biblioteka nie osadza fontów i nie zmienia globalnego Fontconfig.
- **Rozmiar tekstu:** `Theme.textScale` (domyślnie 1,0) mnoży `type.*` i `typeLineHeight.*`. Wysokości `size.*` są minimalne, a kontrolki rosną z tekstem. Skalowanie HiDPI wykonuje Qt niezależnie.

## 7. Otwarte

| Pozycja | Kiedy |
|---|---|
| plik JSON, reguła REUSE, walidator | wykonane w M55.2 |
| ocena wymiarów, wag i interlinii | Gallery; zmiana wartości wymaga decyzji Project Ownera |
| końcowe wartości ruchu | po ocenie w Gallery i decyzji Project Ownera |
