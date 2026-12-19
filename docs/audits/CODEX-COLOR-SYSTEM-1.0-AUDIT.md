# CODEX Audit — Tuxon Color System 1.0

Data audytu: 2026-12-18

Zakres: niezależna weryfikacja dokumentacji, JSON i walidatora Color System 1.0. Audyt był READ-ONLY; nie zmieniono audytowanych plików ani repozytorium TDE.

## A. Executive Summary

**Werdykt końcowy: PASS WITH CONDITIONS.**

Dokumentacja opisuje spójny kierunek palety, rozdziela wartości semantyczne od komponentów i zawiera użyteczną analizę kontrastu. Wszystkie wartości kolorów w JSON są zgodne z tabelami tokenów i Adaptive Glass, a kluczowe wyniki WCAG Claude’a zostały potwierdzone niezależnym obliczeniem.

Nie jest to jednak kompletna podstawa do bezwarunkowej implementacji. Najważniejszy błąd dokumentacyjny to rozbieżność między 17 pozycjami TBD wymienionymi w dokumentacji a 9 pozycjami zapisanymi w JSON jako pending. Ponadto JSON używa kluczy zawierających kropki zamiast struktury zagnieżdżonej, co nie odwzorowuje bezpośrednio proponowanego API QML. Nieustalone pozostają także kontrakt fallbacku Adaptive Glass, mechanizm System/reduced-transparency oraz część zasad wariantów semantycznych.

Gotowość:

- dokumentacyjna: PASS WITH CONDITIONS;
- architektoniczna: PASS WITH CONDITIONS;
- do implementacji pełnego Light/Dark/System i Adaptive Glass: NOT READY.

## B. Findings

### F-01 — niespójny manifest TBD

- Ważność: HIGH.
- Lokalizacja: COLOR-SYSTEM.md:144-166; tuxon-color-tokens-1.0.json:186-191; istniejący raport dokumentacyjny.
- Status: VERIFIED.

Dokumentacja wymienia 17 identyfikatorów: TBD-A01..A02, TBD-C01..C05, TBD-G01..G06, TBD-M01..M03 i TBD-V01. JSON ma w pending tylko 9: C01..C05 oraz G01..G04. Brakuje A01, A02, G05, G06, M01, M02, M03 i V01.

Wpływ: JSON nie jest pełnym maszynowym odzwierciedleniem statusu decyzji. Obecny walidator uznaje dokumentację i JSON za spójne, ponieważ nie porównuje list TBD.

Rekomendacja: uzgodnić jeden autorytatywny manifest TBD i dodać kontrolę zgodności. Nie zmieniam w audycie wartości ani decyzji Project Ownera.

### F-02 — JSON nie odwzorowuje bezpośrednio proponowanego API

- Ważność: HIGH.
- Lokalizacja: COLOR-SYSTEM.md:75-98; tuxon-color-tokens-1.0.json:8-47, 53-88.
- Status: VERIFIED.

Dokumentacja pokazuje ścieżki takie jak TuxonTheme.colors.status.success.surface. W JSON występują jednak klucze "success.surface" i "selection.background" jako pojedyncze klucze obiektu, a nie zagnieżdżenia success → surface i selection → background. Funkcja flatten() w validate_color_tokens.py:35-42 utrzymuje te kropki jako część nazwy.

Wpływ: bez jawnej reguły normalizacji generator QML może utworzyć inną strukturę niż deklarowany kontrakt albo wejść w konflikt z tokenem bazowym status.success.

Rekomendacja: przed implementacją ustalić, czy kropka jest konwencją nazwy tokenu, czy separatorem ścieżki. Walidator powinien sprawdzać tę regułę oraz kolizje między tokenem bazowym i wariantem potomnym.

### F-03 — fallback Adaptive Glass nie ma zamkniętego kontraktu

- Ważność: HIGH.
- Lokalizacja: ADAPTIVE-GLASS.md:50-89; COLOR-SYSTEM.md:156-160.
- Status: VERIFIED.

Dokumentacja poprawnie rozróżnia opaque fallback, tint bez blur i pełny glass. Wybór fallbacku, sygnał reduced transparency i mechanizm wykonania blur są jednak oznaczone jako TBD-G01, TBD-G05 i TBD-G06.

