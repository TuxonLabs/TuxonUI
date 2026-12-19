# Visual Reference Mapping 1.0 — inspiracje a rozwiązania Tuxona

**Część:** [Visual Baseline 1.0](VISUAL-BASELINE.md)
**Status:** PROPOZYCJA do akceptacji Project Ownera
**Data:** 2026-12-18

## 1. Cel i zasady

Dokument rozdziela **inspiracje** od **własnych rozwiązań Tuxona**. Dla każdej referencji określa: co jest wartościowym wzorcem, co można zaadaptować koncepcyjnie, czego nie kopiujemy i jak wzorzec przekształcamy w język wizualny Tuxona.

Zasady obowiązujące wszystkie referencje:

1. **Inspiracja dotyczy jakości i charakteru, nie formy.** Nie przenosimy kształtów, ikon, układów 1:1, nazw, kolorów ani zasobów graficznych.
2. **Bez kodu i bez architektury.** Nie kopiujemy kodu, motywów, plików konfiguracyjnych, efektów ani rozwiązań zależnych od KDE Plasma/KWin, Windows lub macOS. TuxonUI pozostaje niezależne od KDE Plasma, KWin i Wayfire IPC (Color System D-16).
3. **Kolor zawsze z Color System 1.0.** Żadna referencja nie wprowadza wartości kolorów. Materiały wyłącznie wg [ADAPTIVE-GLASS.md](color/ADAPTIVE-GLASS.md) (Opaque obowiązkowy).
4. **Konwencje UX ≠ wygląd.** Wspólne konwencje interakcji (dolny pasek, przycisk start, Escape zamyka popup) są dopuszczalne, bo użytkownik ich oczekuje. Wygląd jest własny.
5. **Ocena referencji jest koncepcyjna.** Opisy dotyczą publicznie prezentowanego charakteru projektów, nie ich implementacji. Publiczne informacje o pearOS i WildOS są w dużej części samoopisem projektów i recenzjami, więc szczegóły wymagają weryfikacji przed powołaniem się na nie w decyzjach (§6).

## 2. pearOS — Liquid Gel, Control Center, dock, launcher

Kontekst: dystrybucja Linuksa na KDE Plasma, prezentująca spójny język wizualny „Liquid Gel” obejmujący dock, launcher, paski i okna systemowe, o estetyce zbliżonej do macOS.

