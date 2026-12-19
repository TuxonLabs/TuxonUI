# Tuxon Visual Baseline 1.0

**Obszar:** Tuxon Design Language (TDL)
**Wersja:** 1.0
**Status:** PROPOZYCJA do akceptacji Project Ownera
**Data:** 2026-12-18
**Dokumenty powiązane:** [VISUAL-SURFACES.md](VISUAL-SURFACES.md) (system powierzchni), [VISUAL-REFERENCE-MAPPING.md](VISUAL-REFERENCE-MAPPING.md) (inspiracje), [Color System 1.0](color/COLOR-SYSTEM.md)

## 1. Cel i zakres

Visual Baseline 1.0 przekłada zatwierdzony kierunek wizualny Tuxona na zasady projektowe dla **istniejących powierzchni TDE**. Jest punktem odniesienia dla:

- dalszych tokenów TDL (typografia, geometria, elewacja, ruch — następny etap),
- architektury motywów QML,
- specyfikacji komponentów `Tuxon*` i stylu QQC2.

Visual Baseline **nie** definiuje: wartości kolorów (robi to Color System 1.0), wartości liczbowych geometrii, typografii i ruchu (następny etap), API komponentów, implementacji QML/C++ ani zmian w architekturze TDE. Kwestie nierozstrzygnięte są oznaczone `VB-TBD-xx` (§9) lub identyfikatorami TBD z Color System.

**Granica odpowiedzialności.** TuxonUI opisuje *wygląd*. TDE zachowuje odpowiedzialność za umiejscowienie powierzchni (layer-shell, outputy, `outputId`), lifecycle, fokus, bezpieczeństwo i backendy. Tam, gdzie obecna architektura TDE ogranicza wygląd, Visual Baseline opisuje to jako **zależność integracyjną** (§8), a nie jako zmianę TDE.

## 2. Filozofia wizualna

> „Projektujemy desktop nowej generacji, który użytkownik Windowsa rozumie intuicyjnie, ale którego wygląd i jakość wykonania wykraczają poza dzisiejsze standardy”.

Z tej zasady wynikają cztery reguły pierwszeństwa, stosowane przy każdym konflikcie projektowym:

1. **Czytelność i dostępność przed efektem.** Efekt, który obniża czytelność, jest wyłączany (Opaque Surface), a nie kompensowany.
2. **Przewidywalność przed nowością.** Organizacja pulpitu, rozmieszczenie i nawigacja odpowiadają nawykom użytkownika Windowsa. Nowość dotyczy jakości wykonania, nie położenia elementów.
3. **Spójność przed lokalną optymalizacją.** Ta sama rola używa tego samego tokenu i materiału na każdej powierzchni.
4. **Własna estetyka.** Tuxon nie kopiuje Windows ani macOS. Konwencje UX są wspólne; forma, kolor, materiał i detal są własne ([VISUAL-REFERENCE-MAPPING.md](VISUAL-REFERENCE-MAPPING.md)).

## 3. Zatwierdzony kierunek: D2 — Clean Modern + Soft Glass