Wpływ: nie można jeszcze zagwarantować czytelności na dowolnym podłożu ani równoważności zachowania przy braku blur, reduced transparency i niedostępnych efektach compositora.

Rekomendacja: zamknąć minimalny kontrakt fallbacku oraz testy na jasnym, ciemnym i zmiennym podłożu. Interfejs TuxonUI powinien przyjmować capability/sygnał efektów, bez zależności od Wayfire IPC.

### F-04 — macierz kontrastu nie zastępuje walidacji komponentów

- Ważność: MEDIUM.
- Lokalizacja: COLOR-ACCESSIBILITY.md:4-26, 35-214.
- Status: VERIFIED.

Dokument poprawnie zaznacza, że macierz tokenów nie jest walidacją gotowych komponentów. Ocena focus wymaga również geometrii, grubości, offsetu, kontrastu względem obu stanów i sprawdzenia, czy focus nie jest zasłonięty. Analogicznie niski kontrast hover/selected nie jest automatycznie naruszeniem, lecz selected nie może być komunikowany wyłącznie kolorem.

Rekomendacja: zachować macierz jako test tokenów i dodać scenariusze komponentowe przed zatwierdzeniem stylu QQC2.

### F-05 — zakres walidatora jest węższy niż zakres dokumentacji

- Ważność: MEDIUM.
- Lokalizacja: validate_color_tokens.py:35-137, 140-246.
- Status: VERIFIED.

Walidator poprawnie parsuje JSON, tabele tokenów i tabelę glass oraz zwraca kod 0/1 dla wykrytych rozbieżności. Nie sprawdza kompletności wymaganych grup i tokenów, zgodności pending z dokumentacją, struktury ścieżek API, wszystkich HEX-ów w prose ani zakresu par kontrastu względem deklarowanej macierzy. Błędy odczytu JSON/pliku kończą się tracebackiem zamiast kontrolowanym komunikatem.

Rekomendacja: rozszerzyć walidator po zatwierdzeniu schematu danych. Minimalnie powinien rozróżniać błąd schematu, niespójność mirroru, niespójność TBD i błąd obliczeń.

### F-06 — System nie ma kompletnego kontraktu źródła

- Ważność: MEDIUM.
- Lokalizacja: COLOR-SYSTEM.md:125-142; TBD-M01..M03.
- Status: VERIFIED.

Light, Dark i System są przyjętymi trybami, a dokumentacja wymaga zmiany bez restartu i równoważności funkcjonalnej. Nie ustalono jednak źródła sygnału systemowego, zachowania przy braku sygnału ani trwałości preferencji. Asymetryczne zestawy akcentów Light/Dark wymagają też decyzji, czy brak wariantu oznacza zakaz użycia, alias, czy osobny token.

Rekomendacja: nie blokować analizy tokenów, ale zamknąć TBD-M01..M03 przed implementacją automatycznego trybu System.

### F-07 — pole statusu JSON nie rozróżnia poziomów zatwierdzenia

- Ważność: LOW.
- Lokalizacja: COLOR-SYSTEM.md:5; pole status w JSON; ADAPTIVE-GLASS.md:1-3.
- Status: INTERPRETATION.

Paleta i reguły są opisane jako zatwierdzone, ale Adaptive Glass ma status wstępnie zatwierdzony, a wiele decyzji pozostaje TBD. Jedno pole status: approved może być odczytane jako zatwierdzenie kompletnego kontraktu.

Rekomendacja: w przyszłym schemacie rozdzielić status palety, tokenów, glass i decyzji implementacyjnych.

## C. Palette Integrity

Wynik: **PASS — brak wykrytej rozbieżności wartości tokenów względem zatwierdzonych tabel.**

Sprawdzono wartości Light/Dark w JSON oraz tabele COLOR-TOKENS.md i ADAPTIVE-GLASS.md. python3 -m json.tool zakończył się poprawnie. Walidator zwrócił:

    JSON tokens: light=40 dark=39
    CONSISTENCY: PASS (COLOR-TOKENS.md + ADAPTIVE-GLASS.md == JSON)

Potwierdzone szczególnie:

