# Raport — aktualizacja Tuxon Color System 1.4

**Data:** 2027-01-01
**Podstawa:** decyzja Michała Mazura (Project Owner) z 2027-01-01 w etapie M55.4 (M55.4-PO-2), zapisana jako `D-27`; zamyka `TBD-C04`
**Charakter:** kontrolowana aktualizacja: jeden nowy token przyciemnienia modalnego. Żadna istniejąca wartość, typografia ani geometria się nie zmienia.

## 1. Zakres zmian

| Token | Modern Light | Dark Elegant | Opis |
|---|---|---|---|
| `surface.scrim` (nowy) | `#6617283A` (40%) | `#8F050B14` (56%) | kolor `surface.backdrop` z kryciem, zapis `#AARRGGBB` |

- **Zastosowanie:** wyłącznie warstwa pod modalnym `Dialog` i modalnym `Popup`. Menu, listy rozwijane (`ComboBox`), dymki (`ToolTip`) i popupy niemodalne nie przyciemniają treści.
- **`surface.backdrop`** zachowuje wartość i rolę nieprzezroczystego tła za powierzchniami.
- **Nie jest to efekt Adaptive Glass:** przyciemnienie nie zależy od trybu Opaque, ograniczenia przezroczystości ani kompozytora.
- **Kontrast** ([COLOR-ACCESSIBILITY.md §4.5](../design-language/color/COLOR-ACCESSIBILITY.md#45-przyciemnienie-modalne-surfacescrim-d-27-wersja-14)):

  | Motyw | Przyciemnione `background.primary` | `surface.overlay` | `border.default` | `text.primary` |
  |---|---|---|---|---|
  | Light | `#9CA5AE` | 2,50:1 | 1,82:1 | 6,00:1 |
  | Dark | `#09121F` | 1,40:1 | 2,27:1 | 3,93:1 |

  Kolumny `surface.overlay`, `border.default` i `text.primary` podają kontrast wobec przyciemnionego tła. W Dark odcięcie dialogu od przyciemnionego tła jest niewielkie, dlatego granicę dialogu nadal wyznaczają kolor `surface.overlay` i obramowanie `border.default`. Przyciemniona treść jest nieaktywna, więc wymogi kontrastu tekstu jej nie dotyczą.

Bez zmian: wszystkie wartości 1.3 (sprawdza walidator i suma kontrolna palety), struktura semantyczna i format JSON (D-14, D-15). Manifest TBD: 13 pozycji otwartych, 4 zamknięte.

## 2. Wersjonowanie

| Artefakt | Wersja | Stan |
|---|---|---|
| `tokens/tuxon-color-tokens-1.4.json` | `1.4.0` | **nowe źródło prawdy** (D-15); 44 tokeny w każdym motywie (41 nieprzezroczystych + 3 z kanałem alfa: 2 glass i `surface.scrim`); SHA-256 `4a39417b95d18adbf40b33d4f8e766b084ecb8f2f30768ecf514a56df9f9b67b` |
| `tokens/tuxon-color-tokens-1.3.json` | `1.3.0` | **zachowany bajtowo bez zmian**; SHA-256 `ff10e230b477ad156d7e408389e64aaa209ee4253d68dbddfd50abfc8e777a3b` |
| 1.2, 1.1, 1.0 | — | zachowane bez zmian |

Wersja MINOR: nowy token bez zmiany istniejących wartości. Walidator sprawdza łańcuch 1.0 → 1.1 → 1.2 → 1.3 → 1.4. W kroku 1.4 dozwolone jest wyłącznie dodanie `surface.scrim` z wartościami D-27. Biblioteka TuxonUI używa 1.4. Konsumenci przypięci do wcześniejszych wersji nie muszą niczego zmieniać.

## 3. Zmienione pliki

- **Tokeny i specyfikacja:**
  - `tokens/tuxon-color-tokens-1.4.json` (nowy);
  - `COLOR-SYSTEM.md` (D-27, grupa `surface`, `TBD-C04` zamknięte);
  - `COLOR-TOKENS.md` (tabela, liczności 41/3/44, uwagi 1.4);
  - `COLOR-ACCESSIBILITY.md` (§4.5);
  - `ADAPTIVE-GLASS.md` (nagłówek, uwaga do `TBD-G03`);
  - `VISUAL-SURFACES.md` (rola Backdrop).
- **Walidator i testy:** `tools/validate_color_tokens.py` (łańcuch 1.4, wyjątek formatu `#AARRGGBB` dla `surface.scrim`) i `tools/test_validate_color_tokens.py` (72 testy; strażnik palety 1.4; zgodność z D-27; zachowanie pliku 1.3).
- **Biblioteka:** `CMakeLists.txt` (źródło 1.4), testy tokenów i generatora (44 tokeny, `1.4.0`).
- **Styl:** `src/style/Popup.qml` (modalny: `surface.scrim`; niemodalny bez przyciemnienia); nowy `src/style/Dialog.qml` (M55.4).
- **Kontrakty:** [CONTROLS-P0.md](../design-language/components/CONTROLS-P0.md) (Popup) i [COMPONENTS-P1.md](../design-language/components/COMPONENTS-P1.md) (Dialog, Menu, ComboBox).
- **Odwołania do bieżącej wersji:** `README.md`, `docs/README.md`, dokumenty architektury, fundamentów, typografii i API.
