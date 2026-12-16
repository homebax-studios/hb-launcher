# HB Launcher System

Distribuční repozitář pro **HB Launcher** od Homebax Studios. Nahrajte jeho
obsah do veřejného GitHub repozitáře a launcher z něj bude přes HTTPS číst
katalog her, metadata, novinky, aktualizace launcheru a launch tickety – bez
jakéhokoli serveru a zdarma, 24/7.

## Struktura

```text
system-github/
├── github-config.json        # výchozí konfigurace repozitáře a sítě
├── catalog.json              # veřejný přehled her
├── launcher.json             # samoaktualizace launcheru
├── news.json                 # novinky na stránce Domů
├── games/<hra>/
│   ├── game.json             # závazná metadata hry (identita, obsah, distribuce, …)
│   ├── README.md             # dlouhý popis hry
│   ├── CHANGELOG.md          # historie změn
│   ├── REQUIREMENTS.md       # požadavky na hardware a OS
│   ├── LICENSE.md            # licence hry a třetích stran
│   ├── media/                # obálka, banner, ikona, screenshoty
│   └── dist/                 # publikované ZIP balíčky
├── schemas/                  # JSON schémata (catalog, game, launcher, manifest)
├── docs/                     # česká dokumentace
├── tickets/                  # vydané launch tickety (generuje CI)
├── keys/                     # informace o veřejných klíčích a rotaci
├── scripts/issue_tickets.sh  # skript pro podepisování ticketů
└── .github/workflows/
    └── tickets.yml           # plánované vydávání launch ticketů
```

## Publikované hry

| ID | Název | Verze | Stav | Balíček |
| --- | --- | --- | --- | --- |
| `hb-0001` | Example Game | 1.0.0 | `released` | `games/example-game/dist/example-game-1.0.0.zip` |
| `hb-0009` | Beneath The Horizon | 0.1.5 | `released` | nepublikován (jen metadata) |
| `hb-0012` | Hollow Signal | 0.4.0 | `testing` | nepublikován (viditelná jen v testovacím režimu) |
| `hb-0016` | Static Orchard | 1.2.0 | `deprecated` | nepublikován (archiv) |
| `hb-0021` | Paper Lanterns | 0.1.0 | `draft` | nepublikován (skrytá) |

Ukázkové hry demonstrují všechny stavy publikace a pravidla launcheru:

- **Example Game** je plně funkční ukázka: ZIP s ukázkovou hrou, HB SDK,
  podepsaný launch ticket, ověření SHA-256, instalace i spuštění.
- Ostatní hry ukazují, že hra bez platné HTTPS `download_url` není
  instalovatelná, že `testing` hra je viditelná jen v testovacím režimu,
  `deprecated` zůstává viditelná jako zastaralá a `draft` je vždy skrytá.

## Dokumentace

- [`docs/GITHUB_SETUP.md`](docs/GITHUB_SETUP.md) – vytvoření repozitáře,
  propojení s launcherem, tajný klíč pro tickety, řešení potíží.
- [`docs/GAME_PUBLISHING.md`](docs/GAME_PUBLISHING.md) – balení a publikace
  hry, pravidla stavů, aktualizace, checklist.
- [`docs/JSON_REFERENCE.md`](docs/JSON_REFERENCE.md) – každé pole všech JSON
  souborů, typy, povinnost, příklady.
- [`docs/SECURITY.md`](docs/SECURITY.md) – bezpečnostní model, launch tickety,
  klíče, omezení klientské ochrany.
- [`docs/RELEASE_NOTES.md`](docs/RELEASE_NOTES.md) – poznámky k vydání.

Schémata ve složce [`schemas/`](schemas/) lze použít pro validaci v editorech
(VS Code s JSON Schema) i v CI.

## Rychlý start

1. Obsah této složky nahrajte do veřejného GitHub repozitáře (viz
   `docs/GITHUB_SETUP.md`).
2. V launcheru v Nastavení → Repozitář zadejte vlastníka, název a větev.
3. Pro produkční launch tickety nastavte tajný klíč `HB_TICKET_PRIVATE_KEY`
   (viz `docs/GITHUB_SETUP.md`) a spusťte workflow „Issue launch tickets“.
4. Pro vývoj bez GitHubu přepněte launcher na Zdroj dat = `local` a ukažte na
   tuto složku.

## Generování médií a balíčků

Média všech ukázkových her jsou procedurálně generovaná (žádné assety třetích
stran):

```sh
godot --headless --path ../godot --script res://tests/tools/generate_media.gd
```

Balíček ukázkové hry (ZIP s SHA-256):

```sh
godot --headless --path ../godot --script res://tests/tools/build_example_package.gd
```

Po přebudování balíčku aktualizujte `download_size` a `checksum_sha256` v
`games/example-game/game.json` podle výpisu nástroje.