- Dark accent.foreground = #0F1B2C;
- Light accent.primary = #2676D2, accent.hover = #2F86D8, accent.pressed = #1F68BD;
- Dark accent.primary = #3698E6, accent.hover = #49A8F0, accent.pressed = #2676D2;
- Adaptive Glass: Light surface #D1FFFFFF, border #A6FFFFFF; Dark surface #D1182A40, border #1FFFFFFF;
- struktura grup i liczba tokenów są zgodne między tabelami a JSON.

Nie znaleziono nieopisanego dodatkowego koloru w tokenach. W prose występują również kolory obliczone/analityczne, m.in. #D1D1D1, #FDFEFE, #000000 i #FFFFFF; nie są przedstawione jako nowe tokeny.

Ograniczenie: walidator dowodzi zgodności JSON z dwoma plikami tabelarycznymi, ale nie dowodzi zgodności z ewentualnym zewnętrznym zestawieniem Project Ownera.

## D. WCAG Verification

Wykonano niezależne obliczenia bez użycia kodu audytowanego: konwersja sRGB do luminancji względnej według progu 0.04045, następnie (Lmax + 0.05) / (Lmin + 0.05). Dla glass zastosowano source-over na kanałach 8-bitowych, zgodnie z założeniem ADAPTIVE-GLASS.md:60-65. Klasyfikację wykonano na wartościach niezaokrąglonych.

| Zestawienie | Niezależnie | Dokumentacja | Ocena |
|---|---:|---:|---|
| Light text.tertiary / background.primary | 4.2554 | 4.26 | zgodne, FAIL dla zwykłego tekstu |
| Light accent.foreground / accent.bright | 3.0924 | 3.09 | zgodne; FAIL 4.5:1, PASS 3:1 |
| Light focus / state.selection.background | 3.7642 | 3.76 | zgodne obliczeniowo; wymaga testu komponentowego |
| Light border.strong / surface.raised | 1.7232 | 1.72 | zgodne, poniżej 3:1 |
| Dark accent.foreground / accent.pressed | 3.7945 | 3.79 | zgodne; FAIL dla zwykłego tekstu |
| Dark focus / state.selection.background | 4.1698 | 4.17 | zgodne obliczeniowo; nie jest pełnym testem focus appearance |
| Dark border.strong / surface.raised | 2.5827 | 2.58 | zgodne, poniżej 3:1 |
| Light glass na czerni: tertiary | 2.9737 | 2.97 | zgodne, FAIL 4.5:1 |
| Light glass na bieli: tertiary | 4.5410 | 4.54 | zgodne, PASS 4.5:1 |
| Light glass na background.primary: tertiary | 4.4944 | 4.49 | zgodne, FAIL przez wartość niezaokrągloną |
| Dark glass na bieli: tertiary | 4.0670 | 4.07 | zgodne, FAIL 4.5:1 |

Claude poprawnie rozróżnia progi 4.5:1 i 3:1 oraz nie traktuje każdego niskokontrastowego hover/selected jako automatycznego naruszenia. text.tertiary, jasny accent.bright z jasnym foregroundem, dark accent.pressed, część obramowań i glass tertiary mają rzeczywiste ograniczenia kontekstowe opisane w dokumencie.

Focus ma dobre wyniki względem wskazanych teł, ale sama relacja focus/background nie dowodzi całego wymagania dotyczącego widoczności wskaźnika. text.disabled jest prawidłowo oznaczony jako informacyjny wyjątek dla nieaktywnych kontrolek; nie może to uzasadniać użycia tego koloru dla aktywnej treści.

Rekomendacje R-01…R-09 wynikają z obliczeń i nie zmieniają zatwierdzonej palety.

## E. Adaptive Glass

Ocena: **PASS WITH CONDITIONS**.

Dokumentacja prawidłowo rozróżnia notację Qt/QColor/QML #AARRGGBB i CSS #RRGGBBAA. Wartości #D1FFFFFF, #D1182A40, #A6FFFFFF i #1FFFFFFF mają alfa na początku i są zgodne z opisem. Rozdzielono tint, opacity i blur oraz opisano trzy stany: opaque fallback, tint bez blur i pełny glass.

Obliczenia source-over i analityczne granice na czerni/bieli są spójne z przyjętym modelem. Nie są jednak dowodem zachowania w każdym rendererze Qt ani na każdym podłożu. Dokumentacja słusznie nie zakłada wymogu blur dla czytelności, ale nie zamyka jeszcze fallbacku, sygnału reduced transparency i wykonawcy blur.

