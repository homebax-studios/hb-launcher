# Publikace hry – GAME_PUBLISHING

Tento průvodce popisuje, jak připravit a publikovat hru v HB Launcheru bez
jakýchkoli změn ve zdrojovém kódu addonu. Všechny změny se dějí v repozitáři
`system-github` (nebo ve vašem vlastním repozitáři nakonfigurovaném v
`github-config.json` / Nastavení launcheru).

## 1. Struktura hry v repozitáři

Pro každou hru vytvořte složku `games/<slug>/` (slug je krátký název složky,
např. `example-game`):

```text
games/example-game/
├── game.json          # povinná závazná metadata (viz JSON_REFERENCE.md)
├── README.md          # dlouhý popis (content.long_description_url)
├── CHANGELOG.md       # historie změn (versions.changelog_url)
├── REQUIREMENTS.md    # požadavky na hardware a OS
├── LICENSE.md         # licence hry a třetích stran
├── media/
│   ├── cover.png      # 480 × 640
│   ├── banner.png     # 1280 × 480
│   ├── icon.png       # 256 × 256
│   ├── screenshot-1.png …
│   └── README.md
├── update-manifest.json # volitelné – aktualizace jen změněných souborů
└── dist/
    └── example-game-1.0.0.zip   # publikovaný balíček
```

Názvy souborů dokumentace jsou doporučené; `game.json` na ně odkazuje
relativními cestami. Relativní cesty se řeší vůči adresáři `game.json`.

## 2. Příprava balíčku

1. Připravte obsah hry do samostatné složky: spustitelný soubor (`.exe`,
   `.sh` nebo `.bat`), datové soubory a vše potřebné ke spuštění.
2. Hry vyžadující Launch Ticket musí obsahovat `hb_sdk.gd` (například ve
   složce `addons/sdh-hb-launcher/core/`) a při startu zavolat
   `HBSdk.initialize()`. Ukázku najdete v
   `godot/examples/example_game_project/main.gd`.
3. Zabalte obsah do **ZIP** archivu. Archiv nesmí obsahovat absolutní cesty,
   `..` ani symbolické odkazy – launcher takové položky odmítne.
   Doporučené jméno: `<slug>-<verze>.zip`.
4. Vypočítejte velikost a SHA-256:

   ```sh
   stat -c %s example-game-1.0.0.zip          # Linux
   sha256sum example-game-1.0.0.zip
   ```

   Alternativně použijte nástroj `godot/tests/tools/build_example_package.gd`,
   který balíček sestaví a vypíše `size` i `sha256`:

   ```sh
   godot --headless --path godot --script res://tests/tools/build_example_package.gd
   ```

5. Balíček nahrajte do repozitáře (např. `games/<slug>/dist/`) a v
   `game.json` vyplňte `distribution.download_url` jako **absolutní HTTPS**
   URL (typicky raw URL na GitHubu), `download_size`, `checksum_sha256`,
   `archive_format: "zip"` a `installed_size`.

## 3. Klíčová pravidla publikace

| Stav | Význam v launcheru |
| --- | --- |
| `draft` | Vždy skrytá (i při `visible: true`). Nelze ji nainstalovat. |
| `testing` | Viditelná jen při zapnutém testovacím režimu (Nastavení → Testovací režim). Instalace je blokována (`GAME_UNAVAILABLE`). |
| `released` | Běžně dostupná. Instalovatelná, jen pokud má platnou HTTPS `download_url`, SHA-256, velikost, formát `zip` a `executable`. |
| `deprecated` | Zastaralá: zůstává viditelná včetně dokumentace, ale obvykle bez balíčku (nedoporučuje se k instalaci). |
| `unavailable` | Nedostupná: zobrazená, ale neinstalovatelná. |

Doplňková pravidla, která launcher vynucuje:

- Bez platné HTTPS `download_url` (nebo s prázdnou) hra **nesmí být
  instalovatelná** – tlačítko instalace je nedostupné a důvod se zobrazí
  uživateli (`MISSING_DOWNLOAD_URL`).
- Při vyplněném `download_url` je povinný platný `checksum_sha256` (64 hex),
  `download_size > 0` a `archive_format: "zip"`. Jinak jde o tvrdou chybu
  metadat (`INVALID_METADATA` / `UNSUPPORTED_ARCHIVE`) a detail hry se
  nenačte.
- `release_date` musí být ve formátu `RRRR-MM-DD`.
- `versions.current` nesmí být novější než `version`.
- `released` hra s balíčkem musí mít `executable` (alespoň na jedné platformě).
- Relativní cesty v `content`, `versions`, `license` nesmí obsahovat `..`.
- Externí URL musí být HTTPS.
- `id` v `game.json` se musí shodovat s `id` v `catalog.json`.

## 4. Publikace v katalogu

Do `catalog.json` přidejte položku:

