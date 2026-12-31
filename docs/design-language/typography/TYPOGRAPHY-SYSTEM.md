# Tuxon Typography System 1.0

**Wersja:** 1.0 (2026-12-31)
**Status:** **ZATWIERDZONY** przez Project Ownera. Ostateczna ocena wizualna wymiarów, wag i interlinii nastąpi w Gallery.

Powiązane:
- [Foundation Tokens](../foundation/FOUNDATION-TOKENS.md);
- [Tuxon Color System 1.2](../color/COLOR-SYSTEM.md);
- [zasada spójności wizualnej `D-VC-01`](../VISUAL-CONSISTENCY-PRINCIPLE.md);
- [architektura TuxonUI](../../architecture/ARCHITECTURE.md).

| Oznaczenie | Znaczenie |
|---|---|
| **ZATWIERDZONE** | decyzja Project Ownera |
| **POMIAR** | stan zmierzony 2026-12-31 w instalacji referencyjnej (Debian 13) |
| **M55.2** | szczegół wykonawczy ustalany w implementacji, w granicach zatwierdzonych zasad |

## 1. Zasady

1. **Kierunek (ZATWIERDZONE):** ergonomia i czytelność Windows 11, dostosowane do własnej tożsamości Tuxona. Adaptujemy zasady, nie kopiujemy zasobów (D-VC-01 §2).
2. **TuxonUI wybiera font interfejsu jawnie po nazwie rodziny.** Nie zmienia globalnej konfiguracji Fontconfig.
3. **Fontów nie osadza się w `libTuxonUI`** (ZATWIERDZONE). Dostarczają je niezależne pakiety systemowe, docelowo z przyszłego projektu `tuxon-fonts` (§8).
4. **Tekst jest skalowalny.** Wartości są referencyjne w pikselach logicznych przy skali 100% i idą za preferencjami użytkownika (§5).
5. **Wartości typografii są tokenami.** Rozmiary, wagi i interlinie należą do wspólnego, niezależnego od technologii źródła prawdy, a nie do kodu biblioteki (ZATWIERDZONE).
6. **Polski jest językiem referencyjnym czytelności.** Każdy krój i każda rola muszą poprawnie wyświetlać polskie znaki (§7).

## 2. Rodziny fontów interfejsu

| Rola | Rodzina | Status |
|---|---|---|
| font interfejsu (`type.family`) | **Selawik** | ZATWIERDZONE; w oficjalnej dystrybucji Tuxona obowiązkowy (`tuxon-fonts`) |
| fallback | **Noto Sans** | ZATWIERDZONE |
| fallback ostatni | font systemowy Qt | ZATWIERDZONE |
| wykluczony | Hindoe UI | ZATWIERDZONE |
| font monospace UI | — | otwarte; decyzja później |

**POMIAR:**
- **Selawik** (wersja 66191) był w instalacji referencyjnej zainstalowany ręcznie, a nie z pakietu Debiana.
- Selawik ma 5 krojów pionowych: Light, Semilight, Regular, Semibold i Bold. **Nie ma kursywy.**
- Fontconfig zgłasza dla Light i Semilight tę samą wagę (50). System 1.0 używa tylko Regular, Semibold i Bold, więc to nie blokuje.
- **Noto Sans** pochodzi z pakietu systemowego i ma pełny zestaw wag.

## 3. Hierarchia (role) — ZATWIERDZONE

Rozmiary i interlinie w pikselach logicznych przy skali 100%. Wagi w skali OpenType.

| Rola | Zastosowanie | Rozmiar (`type.*`) | Interlinia (`typeLineHeight.*`) | Waga (`typeWeight.*`) |
|---|---|---:|---:|---|
| `caption` | tekst pomocniczy, podpisy, metadane | 12 | 16 | Regular / 400 |
| `body` | tekst podstawowy, etykiety kontrolek | 14 | 20 | Regular / 400 |
| `bodyLarge` | tekst wyróżniony, większy tekst | 18 | 24 | Regular / 400 |
| `heading` | nagłówek sekcji | 20 | 28 | Semibold / 600 |
| `title` | tytuł strony | 28 | 36 | Semibold / 600 |

