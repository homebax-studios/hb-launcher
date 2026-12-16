# HB Launcher – poznámky k vydání

## 1.0.0 – 2026-12-10

První veřejné vydání HB Launcheru a distribučního systému HB Launcher System.

### Přidáno

- Kompletní Godot 4.8+ addon `sdh-hb-launcher` (core, UI, modely, utility,
  vlastní SVG ikony, ukázkový projekt).
- Katalog her načítaný z GitHub raw HTTPS (`catalog.json`, `game.json`,
  `news.json`, `launcher.json`) s cache, stale fallbackem a lokálním režimem
  pro vývoj (`data_source: "local"`).
- Download manager: asynchronní HTTPS GET, progress, pauza, pokračování přes
  HTTP Range, obnovení po restartu, kontrola volného místa, SHA-256, bezpečné
  rozbalování ZIP (ochrana proti path traversal), atomická instalace a úklid
  neúspěšných pokusů.
- Update systém: porovnání semver verzí, celé balíčky i rozdílové aktualizace
  podle manifestu souborů, záloha a rollback, kontrola minimální verze.
- HB SDK: `HBSdk.initialize()`, `is_authorized()`, `get_game_id()`,
  `get_game_version()`, `get_launcher_version()`, `shutdown()` a ověřování
  krátkodobých digitálně podepsaných Launch Ticketů (RSA-2048 / SHA-256).
- Vlastní aktualizace launcheru podle `launcher.json` s ověřením SHA-256
  a bezpečným předáním spuštění (pouze exportované buildy).
- Dvojjazyčné rozhraní (čeština / angličtina), tmavý design podle jednotného
  vizuálního stylu Homebax Studios.
- Distribuční repozitář `system-github` se schématy JSON, dokumentací,
  ukázkovými hrami a workflow pro vydávání launch ticketů.

### Známá omezení

- Ověřování launch ticketů je v čistém GDScriptu odrazovací bariéra, nikoli
  absolutní ochrana proti uživateli s plnou kontrolou nad zařízením. Připraveno
  je rozhraní pro volitelný nativní verifikátor (Rust GDExtension).
- Některé ukázkové hry v katalogu nemají publikovaný balíček (záměrně
  demonstrují stav `MISSING_DOWNLOAD_URL`, `testing`, `deprecated`, `draft`).