```json
{
  "id": "hb-0001",
  "name": "Example Game",
  "version": "1.0.0",
  "developer": "Homebax Studios",
  "short_description": "Krátký popis.",
  "genres": ["Ukázková hra"],
  "tags": ["demo"],
  "platforms": ["windows", "linux"],
  "cover_url": "games/example-game/media/cover.png",
  "banner_url": "games/example-game/media/banner.png",
  "metadata_url": "games/example-game/game.json",
  "release_date": "2026-12-10",
  "updated_at": "2026-12-10T09:00:00Z",
  "status": "released",
  "visible": true,
  "featured": true
}
```

Zvýšte `catalog_version` a `updated_at`. Pokud přidáváte novinku, doplňte
položku do `news.json`.

### Ověření metadat před publikací

- Zkontrolujte, že `game.json` odpovídá schématu `schemas/game.schema.json`.
- Spusťte testy addonu (viz hlavní README), které validují všechny položky
  `system-github` včetně shody `id`, SHA-256 a velikosti balíčku:

  ```sh
  godot --headless --path godot --script res://tests/run_tests.gd
  ```

- Pozor na běžné chyby: `download_size` v bajtech (ne v KB), SHA-256 malými
  písmeny, `metadata_url` relativní ke katalogu (tedy `games/<slug>/game.json`).

## 5. Vydání aktualizace hry

1. Zvyšte `version` v `game.json` i v položce katalogu (`catalog.json`) a
   aktualizujte `updated_at`.
2. Aktualizujte `versions.current` a `versions.minimum_supported`.
3. Nahrajte nový balíček a aktualizujte `download_url`, `download_size`,
   `checksum_sha256` a `installed_size`.
4. Doplňte záznam do `CHANGELOG.md`.
5. Volitelně publikujte **update manifest** pro rozdílovou aktualizaci – viz
   následující kapitola.

### Rozdílová aktualizace (jen změněné soubory)

Vytvořte `update-manifest.json` (schéma `schemas/manifest.schema.json`) se
stejnou verzí, jakou má `game.json`:

```json
{
  "schema_version": 1,
  "game_id": "hb-0001",
  "version": "1.1.0",
  "generated_at": "2027-01-15T10:00:00Z",
  "base_url": "dist/example-game-1.1.0/",
  "files": [
    { "path": "ExampleGame.bat", "size": 529, "sha256": "…64 hex…", "url": "ExampleGame.bat" },
    { "path": "main.gd", "size": 2400, "sha256": "…64 hex…", "url": "files/main.gd" }
  ]
}
```

V `game.json` nastavte `versions.update_manifest_url` na
`update-manifest.json`. Pravidla:

- Manifest musí mít stejné `game_id` a `version` jako `game.json`, jinak
  launcher použije celý archiv.
- Cesty `path` jsou relativní k instalačnímu adresáři, s `/`, bez `..`.
- Soubory se stejným `sha256` na stejném `path` se nestahují.
- Každý stažený soubor se ověří SHA-256 a velikostí; před zápisem se stávající
  soubory zazálohují. Při chybě se všechno vrátí do původního stavu (rollback).
- Pokud je nainstalovaná verze starší než `versions.minimum_supported`, launcher
  rozdílovou aktualizaci nepoužije a stáhne celý archiv.

## 6. Launch tickety pro hry vyžadující autorizaci

Hry s `security.online_authorization_required: true` (nebo `sdk_required`)
potřebují před spuštěním podepsaný Launch Ticket. Ten automaticky vydává
GitHub Action `.github/workflows/tickets.yml` do složky `tickets/<game_id>.ticket`
každých 10 minut.

- Pro publikaci ticketu stačí mít v repozitáři nastavený tajný klíč
  `HB_TICKET_PRIVATE_KEY` (viz `GITHUB_SETUP.md`).
- Workflow vydává tickety jen hrám se stavem `released`/`testing`, které mají
  vyplněné `distribution.download_url`.
- Místní vývoj: debug build launcheru umí v Nastavení zapnout „Vývojová
  autorita ticketů“ – tu použijte pouze pro vývoj a testování, nikdy pro
  produkci.

## 7. Checklist před vydáním

- [ ] `game.json` odpovídá schématu, `id` shodné s katalogem.
- [ ] `download_url` je HTTPS, `checksum_sha256` a `download_size` odpovídají
      skutečnému zipu.
- [ ] ZIP neobsahuje `..`, absolutní cesty ani symbolické odkazy.
- [ ] Existuje `executable` pro každou nabízenou platformu.
- [ ] Hra otestovaná nainstalovat a spustit z launcheru (ideálně včetně
      aktualizace z předchozí verze).
- [ ] Dokumentace (`README.md`, `CHANGELOG.md`, `REQUIREMENTS.md`,
      `LICENSE.md`) je aktuální.
- [ ] Katalog, novinky a média jsou aktualizované.
- [ ] Testy addonu prošly.