| Element kierunku | Przełożenie w Visual Baseline |
|---|---|
| Windows-first UX | dolny taskbar, launcher/start otwierany z lewej krawędzi panelu, Quick Settings przy obszarze statusu, przewidywalne skróty (Super, Super+Tab — obecna konfiguracja TDE) |
| Clean Modern | duże, spokojne płaszczyzny; mało powierzchni jednocześnie; jedna treść główna na powierzchnię; brak dekoracji bez funkcji |
| Soft Glass | Adaptive Glass jako opcjonalny materiał powierzchni unoszących się nad pulpitem (panel, overlay, komunikaty); zawsze z Opaque Surface ([VISUAL-SURFACES.md §4](VISUAL-SURFACES.md#4-materiały-adaptive-glass)) |
| Granatowo-niebieska tożsamość | palety Modern Light i Dark Elegant (Color System D-1, D-9) |
| Tuxon Blue jako akcent | `accent.*` tylko dla elementów aktywnych, wybranych i głównych akcji — nie jako kolor dekoracyjny dużych płaszczyzn |
| Zaokrąglone powierzchnie, kontrolowana głębia | hierarchia promieni (§4.4) i pięć poziomów głębi ([VISUAL-SURFACES.md §3](VISUAL-SURFACES.md#3-model-głębi)) |
| Spójna typografia i ikony | jeden zestaw ikon i jedna skala typografii dla wszystkich powierzchni — wartości: `VB-TBD-05`, zestaw ikon: `VB-TBD-03` |
| Równoważne Light i Dark | §5 |

Referencje motywów: **Modern Light** i **Dark Elegant**.

## 4. Zasady kompozycji

### 4.1 Układ pulpitu

```
┌──────────────────────────────────────────────────────────────────┐
│                                        ┌──────────────┐          │
│                                        │ powiadomienia│  (L4)    │
│                 pulpit / tapeta (L0)   └──────────────┘          │
│                                                                  │
│        ┌───────────────────────┐            ┌──────────────┐     │
│        │ Launcher / Overview   │            │Quick Settings│(L3) │
│        │ (L3)                  │            └──────────────┘     │
│        └───────────────────────┘                                 │
│                           ┌───────────┐                          │
│                           │ Audio OSD │  (L4)                    │
│                           └───────────┘                          │
├──────────────────────────────────────────────────────────────────┤
│ [Start] [Overview] │ zadania / aplikacje │      [status] [zegar] │  Panel (L1)
└──────────────────────────────────────────────────────────────────┘
```

Diagram pokazuje relacje, nie dokładne położenia. Obecne położenia popupów w TDE (centrowanie Launchera, Overview i Quick Settings na outputcie; powiadomienia w prawym górnym rogu; OSD nad dolną krawędzią) są opisane w §6 i §8.

### 4.2 Reguły kompozycji

1. **Jedna treść główna na powierzchnię.** Każda powierzchnia ma jeden dominujący element: wyszukiwanie (Launcher), siatkę miniatur (Overview), siatkę przełączników (Quick Settings), komunikat (powiadomienie), poziom (OSD), pole hasła (Lock Screen), mapę monitorów (Display Settings).
2. **Hierarchia w trzech stopniach.** (1) treść główna, (2) kontrolki i treść drugorzędna, (3) metadane i akcje pomocnicze. Rozróżnienie przez rozmiar i wagę tekstu, rolę tekstu (`text.primary` / `text.secondary` / `text.tertiary`) i rolę powierzchni — nie przez dodatkowe kolory.
3. **Grupowanie przez powierzchnię, nie przez linie.** Powiązane elementy łączy wspólne raised lub inset. Separatory (`border.subtle`) stosuje się tylko tam, gdzie grupowanie powierzchnią nie wystarcza.
4. **Rozwijanie w miejscu.** Szczegóły pojawiają się pod elementem, który je otworzył (inset), a nie w nowym popupie ([VISUAL-SURFACES.md §2.1](VISUAL-SURFACES.md#21-zasady-ról)).
5. **Krawędzie oddechu.** Każda powierzchnia ma stały margines wewnętrzny i stały odstęp między grupami. Wartości są tokenami Geometry (`VB-TBD-05`). Do ich zdefiniowania obowiązują wartości z TDE Guidelines 0.1 jako stan obecny, nie norma.
6. **Wyrównanie do wspólnej siatki.** Ikony, etykiety i kontrolki w obrębie powierzchni dzielą osie wyrównania. Panel i popupy otwierane z panelu wyrównują się do krawędzi swojego punktu wyzwolenia, o ile pozwala na to umiejscowienie TDE (§8, `VB-TBD-04`).

### 4.3 Ikony i typografia

- Jeden zestaw ikon, w jednym stylu i grubości linii, na wszystkich powierzchniach. Ikony informacyjne muszą mieć etykietę tekstową lub nazwę dostępności. Źródło ikon (freedesktop provider, własny zestaw lub oba) — `VB-TBD-03`.
- Jedna skala typografii z nazwanymi stopniami. Wartości, rodzina i wagi — następny etap TDL (`VB-TBD-05`). Visual Baseline wymaga jedynie, by każda powierzchnia używała tych samych nazwanych stopni dla tych samych ról.
- Obsługa systemowego skalowania czcionek jest wymagana (dostępność). Obecnie w TDE jej brak (inwentaryzacja M54 Task 2, §5).

### 4.4 Kształt i promienie

- **Hierarchia promieni:** zewnętrzna powierzchnia (popup, karta) ma promień większy lub równy promieniowi elementów wewnętrznych (wiersze, przyciski, pola). Elementy wewnętrzne mają promień mniejszy o wartość marginesu, tak aby krzywizny były koncentryczne.
- Elementy tego samego rodzaju mają ten sam promień na wszystkich powierzchniach (koniec stanu „6, 8 lub 10 px zależnie od miejsca” — inwentaryzacja, VC-04).
- Wartości promieni — tokeny Geometry (`VB-TBD-05`).
- **Zależność:** zaokrąglenie popupów wymaga przezroczystego okna; obecne popupy TDE są nieprzezroczyste i kwadratowe (§8, D-INT-02).

## 5. Light i Dark

1. **Jedna struktura, dwie palety.** Każda powierzchnia ma identyczny układ, hierarchię, stany i funkcje w obu motywach. Różnią się wyłącznie wartości tokenów (Color System D-3, D-4).
2. **Light jest projektowany pierwszy**, Dark drugi, System trzeci (D-11). Ocena każdej powierzchni obejmuje oba motywy.
3. **Głębia w obu motywach** — opis w [VISUAL-SURFACES.md §2.1 p. 5](VISUAL-SURFACES.md#21-zasady-ról). Projekt nie może zakładać, że „raised = jaśniejsze”.
4. **Akcent.** W Dark tekst na wypełnieniu akcentowym jest ciemny (`accent.foreground`, D-13). Komponenty nie zakładają białego tekstu na akcencie.
5. **Tapeta i motyw.** Domyślna tapeta powinna mieć wariant dla każdego motywu, aby utrzymać przewidywalny kontrast glass (`VB-TBD-02`).
6. **Przełączanie bez restartu.** Wszystkie powierzchnie zmieniają motyw w czasie działania (D-7). Tryb System działa według kontraktu Color System §5, który nie jest jeszcze kompletną specyfikacją implementacyjną (`TBD-M01`).

## 6. Dziewięć powierzchni interfejsu

Każda powierzchnia jest opisana w tym samym układzie. „Stan TDE” odnosi się do inwentaryzacji M54 Task 2 (`docs/TUXON-UI-INVENTORY.md`, lokalny materiał roboczy) i TDE `docs/TUXON_UI_GUIDELINES_0.1.md` (commit `edb28a7`). Opis docelowego wyglądu nie zmienia kontraktów TDE.

### 6.1 Desktop / Wallpaper

| Aspekt | Zasada |
|---|---|
| Rola | podłoże całego interfejsu (L0); tło dla glass; obszar, na którym użytkownik „odpoczywa” wzrokiem |
| Stan TDE | **brak powierzchni pulpitu/tapety** — `wf-background` wyłączony (`autostart_wf_shell = false`), Tuxon nie dostarcza własnej powierzchni tła |
| Kompozycja | pełnoekranowa tapeta lub jednolite `background.primary`; brak ikon pulpitu w 1.0 (ikony/elementy na pulpicie: `VB-TBD-06`) |
| Hierarchia | najniższa; tapeta nie konkuruje z panelem i overlay — powinna mieć spokojną strukturę w strefie panelu |
| Relacje | podłoże dla panelu (L1), overlay (L3) i komunikatów (L4); jej jasność wpływa na kontrast glass ([VISUAL-SURFACES.md §5](VISUAL-SURFACES.md#5-tapeta-jako-podłoże)) |
| Materiały | n/d (jest podłożem) |
| Light / Dark | domyślna tapeta w wariancie Light i Dark (`VB-TBD-02`); bez tapety: `background.primary` motywu |
| Ekrany | tapeta per output; skalowanie bez zniekształceń (dopasowanie z przycięciem); różne proporcje, w tym pionowe; brak założeń o jednym outputcie |
| Dostępność | tapeta nie może być warunkiem czytelności żadnego elementu; wszystkie elementy nad nią mają Opaque Surface |
| Stany | brak stanów interaktywnych w 1.0 |
| Zależność | właściciel renderowania L0 — `VB-TBD-01` (D-INT-01) |

### 6.2 Panel / Taskbar

| Aspekt | Zasada |
|---|---|
| Rola | stały punkt orientacji i główny punkt wejścia: start, przegląd, zadania, status, czas |
| Stan TDE | layer-shell, zakotwiczony u dołu, exclusive zone = wysokość panelu, jeden na output (`PanelManager`); przyciski Launcher/Overview/Quick Settings, zegar, wskaźnik audio jako placeholder tekstowy; nie przyjmuje fokusu klawiatury |
| Kompozycja | trzy strefy od lewej: **(1) start i przegląd**, **(2) obszar zadań/aplikacji**, **(3) status i zegar**. Strefa 3 jest jednym punktem wyzwolenia Quick Settings. Obszar zadań jest zależny od danych dostarczanych przez TDE (`VB-TBD-07`) |
| Hierarchia | przycisk Start najbardziej rozpoznawalny (ikona Tuxona); zadania — ikony z czytelnym wskaźnikiem stanu (uruchomione / aktywne / wymagające uwagi); status — ikony monochromatyczne `text.primary`; zegar — tekst `text.primary` |
| Relacje | otwiera Launcher, Overview i Quick Settings — przycisk otwartej powierzchni ma stan „aktywny”; OSD i Launcher pojawiają się nad panelem i nie mogą go przesłaniać |
| Materiały | base; Opaque obowiązkowy, Tinted/Full Glass dopuszczalne ([VISUAL-SURFACES.md §4.2](VISUAL-SURFACES.md#42-dopuszczalne-materiały-per-powierzchnia-propozycja)); `glass.border` lub `border.subtle` na górnej krawędzi oddziela panel od pulpitu |
| Light / Dark | ten sam układ; ikony statusu w obu motywach z `text.primary` |
| Ekrany | panel na każdym outputcie; zawartość strefy 2 może się zawijać lub skracać na wąskich outputach — strefy 1 i 3 zawsze widoczne; wysokość jako token Geometry (obecnie 36 px), skalowana z czynnikiem skali outputu |
| Dostępność | cele dotykowe/kliknięcia ≥ 24×24 px (WCAG 2.5.8); każdy przycisk z nazwą dostępności; wskaźniki stanu nie tylko kolorem (np. kropka/kreska + zmiana kształtu); zegar czytelny w obu motywach — kontrast **NOT VALIDATED** do czasu walidacji V-10 |
| Stany | hover, pressed, aktywny (otwarta powierzchnia, aktywne zadanie), wymaga uwagi (`status.warning` / `accent` + kształt), disabled (niedostępna funkcja, np. backend audio niedostępny) |
| Zależność | panel nie przyjmuje fokusu klawiatury — nawigacja klawiaturą po panelu wymaga decyzji TDE (`VB-TBD-08`) |

### 6.3 Launcher / Start

| Aspekt | Zasada |
|---|---|
| Rola | szybkie znalezienie i uruchomienie aplikacji; pierwsza powierzchnia po naciśnięciu Super |
| Stan TDE | per-output, tworzony na żądanie, layer-shell Overlay, **wyśrodkowany na outputcie**, maks. 760×560 (do 62 % outputu); fokus w polu wyszukiwania po otwarciu; strzałki/Enter/Escape |
| Kompozycja | od góry: **(1) pole wyszukiwania** (inset, pełna szerokość), **(2) siatka aplikacji** (kafle: ikona + etykieta), **(3) strefa dolna** — akcje sesji/zasilania jako opcja: `VB-TBD-09` |
| Hierarchia | wyszukiwanie zawsze pierwsze i z fokusem; wynik wyszukiwania zastępuje siatkę w tym samym miejscu (bez nowej warstwy); bieżący wybór klawiatury wyraźnie widoczny |
| Relacje | otwierany z przycisku Start (aktywny stan na panelu); zamknięcie Escape; nie współistnieje z innym popupem L3 (decyduje C++) |
| Materiały | overlay; Opaque obowiązkowy, glass dopuszczalny; pole wyszukiwania i kafle w stanie hover/wybrany na nieprzezroczystych inset/raised |
| Light / Dark | identyczne; etykiety kafli `text.primary` |
| Ekrany | rozmiar ograniczony ułamkiem outputu; liczba kolumn siatki wynika z dostępnej szerokości (bez poziomego przewijania); na małych outputach siatka przewija się pionowo |
| Dostępność | pole wyszukiwania z etykietą dostępności; wybór klawiatury: `state.selected` + obrys fokusu (R-05, R-08); etykiety niescięte bez możliwości odczytu pełnej nazwy (tooltip lub nazwa dostępności) |
| Stany | pole: puste / wpisywanie / brak wyników (komunikat `text.secondary`); kafel: hover, pressed, wybrany (klawiatura), uruchamianie (bez optymistycznego stanu — zgodnie z TDE) |
| Zależność | **położenie:** Windows-first sugeruje zakotwiczenie Launchera przy panelu nad przyciskiem Start; obecnie jest wyśrodkowany — zmiana umiejscowienia należy do TDE (`VB-TBD-04`, D-INT-03) |

### 6.4 Overview

| Aspekt | Zasada |
|---|---|
| Rola | przegląd obszarów roboczych i okien; przełączanie, przenoszenie, zamykanie, minimalizacja |
| Stan TDE | per-output, layer-shell Overlay, wyśrodkowany, maks. 900×650 (do 75 % outputu); miniatury obszarów roboczych i okien; akcje okna jako glify 12×12 px (poniżej zasady 24 px) |
| Kompozycja | **(1) pasek obszarów roboczych** (miniatury, aktywny wyróżniony), **(2) siatka okien bieżącego obszaru** (miniatura + tytuł + akcje), akcje okna widoczne przy hover/fokusie |
| Hierarchia | aktywny obszar roboczy i okno z fokusem — wskaźnik `accent.primary` (obrys) + niezależny od koloru wskaźnik (R-08); tytuły okien `text.primary`, metadane `text.secondary` |
| Relacje | otwierany z panelu i Super+Tab; nie współistnieje z Launcherem/Quick Settings |
| Materiały | overlay **Opaque** (bez glass w 1.0); miniatury na inset; opcjonalny backdrop pod spodem — krycie `TBD-C04` |
| Light / Dark | identyczne; miniatury okien prezentują zawartość okien, ramka miniatury z `border.default` |
| Ekrany | liczba kolumn wynika z liczby okien i rozmiaru outputu; miniatury zachowują proporcje okna |
| Dostępność | akcje okna jako cele ≥ 24×24 px (obecnie 12×12 — niezgodność z zasadą TDE i WCAG 2.5.8); każda miniatura z nazwą dostępności (tytuł okna); pełna obsługa klawiatury: wybór, akcje, Escape |
| Stany | miniatura: hover, wybrana (klawiatura), z fokusem (bieżące okno), przeciągana (przenoszenie między obszarami), pressed |
| Uwaga | obecny Overview to 1507-liniowy monolit oznaczony w inwentaryzacji jako REPLACE (prezentacja); Visual Baseline opisuje wygląd, kontrakty `DesktopViewsModel`/`DesktopActions` pozostają |

### 6.5 Quick Settings / Control Center

| Aspekt | Zasada |
|---|---|
| Rola | szybki dostęp do stanu systemu: audio, Wi-Fi, Bluetooth, jasność, zasilanie, blokada |
| Stan TDE | per-output, layer-shell Overlay, wyśrodkowany, 320×450 (do 30 % szer. / 50 % wys., rośnie z rozwiniętymi listami, maks. 90 % wys.); QML zgłasza intencje, stan wyłącznie potwierdzony przez backend; rozwijane listy (Wi-Fi, Bluetooth, zasilanie) |
| Kompozycja | **(1) siatka kafli przełączników** (Wi-Fi, Bluetooth i inne binarne funkcje: ikona + nazwa + stan), **(2) suwaki** (głośność, jasność), **(3) wiersz sesji** (blokada, zasilanie). Szczegóły kafla rozwijają się pod nim jako inset (np. lista sieci) |
| Hierarchia | kafel włączony: wypełnienie `accent.primary` / `accent.foreground`; wyłączony: raised; niedostępny: disabled z tekstem przyczyny; stan „w toku” jako tekst (zgodnie z TDE: bez optymistycznych stanów, bez spinnerów w 0.1) |
| Relacje | otwierany ze strefy statusu panelu; nie współistnieje z Launcherem/Overview; pole hasła Wi-Fi rozwija się w miejscu |
| Materiały | overlay; Opaque obowiązkowy, glass dopuszczalny; kafle raised, listy inset — nieprzezroczyste |
| Light / Dark | identyczne; w Dark tekst na włączonym kaflu ciemny (D-13) |
| Ekrany | szerokość stała w obrębie limitu outputu; długie listy przewijają się wewnątrz inset, nie powiększają powierzchni ponad limit |
| Dostępność | każdy kafel z rolą przełącznika i stanem dostępności; stan włączony nie tylko kolorem (tekst stanu); suwaki z wartością tekstową; potwierdzenia akcji niszczących (reboot/power off) w miejscu |
| Stany | kafel: off, on, w toku, niedostępny, błąd (`status.error` + tekst), hover, pressed, fokus; suwak: przeciąganie, wartość potwierdzona |
| Zależność | położenie przy strefie statusu panelu zamiast centrowania — `VB-TBD-04` (D-INT-03) |

### 6.6 Notifications / Notification Popup

| Aspekt | Zasada |
|---|---|
| Rola | krótkie, nieblokujące komunikaty aplikacji i systemu z akcjami |
| Stan TDE | stos kart, layer-shell, **prawy górny róg** (Top \| Right), bez exclusive zone, nie przyjmuje fokusu; akcje i zamknięcie; output wybiera presenter w C++ |
| Kompozycja | karta: **(1) ikona aplikacji + nazwa aplikacji** (metadane), **(2) tytuł** (`text.primary`), **(3) treść** (`text.secondary`), **(4) akcje** (przyciski raised), przycisk zamknięcia w rogu. Stos: najnowsza na górze, stały odstęp |
| Hierarchia | tytuł dominuje; pilność (`urgency` freedesktop) wyrażana paskiem/ikoną `status.*` i tekstem, nie samym kolorem tła |
| Relacje | nie zasłania panelu ani Quick Settings w sposób blokujący interakcję; w czasie blokady sesji ukryte (zachowanie TDE) |
| Materiały | base (karta); Opaque obowiązkowy; Tinted/Full Glass dopuszczalne, ale **treść drugorzędna na glass wymaga rozstrzygnięcia R-06/R-07** — do tego czasu karty z treścią używają Opaque |
| Light / Dark | identyczne |
| Ekrany | szerokość karty stała, wysokość wg treści z limitem i obcięciem z możliwością rozwinięcia; stos ograniczony liczbą widocznych kart; położenie względem panelu — `VB-TBD-10` |
| Dostępność | treść dostępna dla czytnika ekranu (kontrakt do ustalenia z TDE, bo karta nie przyjmuje fokusu — `VB-TBD-08`); czas wyświetlania nie krótszy niż potrzebny do przeczytania (decyduje C++); akcje ≥ 24×24 px |
| Stany | karta: pojawienie, hover (zatrzymanie wygaszania — decyzja TDE), akcja hover/pressed, zamykanie |

### 6.7 Lock Screen

| Aspekt | Zasada |
|---|---|
| Rola | ochrona sesji i odblokowanie hasłem; komunikaty PAM |
| Stan TDE | osobny proces `tuxon-lock`, ext-session-lock, powierzchnia na output; hasło, fokus, czyszczenie pola, komunikaty PAM; bezpieczeństwo w C++ |
| Kompozycja | **(1) tło blokady** (tapeta blokady lub `background.primary`), **(2) zegar i data** (duże, `text.primary`), **(3) karta odblokowania**: nazwa użytkownika, pole hasła (inset), komunikat (`status.error.value` dla błędu PAM, `text.secondary` dla informacji) |
| Hierarchia | zegar dominuje w spoczynku; po interakcji fokus i uwaga na polu hasła; komunikat błędu bezpośrednio pod polem |
| Relacje | zastępuje wszystkie powierzchnie L1–L4 (L5); nie pokazuje treści sesji, powiadomień ani OSD |
| Materiały | karta odblokowania: Opaque obowiązkowy. Glass **wyłącznie w scenie** nad własnym obrazem tła blokady renderowanym przez proces blokady — nigdy nad zawartością sesji. Tinted/Full Glass dopuszczalne tylko w tym sensie |
| Light / Dark | identyczne; motyw zgodny z wynikowym motywem sesji — czy proces blokady używa tych samych tokenów i jak otrzymuje motyw: `VB-TBD-11` |
| Ekrany | na każdym outputcie powierzchnia blokady; karta odblokowania na outputcie z fokusem wejścia (decyzja TDE), na pozostałych zegar/tło |
| Dostępność | pole hasła z etykietą; błąd nie tylko kolorem (tekst); fokus widoczny; działanie przy reduced transparency i bez blur — Opaque |
| Stany | spoczynek, wpisywanie, weryfikacja (tekst „w toku”), błąd hasła, komunikat PAM, odblokowanie |
| Uwaga | obecny rendering oznaczony w inwentaryzacji jako REPLACE; wąski kontrakt bezpieczeństwa i wejścia pozostaje bez zmian. Visual Baseline nie zmienia PAM, ext-session-lock ani lifecycle |

### 6.8 Audio OSD

| Aspekt | Zasada |
|---|---|
| Rola | chwilowe potwierdzenie zmiany głośności/wyciszenia |
| Stan TDE | jedna karta 280×56, layer-shell Overlay, zakotwiczona u dołu (środek), 72 px nad dolną krawędzią, bez fokusu i wejścia wskaźnika; tylko na skonfigurowanym primary output; znika 1500 ms po ostatniej potwierdzonej zmianie; ukryta przy blokadzie — decyduje `AudioOsdController` |
| Kompozycja | jedna karta, od lewej: **ikona** (stan głośności/wyciszenia), **pasek poziomu**, **wartość procentowa** |
| Hierarchia | pasek poziomu dominuje; wartość tekstowa jako potwierdzenie; wyciszenie — inna ikona **i** inny kolor wypełnienia paska (nie tylko kolor) |
| Relacje | nad panelem, nie zasłania go; nie współzawodniczy z powiadomieniami (inne miejsce ekranu) |
| Materiały | base (karta); Opaque obowiązkowy, glass dopuszczalny (mało tekstu, `text.primary`) |
| Light / Dark | identyczne; wypełnienie paska `accent.primary`, tor `border.default` lub `surface.inset` |
| Ekrany | wyłącznie primary output (decyzja C++); rozmiar karty jako token Geometry skalowany z outputem |
| Dostępność | nie przyjmuje fokusu ani wejścia; zmiana głośności powinna być ogłaszana dostępności (kontrakt z TDE — `VB-TBD-08`); kontrast paska względem toru — non-text 3:1 **NOT VALIDATED** |
| Stany | pojawienie, aktualizacja poziomu, wyciszenie, zanikanie |
| Uwaga | inwentaryzacja rekomenduje OSD jako pierwszą, referencyjną powierzchnię migracji — dobra powierzchnia do weryfikacji Visual Baseline |

### 6.9 Display Settings

| Aspekt | Zasada |
|---|---|
| Rola | konfiguracja układu, rozdzielczości i skali monitorów z bezpiecznym potwierdzeniem |
| Stan TDE | osobny program, okno 760×500 (min. 480×360); kanwa z przeciąganymi prostokątami monitorów, apply/reset/potwierdzenie; `wlr-output-management`; bez animacji |
| Kompozycja | **(1) kanwa układu** (inset na background) z prostokątami monitorów, **(2) panel właściwości wybranego monitora** (rozdzielczość, skala, orientacja, primary), **(3) pasek akcji** (Zastosuj — akcja główna `accent`, Resetuj — drugorzędna) |
| Hierarchia | wybrany monitor wyróżniony obrysem `accent.primary` i etykietą; akcja główna jedna; okno potwierdzenia zmian z odliczaniem jako komunikat `status.warning` + tekst |
| Relacje | jedyna z dziewięciu powierzchni będąca zwykłym oknem aplikacji — wzorzec dla przyszłych okien ustawień Tuxon |
| Materiały | background + base, **Opaque** (bez glass w 1.0) |
| Light / Dark | identyczne; prostokąty monitorów raised z nazwą i numerem |
| Ekrany | okno skalowalne; kanwa skaluje układ do dostępnego miejsca (stan TDE); przy minimalnym rozmiarze panel właściwości przechodzi pod kanwę |
| Dostępność | układ monitorów obsługiwalny bez przeciągania (wybór + pola liczbowe/strzałki — `VB-TBD-12`); etykiety monitorów tekstowe; akcje ≥ 24×24 px |
| Stany | monitor: hover, wybrany, przeciągany, kolizja/nieprawidłowe położenie (`status.error`); akcje: disabled do czasu zmiany; potwierdzenie: odliczanie, przywrócenie |

## 7. Relacje między powierzchniami

| Z | Do | Relacja |
|---|---|---|
| Panel | Launcher, Overview, Quick Settings | punkt wyzwolenia; przycisk otwartej powierzchni w stanie aktywnym |
| Launcher, Overview, Quick Settings | siebie nawzajem | wzajemnie wykluczające się w danym kontekście (decyduje C++) |
| Powiadomienia, OSD | wszystkie L1–L3 | nie przyjmują fokusu, nie blokują interakcji |
| Lock Screen | wszystkie pozostałe | zastępuje L1–L4; brak treści sesji |
| Display Settings | pozostałe | zwykłe okno; zmiana układu outputów wpływa na rozmieszczenie panelu i popupów (TDE) |
| Pulpit | wszystkie | podłoże; jego jasność ogranicza warianty glass |

Wspólne dla wszystkich: te same tokeny dla tych samych ról, te same stany, ten sam zestaw ikon i skala typografii, ta sama logika materiałów i Resolved Effects.

## 8. Zachowanie responsywne, multi-monitor i zależności integracyjne

### 8.1 Zasady responsywne

1. **Rozmiar jako ułamek outputu z limitem.** Popupy mają maksymalny rozmiar ograniczony ułamkiem outputu (stan TDE). Zawartość dopasowuje się przez liczbę kolumn i przewijanie, nie przez skalowanie tekstu.
2. **Skala outputu.** Wszystkie wymiary są wyrażane w jednostkach niezależnych od gęstości i skalowane czynnikiem outputu. Poprawność fractional scaling i hotplug jest **NOT VERIFIED** (inwentaryzacja §9) — wymagana walidacja runtime.
3. **Małe outputy** (np. 1366×768) — wszystkie powierzchnie muszą być w pełni użyteczne. Strefy panelu 1 i 3 zawsze widoczne. Popupy przewijają się zamiast wychodzić poza output.
4. **Duże i pionowe outputy** — brak rozciągania treści na całą szerokość. Siatki rosną liczbą kolumn do rozsądnego limitu.
5. **Systemowe skalowanie tekstu** — układ musi znieść większy tekst bez obcinania kluczowych informacji.

### 8.2 Multi-monitor (stan TDE, bez zmian)

- Panel: jeden na output. Launcher, Overview, Quick Settings: per output, otwierane na outputcie wywołania (`outputId`). Powiadomienia: output wybiera presenter. OSD: skonfigurowany primary output. Lock Screen: powierzchnia na każdy output.
- Visual Baseline nie zmienia tych reguł. Wygląd powierzchni jest identyczny na każdym outputcie, z wyjątkiem skali.

### 8.3 Zależności integracyjne (ograniczenia TDE wpływające na wygląd)

| ID | Ograniczenie | Wpływ na wygląd | Charakter |
|---|---|---|---|
| D-INT-01 | brak powierzchni pulpitu/tapety w TDE | brak L0 kontrolowanego przez Tuxon; glass nie ma przewidywalnego podłoża | decyzja architektoniczna TDE — `VB-TBD-01` |
| D-INT-02 | popupy Launcher/Overview/Quick Settings są nieprzezroczystymi, kwadratowymi oknami | brak zaokrągleń popupów i brak Tinted/Full Glass na overlay | wymaga przezroczystych okien po stronie TDE |
| D-INT-03 | popupy L3 są wyśrodkowane na outputcie (layer-shell bez kotwic) | Launcher i Quick Settings nie są przy punkcie wyzwolenia (Windows-first) | umiejscowienie należy do TDE — `VB-TBD-04` |
| D-INT-04 | brak blur w produkcyjnych QML; wykonawca blur nieustalony | Full Glass niedostępny do czasu decyzji `TBD-G06` i capability contract | Color System `TBD-G06`, `TBD-G05` |
| D-INT-05 | panel, powiadomienia i OSD nie przyjmują fokusu klawiatury | ograniczona nawigacja klawiaturą i ogłaszanie dostępności | kontrakt TDE — `VB-TBD-08` |
| D-INT-06 | `org.kde.layershell` jest zależnością shellu TDE | TuxonUI nie może jej importować; umiejscowienie zostaje w TDE lub adapterze | zasada izolacji (Color System D-16) |
| D-INT-07 | stan „w toku” jako tekst, brak animacji w 0.1 | brak wskaźników postępu i przejść | tokeny Motion — następny etap (`VB-TBD-05`) |

## 9. Kwestie otwarte

Status: **TBD — wymaga decyzji Project Ownera lub architektury TDE.** Visual Baseline nie rozstrzyga tych kwestii.

| ID | Kwestia | Dlaczego wymaga osobnej decyzji |
|---|---|---|
| `VB-TBD-01` | właściciel renderowania pulpitu/tapety (L0) | TDE nie ma takiej powierzchni; to decyzja architektoniczna TDE (proces, warstwa, multi-output) |
| `VB-TBD-02` | domyślna tapeta i jej warianty Light/Dark | decyzja artystyczna i licencyjna; wpływa na kontrast glass |
| `VB-TBD-03` | źródło i styl ikon (freedesktop, własny zestaw, oba) | otwarte pytanie inwentaryzacji; wpływa na licencje i spójność |
| `VB-TBD-04` | umiejscowienie Launchera i Quick Settings względem panelu (zakotwiczenie zamiast centrowania) | zmiana umiejscowienia layer-shell należy do TDE |
| `VB-TBD-05` | tokeny Typography / Geometry / Elevation / Motion (wartości) | zakres następnego etapu TDL |
| `VB-TBD-06` | elementy na pulpicie (ikony, widżety) | brak w TDE i w kierunku D2; decyzja produktowa |
| `VB-TBD-07` | zawartość obszaru zadań panelu (przypięte, uruchomione, grupowanie) | wymaga danych i kontraktu TDE (Wayfire przez `DesktopState`) |
| `VB-TBD-08` | nawigacja klawiaturą i ogłaszanie dostępności dla powierzchni bez fokusu (panel, powiadomienia, OSD) | kontrakt fokusu i dostępności należy do TDE |
| `VB-TBD-09` | akcje sesji/zasilania w Launcherze (obecnie w Quick Settings) | decyzja produktowa; ryzyko duplikacji |
| `VB-TBD-10` | położenie powiadomień (obecnie prawy górny róg) względem dolnego panelu | decyzja produktowa i umiejscowienie TDE |
| `VB-TBD-11` | motyw i tokeny w procesie Lock Screen (osobny proces) | granica bezpieczeństwa; sposób przekazania motywu |
| `VB-TBD-12` | alternatywa dla przeciągania w Display Settings | wymaga zmiany prezentacji kontrolera TDE |

Kwestie Color System mające wpływ na Visual Baseline (pozostają otwarte): `TBD-G01` (kolor Opaque Surface), `TBD-G04`, `TBD-G05`, `TBD-G06`, `TBD-C01`…`TBD-C05`, `TBD-M01`, rekomendacje R-01…R-09.

## 10. Kryteria akceptacji Visual Baseline

Visual Baseline 1.0 jest zaakceptowany, gdy Project Owner potwierdzi, że:

1. Dziewięć powierzchni ma opisaną rolę, kompozycję, hierarchię, relacje, materiały, Light/Dark, zachowanie na różnych ekranach, dostępność i stany (§6).
2. Wszystkie kolory są wyrażone tokenami semantycznymi Color System 1.0; brak nowych wartości kolorów.
3. Każda powierzchnia z glass ma Opaque Surface, a zestaw dopuszczalnych materiałów per powierzchnia ([VISUAL-SURFACES.md §4.2](VISUAL-SURFACES.md#42-dopuszczalne-materiały-per-powierzchnia-propozycja)) jest zaakceptowany.
4. Żadna zasada nie wymaga zmiany architektury, kontraktów, lifecycle ani bezpieczeństwa TDE; ograniczenia są opisane jako zależności (§8.3).
5. Nie zadeklarowano zgodności WCAG dla elementów niezweryfikowanych.
6. Kwestie otwarte (§9) są zaakceptowane jako otwarte albo rozstrzygnięte osobną decyzją.

Kryteria dla przyszłych implementacji powierzchni (weryfikowane w kolejnych etapach): ten sam układ w Light i Dark; poprawne działanie w Opaque Surface bez glass; cele ≥ 24×24 px; widoczny fokus; stan wybrany i aktywny nie tylko kolorem; poprawne działanie na wielu outputach i przy różnych skalach; walidacja kontrastu w renderowanym UI (`TBD-V01`).