Zasady:
- **Bold / 700** pozostaje dostępny do szczególnych wyróżnień tekstowych. Nie jest osobną rolą.
- **Kursywa:** standardowe elementy UI nie używają sztucznej (syntetyzowanej) kursywy. Ograniczenie nie dotyczy treści dokumentów ani aplikacji prezentujących formatowany tekst.
- **Tokeny:** `type.<rola>` (rozmiar), `typeWeight.<rola>` i `typeLineHeight.<rola>` w pliku `tuxon-foundation-tokens-1.0.json` ([Foundation Tokens §3](../foundation/FOUNDATION-TOKENS.md#3-struktura)). Biblioteka czyta je z tokenów i nie ma własnych stałych.
- Nowych ról się nie tworzy. Zmiana wartości wymaga decyzji Project Ownera po ocenie w Gallery.

Interlinie odpowiadają ergonomii skali Windows 11 dla tych samych rozmiarów (około 1,29–1,43 rozmiaru). Polskie diakrytyki górne i dolne (`Ż`, `ą`, `ę`) potrzebują miejsca; sprawdza to Gallery (§7).

## 4. Dostępność fontów i fallback — ZATWIERDZONE

| Sytuacja | Zachowanie |
|---|---|
| Selawik zainstalowany | rodzina `Selawik` |
| brak Selawika | rodzina `Noto Sans` |
| brak obu | font systemowy Qt (`QFontDatabase::systemFont(QFontDatabase::GeneralFont)`) |
| znak nieobecny w foncie (np. U+00A0 w Selawiku, §7) | zastępowanie pojedynczych znaków przez Qt i Fontconfig (zachowanie platformy) |

- **Diagnostyka wyboru rodziny (ZATWIERDZONE):** `Typography` udostępnia wybraną rodzinę i stan wyboru, np. `selawik`, `fallback` albo `system`. Użytkownik końcowy nie dostaje komunikatu. Nazwy właściwości: M55.2.
- **Bez kopii fontu:** biblioteka niczego nie kopiuje ani nie instaluje i nie zmienia globalnego Fontconfig.
- Zależności pakietu biblioteki od fontów (np. `Recommends` dla Noto Sans) ustala etap pakietowania (M55.5). W oficjalnej dystrybucji obowiązkowość Selawika zapewnia `tuxon-desktop`, który wymaga `tuxon-fonts` (§8).

## 5. Skalowanie — ZATWIERDZONE

| Warstwa | Mechanizm |
|---|---|
| skala ekranu (HiDPI, skala ułamkowa) | Qt: piksele logiczne × współczynnik urządzenia. **Oddzielona** od skalowania tekstu |
| rozmiar tekstu użytkownika | `Theme.textScale`, domyślnie **1,0** |
| geometria kontrolek | wysokości kontrolek ([Foundation Tokens](../foundation/FOUNDATION-TOKENS.md), `size.*`) są minimalne; kontrolki **rosną automatycznie** wraz z tekstem |

- `Theme.textScale` mnoży **rozmiar i interlinię** roli: `type.<rola> × textScale` oraz `typeLineHeight.<rola> × textScale`. Zaokrąglenie do piksela logicznego: M55.2.
- Wartość ustawia aplikacja albo adapter środowiska. W TDE źródłem będzie Appearance Service. Biblioteka nie zapisuje preferencji.

**Testy:**
- skale ekranu 100, 125, 150 i 200%;
- **powiększenie samego tekstu** do 200% (`textScale` 1,0, 1,25, 1,5 i 2,0) przy skali ekranu 100%;
- brak obcinania tekstu i nakładania kontrolek; kontrolki rosną z tekstem.

## 6. Status i pozycje dalsze

Rozstrzygnięcia Project Ownera:

| Pozycja | Rozstrzygnięcie |
|---|---|
| wagi i interlinie | tabela §3 |
| kursywa | bez sztucznej kursywy w standardowym UI; dokumenty i tekst formatowany bez ograniczenia |
| fallback przy braku obu rodzin | font systemowy Qt, z diagnostyką |
| mechanizm rozmiaru tekstu | `Theme.textScale`, domyślnie 1,0; tekst i interlinia; HiDPI oddzielnie |
| tokeny czy stałe | tokeny `typeWeight.*` i `typeLineHeight.*` |

Dalsze pozycje:
- ostateczna ocena wizualna w Gallery;
- font monospace UI (później);
- dystrybucja i weryfikacja fontów: projekt `tuxon-fonts` (§8), poza M55.

## 7. Polskie znaki i czytelność

**POMIAR pokrycia** (`fc-query`, 30 znaków):
- polskie litery `ąćęłńóśźż ĄĆĘŁŃÓŚŹŻ`;
- cudzysłowy `„”‚’«»`;
- myślniki `–` i `—`;
- twarda spacja U+00A0;
- `€`, `…` i `·`.

| Plik | Wynik |
|---|---|
| Selawik Light, Semilight, Regular, Semibold, Bold | **29/30**; brak U+00A0 (twarda spacja) |
| Noto Sans Regular | **30/30** |

Brak twardej spacji nie blokuje: Qt zastąpi ją znakiem z fontu zapasowego o podobnej szerokości. Trzeba to jednak sprawdzić w Gallery, bo szerokość może się nieco różnić.

**Kryteria akceptacji w Gallery:**
- **Tekst próbny:** „Zażółć gęślą jaźń. ZAŻÓŁĆ GĘŚLĄ JAŹŃ.”, z cudzysłowami „ ” i myślnikami.
- **Zakres prezentacji:** każda rola z §3, w obu motywach, w Selawiku i w Noto Sans.
- **Kontrola diakrytyków:** nie są przycinane przez interlinię ani przez obszar kontrolki, przy każdej skali z §5.
- **Kontrast tekstu:** według Color System 1.2 (tokeny `text.*`, WCAG 2.2 AA).
- **Ocena czytelności:** ostateczna ocena należy do Project Ownera, w Gallery.

**Testy automatyczne w M55.2 i M55.3:**
- `QFontDatabase` rozwiązuje rodzinę i wagi;
- fallback działa przy braku fontu, w środowisku testowym bez Selawika;
- zrzut offscreen tekstu próbnego.

## 8. Fonty zgodności (dokumenty), ZATWIERDZONE

Pełny zestaw:

| Font oryginalny | Zamiennik |
|---|---|
| Segoe UI | Selawik |
| Aptos | Intos |
| Calibri | Carlito |
| Calibri Light | Carlito26 Light |
| Cambria | Caladea |
| Arial | Arimo |
| Times New Roman | Tinos |
| Courier New | Cousine |
| Georgia | Gelasio |
| Verdana | Fauxdana |
| Tahoma | Taquoma |
| Trebuchet MS | Springald |
| Impact | Smack Dab |
| Century Gothic | Outfit Gothic |
| Comic Sans | Comic Relief |

**Dostarczanie (decyzja Project Ownera): przyszły niezależny projekt `tuxon-fonts`** ([roadmapa](../../architecture/ROADMAP.md#3-przyszły-projekt-tuxon-fonts)):
- repozytorium `TuxonLabs/tuxon-fonts`, pakiet binarny `tuxon-fonts`, architektura `all`;
- zakres fontów: Selawik jako obowiązkowy font interfejsu oficjalnej dystrybucji, Noto Sans jako fallback i wszystkie 15 rodzin zgodności;
- zakres prac: aliasy Fontconfig, weryfikacja licencji, pochodzenia i wersji oraz testy polskich znaków i zgodności metrycznej;
- korzysta z istniejących pakietów Debiana, jeśli dostarczają odpowiednie fonty, i nie dubluje plików należących do pakietów systemowych;
- docelowy pakiet `tuxon-desktop` wymaga `tuxon-fonts`;
- **projektu nie rozpoczęto:** repozytorium nie istnieje, fontów nie pobierano, pakietu nie budowano.

Zasady:
- **Aliasy Fontconfig** dla dokumentów należą do `tuxon-fonts`, a nie do TuxonUI.
  - UI Tuxona żąda `Selawik` po nazwie, więc alias `Segoe UI → Selawik` dotyczy tylko dokumentów i aplikacji żądających Segoe UI.
  - **POMIAR:** dziś `fc-match 'Segoe UI'` zwraca Noto Sans; aliasu nie ma.
- **Weryfikacja przed dystrybucją** (ZATWIERDZONE), dla każdej rodziny:
  - źródło przypięte do wydania lub commita i licencja;
  - pokrycie polskie dla każdego kroju (§7);
  - zgodność metryk z deklaracją.

  Znane pozycje do wyjaśnienia:
  - etykieta licencji Smack Dab;
  - dokładne źródła Outfit Gothic i Carlito26 Light;
  - przypięcie wersji Carlito ze względu na różnice metryk pionowych między wydaniami.
- **Licencja Selawika:** w katalogu instalacji nie ma pliku licencji. Licencję i pochodzenie trzeba udokumentować przed dystrybucją pakietu.

## 9. Zgodność z D-VC-01

- Typografia jest częścią TDL i obowiązuje wszystkie technologie.
- Tokeny typografii są niezależne od technologii, więc przyszła integracja Qt Widgets, GTK i innych technologii (etap Cross-Toolkit Visual Integration) może z nich korzystać bez czytania kodu QML.
- Inne toolkity uzyskują ten sam font przez nazwę rodziny i fonty z `tuxon-fonts`, bez zmian w bibliotece.
- Wartości z §3 i §5 są decyzjami Project Ownera. Ostateczna ocena wizualna należy do Gallery.