| Pytanie | Odpowiedź |
|---|---|
| **Wartościowy wzorzec** | spójność materiału na wszystkich powierzchniach systemowych; miękkie, „płynne” wrażenie powierzchni; staranne detale (krzywizny, obrysy, odstępy); Control Center jako siatka kafli z suwakami; launcher pełnoekranowy lub duży, z dominującym wyszukiwaniem |
| **Adaptacja koncepcyjna** | jeden materiał systemowy dla wszystkich powierzchni unoszących się nad pulpitem; kafle przełączników z rozwijaniem szczegółów; dbałość o koncentryczne promienie i jednolite obrysy |
| **Czego nie kopiujemy** | estetyki i układu macOS (górny pasek menu, dock jako główny punkt wejścia, przyciski okien w stylu macOS); kształtów ikon i grafik; efektów zależnych od KWin; intensywności przezroczystości obniżającej czytelność; kodu, motywów i zasobów |
| **Przekształcenie w Tuxona** | „Liquid Gel” → **Soft Glass**: subtelny, z jedną intensywnością na motyw (`glass.surface`), zawsze z Opaque Surface i resolverem Resolved Effects. Dock → **dolny taskbar** (Windows-first), nie dock. Control Center → **Quick Settings** z siatką kafli, suwakami i inset pod kaflem ([VISUAL-BASELINE.md §6.5](VISUAL-BASELINE.md#65-quick-settings--control-center)). Launcher → **Start** z wyszukiwaniem na górze i siatką aplikacji, otwierany z panelu |

## 3. WildOS — integracja wizualna aplikacji z systemem

Kontekst: dystrybucja na Debianie z KDE Plasma 6, zorientowana na migrację z Windows. Zastępuje m.in. menu start, taskbar, ustawienia, menedżer plików i sklep własnymi interfejsami.

| Pytanie | Odpowiedź |
|---|---|
| **Wartościowy wzorzec** | aplikacje systemowe (ustawienia, menedżer plików, sklep) i powłoka wyglądają jak jeden produkt; łagodne wejście dla użytkownika Windowsa; przewidywalne rozmieszczenie elementów |
| **Adaptacja koncepcyjna** | te same tokeny, materiały, ikony i skala typografii dla powłoki i aplikacji systemowych; okno ustawień jako wzorzec dla aplikacji (Display Settings jako pierwszy przypadek, [VISUAL-BASELINE.md §6.9](VISUAL-BASELINE.md#69-display-settings)); własny styl QQC2, dzięki któremu aplikacje Qt Quick dziedziczą wygląd Tuxona |
| **Czego nie kopiujemy** | wiernego odwzorowania wyglądu Windows 11; rozwiązań opartych na KDE Plasma (motywy Plasma, KWin, Plasma widgets); integracji maszyn wirtualnych i warstw zgodności (poza zakresem TuxonUI) |
| **Przekształcenie w Tuxona** | integracja przez **wspólne tokeny i styl QQC2**, a nie przez motyw innego środowiska. Konwencje Windows (dolny pasek, start, status przy zegarze) tak, wygląd Windows nie. Aplikacje spoza Tuxona uzyskują spójny tryb kolorów przez publikację XDG (Color System §5), nie przez przejmowanie ich stylu |

## 4. Fluent Design — wyłącznie źródło inspiracji i wzorców

Kontekst: system projektowy Microsoftu (materiały typu akryl/mica, światło, głębia, ruch, skala).

| Pytanie | Odpowiedź |
|---|---|
| **Wartościowy wzorzec** | materiał półprzezroczysty z rozmyciem i **automatycznym przejściem na wariant nieprzezroczysty** przy oszczędzaniu energii, braku fokusu lub ustawieniach dostępności; wyraźna hierarchia warstw; widoczny fokus klawiatury; konsekwentne stany interakcji; dostępność jako wymóg |
| **Adaptacja koncepcyjna** | model **User Preferences → System Capabilities → Resolved Effects** z bezpiecznym fallbackiem (już zatwierdzony: Color System D-17, D-18); poziomy głębi L0–L5 ([VISUAL-SURFACES.md §3](VISUAL-SURFACES.md#3-model-głębi)); jednolite stany hover/pressed/selected/focus |
| **Czego nie kopiujemy** | nazw materiałów i komponentów, wartości, ikon (Segoe Fluent Icons), typografii (Segoe UI), układów i kształtów specyficznych dla Windows 11; kodu i bibliotek (WinUI) |
| **Przekształcenie w Tuxona** | akryl/mica → **Adaptive Glass** z trzema materiałami (Opaque / Tinted / Full Glass) i własnymi wartościami Color System. Przejście na nieprzezroczysty wariant jest regułą rozstrzygania TDE/TuxonUI, nie efektem graficznym. Ruch i elewacja — własne tokeny w następnym etapie TDL (`VB-TBD-05`) |

## 5. Mapowanie wzorców na powierzchnie Tuxona

| Powierzchnia Tuxona | Główne źródło inspiracji | Własne rozwiązanie Tuxona |
|---|---|---|
| Desktop / Wallpaper | — | spokojne podłoże, warianty Light/Dark (`VB-TBD-02`) |
| Panel / Taskbar | konwencja Windows (UX), spójność materiału pearOS | dolny pasek, trzy strefy, Soft Glass z Opaque |
| Launcher / Start | launcher pearOS (dominujące wyszukiwanie), konwencja Start (UX) | wyszukiwanie + siatka, otwierany z panelu |
| Overview | — (konwencja przeglądu okien) | Opaque, miniatury na inset, pasek obszarów roboczych |
| Quick Settings | Control Center pearOS, szybkie ustawienia Fluent | kafle + suwaki + inset w miejscu, stan potwierdzony przez backend |
| Notifications | — (konwencja freedesktop) | karta z jasną hierarchią, pilność kształtem i kolorem |
| Audio OSD | — | jedna karta, ikona + pasek + wartość |
| Lock Screen | — | zegar + karta odblokowania, glass tylko w scenie |
| Display Settings | integracja aplikacji WildOS | wzorzec okna ustawień, wspólne tokeny i styl QQC2 |

## 6. Kwestie otwarte

| ID | Kwestia | Dlaczego wymaga osobnej decyzji |
|---|---|---|
| `VB-TBD-13` | weryfikacja szczegółów referencji pearOS i WildOS na podstawie oficjalnych materiałów projektów | dostępne publicznie opisy są częściowo samoopisem i wtórnymi recenzjami; Project Owner decyduje, które cechy są wiążącymi wzorcami |
| `VB-TBD-03` | styl ikon | wpływa na to, czym Tuxon odróżni się od referencji |

Wspólna lista kwestii otwartych: [VISUAL-BASELINE.md §9](VISUAL-BASELINE.md#9-kwestie-otwarte).