TuxonUI powinno otrzymywać stan/capability efektów jako neutralny kontrakt Qt/QML. Dokumentacja nie może wymagać bezpośredniej zależności od Wayfire IPC, KDE ani backendu TDE.

## F. Architecture and API

Podział Palette primitives → Semantic tokens → Resolved Theme → Components jest logiczny i zgodny z zasadą, że komponenty używają tokenów semantycznych. Dobrze udokumentowano, że bez osobnego rampu część wartości HEX pełni tymczasowo rolę prymitywów.

Najważniejszy problem dotyczy serializacji: klucze z kropkami w JSON są jednocześnie nazwą wariantu i potencjalnym separatorem ścieżki. Przed generowaniem API należy ustalić mapowanie dla status.success i status.success.surface, state.selection.background, brakujących wariantów akcentu oraz dostępu TuxonTheme.colors bez ujawniania prymitywów komponentom.

JSON nadaje się jako źródło danych, ale obecny kształt nie jest jeszcze bezspornym kontraktem runtime QML. Dynamiczne przełączanie może być obsługiwane przez resolved theme, lecz źródło System i trwałość preferencji pozostają TBD.

## G. TBD Assessment

### BLOCKER dla pełnej implementacji Foundation

- F-01 / synchronizacja TBD — naprawić rozjazd dokumentacja ↔ JSON.
- TBD-A01 — ustalić regułę nazw i wariantów ścieżek przed generowaniem API QML.
- TBD-G01 — ustalić obowiązkowy fallback.
- TBD-M01 — ustalić źródło i priorytet trybu System.

### REQUIRED BEFORE IMPLEMENTATION konkretnego elementu

- TBD-A02 — przed formalizacją pełnego modelu prymitywów.
- TBD-C01..C05 — przed użyciem odpowiednich asymetrycznych wariantów, inverse surface i opacity.
- TBD-G05 — przed obsługą reduced transparency.
- TBD-G06 — przed pełnym blur/glass.
- TBD-M02..M03 — przed deklarowaniem kompletnego fallbacku System i trwałości preferencji.
- TBD-V01 — przed końcową akceptacją wizualną i accessibility w runtime.

### DEFERRED

- TBD-G02..G04 — jeżeli pierwsza implementacja nie udostępnia dodatkowych highlight/scrim/intensity jako publicznych wariantów.
- TBD-A02 może pozostać odroczone w pierwszym etapie, pod warunkiem jawnego utrzymania ograniczenia.

Żadna z tych pozycji nie uzasadnia samodzielnej zmiany zatwierdzonej palety.

## H. M54 Readiness

Minimalne warunki przed implementacją kontraktu Color System:

1. zsynchronizować pełną listę TBD w JSON i dokumentacji;
2. ustalić, czy kropki w JSON są nazwą literalną, czy ścieżką zagnieżdżenia;
3. zatwierdzić fallback Adaptive Glass i neutralny capability contract dla blur/reduced transparency;
4. określić źródło trybu System oraz zachowanie przy braku sygnału;
5. zachować niezależne testy kontrastu jako test tokenów i zaplanować testy komponentowe;
6. rozszerzyć walidator o schemat, manifest TBD i kontrolowane błędy wejścia.

Po spełnieniu punktów 1–4 dokumentacja będzie wystarczającą podstawą do implementacji foundation bez zmiany zatwierdzonych kolorów. Do tego czasu bezpieczna jest dalsza praca audytowa i kontraktowa, ale nie pełna implementacja System/Glass.

## I. Final Verdict

**PASS WITH CONDITIONS**

Paleta, wartości HEX, notacja glass i podstawowe obliczenia WCAG są wiarygodne i odtwarzalne. Dokumentacja nie spełnia jeszcze kryterium kompletnego, jednoznacznego kontraktu implementacyjnego z powodu rozbieżności TBD, niejednoznacznego mapowania JSON→QML oraz niezamkniętych decyzji fallback/System/blur. Rekomenduję wstrzymanie implementacji pełnego Color System 1.0 do czasu spełnienia warunków z sekcji H.

Audyt nie modyfikował żadnego z audytowanych plików ani repozytorium TDE.
