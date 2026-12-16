# JSON Reference – HB Launcher System

Tento dokument popisuje každý JSON soubor distribučního repozitáře
`system-github`: jeho pole, typy, povinnost a význam. Strojově čitelná
schémata jsou ve složce [`schemas/`](../schemas/):

| Soubor | Schéma |
| --- | --- |
| `catalog.json` | `schemas/catalog.schema.json` |
| `games/<hra>/game.json` | `schemas/game.schema.json` |
| `launcher.json` | `schemas/launcher.schema.json` |
| update/install manifest | `schemas/manifest.schema.json` |
| `news.json` | bez samostatného schématu (popis níže) |
| `github-config.json` | bez samostatného schématu (popis níže) |

Konvence:

- Všechny textové soubory jsou UTF-8 bez BOM.
- Časové značky jsou ISO 8601 (`2026-12-10T09:00:00Z`), doporučeno v UTC.
- Verze používají sémantické číslování `MAJOR.MINOR.PATCH` (volitelně
  `-prerelease` / `+build`).
- Relativní cesty používají dopředná lomítka (`/`) a nikdy nesmí obsahovat
  `..`. Řeší se vždy vůči adresáři souboru, ve kterém jsou uvedené (výjimka:
  cesty v `catalog.json` jsou relativní vůči adresáři katalogu).
- Externí URL musí používat HTTPS; výjimkou je pouze `allow_loopback_http`
  v konfiguraci sítě pro lokální vývoj a testy.

---

## 1. `catalog.json`

Veřejný přehled všech her. Launcher ho načítá z endpointu `catalog`
(výchozí `catalog.json` v kořeni repozitáře).

### Kořenové pole

| Pole | Typ | Povinné | Popis |
| --- | --- | --- | --- |
| `schema_version` | integer | ano | Musí být `1`. Jiná hodnota → chyba `UNSUPPORTED_SCHEMA`. |
| `catalog_version` | string (semver) | ano | Verze dokumentu katalogu. |
| `updated_at` | string (ISO 8601) | ano | Poslední změna katalogu. |
| `games` | array objektů | ano | Položky katalogu. Bez pole `games` → `INVALID_METADATA`. |

### Položka `games[]`

| Pole | Typ | Povinné | Popis |
| --- | --- | --- | --- |
| `id` | string | ano | ID hry: `^[a-z0-9][a-z0-9-]*$`, max. 64 znaků, nesmí končit `-`. Musí být v katalogu unikátní a shodovat se s `id` v `game.json`. |
| `name` | string | ano | Zobrazovaný název. |
| `version` | string (semver) | ano | Aktuální publikovaná verze (musí být platná semver). |
| `developer` | string | ano | Vývojář / studio. |
| `status` | string (enum) | ano | `draft`, `testing`, `released`, `deprecated`, `unavailable`. |
| `metadata_url` | string | ano | Cesta k `game.json` relativní k adresáři katalogu, nebo absolutní HTTPS URL. Nesmí obsahovat `..` ani ne-HTTPS schéma. |
| `short_description` | string | ne | Krátký popis na kartách a pro vyhledávání. |
| `genres` | array stringů | ne | Žánry pro filtr. |
| `tags` | array stringů | ne | Tagy pro vyhledávání. |
| `platforms` | array stringů | ne | Platformy (`windows`, `linux`) pro přehled; závazné je `game.json`. |
| `cover_url` | string | ne | Relativní cesta k adresáři katalogu, nebo HTTPS URL. |
| `banner_url` | string | ne | Relativní cesta k adresáři katalogu, nebo HTTPS URL. |
| `details_url` | string | ne | Odkaz na dokumentaci hry (relativní nebo HTTPS). |
| `release_date` | string `RRRR-MM-DD` | ne | Datum vydání. |
| `updated_at` | string (ISO 8601) | ne | Poslední aktualizace (řazení „nedávno aktualizované“). |
| `visible` | boolean | ne (výchozí `true`) | `false` položku vždy skryje. |
| `featured` | boolean | ne (výchozí `false`) | Zvýraznění na stránce Domů. |

Chování viditelnosti (`HBGameData.is_visible`):

| `status` | `visible: true` | `visible: false` |
| --- | --- | --- |
| `draft` | skrytá vždy | skrytá |
| `testing` | viditelná jen v testovacím režimu | skrytá |
| `released` | viditelná | skrytá |
| `deprecated` | viditelná (zastaralá, obvykle neinstalovatelná) | skrytá |
| `unavailable` | viditelná jako nedostupná | skrytá |

Neplatná položka katalogu se přeskočí, zaloguje (`catalog_entry_invalid`) a
zbytek katalogu se načte. Duplicitní `id` se přeskočí (`catalog_entry_duplicate`).

### Příklad

```json
{
  "schema_version": 1,
  "catalog_version": "1.0.0",
  "updated_at": "2026-12-10T09:00:00Z",
  "games": [
    {
      "id": "hb-0001",
      "name": "Example Game",
      "version": "1.0.0",
      "developer": "Homebax Studios",
      "short_description": "Referenční hra Homebax Studios s ověřením Launch Ticketu přes HB SDK.",
      "genres": ["Ukázková hra", "Vývojářské nástroje"],
      "tags": ["hb-sdk", "godot", "demo"],
      "platforms": ["windows", "linux"],
      "cover_url": "games/example-game/media/cover.png",
      "banner_url": "games/example-game/media/banner.png",
      "details_url": "games/example-game/README.md",
      "metadata_url": "games/example-game/game.json",
      "release_date": "2026-12-10",
      "updated_at": "2026-12-10T09:00:00Z",
      "status": "released",
      "visible": true,
      "featured": true
    }
  ]
}
```

---

## 2. `game.json`

Závazná metadata jedné hry. Načítá se z `metadata_url` položky katalogu.
Kořenová pole `id`, `name`, `version`, `developer`, `status` jsou povinná;
`id` se musí rovnat `id` položky katalogu, jinak načtení detailu selže
(`INVALID_METADATA`).

### 2.1 Identita (kořenová pole)

| Pole | Typ | Povinné | Popis |
| --- | --- | --- | --- |
| `schema_version` | integer | ano | Musí být `1`. |
| `id` | string | ano | ID hry (`^[a-z0-9][a-z0-9-]*$`, max. 64 znaků, bez koncového `-`). |
| `name` | string | ano | Název hry. |
| `developer` | string | ano | Vývojář. |
| `publisher` | string | ne | Vydavatel (výchozí prázdné). |
| `version` | string (semver) | ano | Aktuální verze hry. |
| `release_date` | string `RRRR-MM-DD` | ne | Datum vydání; pokud je vyplněné, musí odpovídat formátu a měsíc 1–12, den 1–31. |
| `description` | string | ne | Plný popis hry na detailu. |
| `status` | string (enum) | ano | `draft` / `testing` / `released` / `deprecated` / `unavailable`. |
| `visibility` | string (enum) | ne (výchozí `public`) | `public` nebo `hidden`. |
| `featured` | boolean | ne (výchozí `false`) | Zvýraznění (kombinuje se s `featured` v katalogu přes OR). |
| `updated_at` | string (ISO 8601) | ne | Poslední aktualizace metadat. |

### 2.2 `content` – obsah a média

| Pole | Typ | Povinné | Popis |
| --- | --- | --- | --- |
| `short_description` | string | ne | Krátký popis. |
| `long_description_url` | string | ne | Markdown s dlouhým popisem (např. `README.md`), relativní nebo HTTPS. |
| `genres` | array stringů | ne | Žánry. |
| `tags` | array stringů | ne | Tagy. |
| `languages` | array stringů | ne | Kódy jazyků (ISO 639-1, např. `cs`, `en`). |
| `features` | array stringů | ne | Seznam klíčových funkcí. |
| `screenshots` | array stringů | ne | Obrázky screenshotů (relativní nebo HTTPS). |
| `trailers` | array stringů | ne | Trailery: relativní cesta nebo HTTPS URL. |
| `cover_url` | string | ne | Obálka (doporučeno 480 × 640). |
| `banner_url` | string | ne | Banner (doporučeno 1280 × 480). |
| `icon_url` | string | ne | Ikona (doporučeno 256 × 256). |

Všechny reference na obsah: relativní cesta nesmí obsahovat `..`; absolutní
URL musí začínat `https://` a nesmí obsahovat mezery. Jinak `FORBIDDEN_PROTOCOL`
nebo `INVALID_METADATA`.

### 2.3 `distribution` – výchozí balíček

| Pole | Typ | Povinné | Popis |
| --- | --- | --- | --- |
| `download_url` | string | ne (výchozí `""`) | Absolutní HTTPS URL archivu. Prázdné = balíček není publikován → hra není instalovatelná (`MISSING_DOWNLOAD_URL`). |
| `download_size` | integer | ne (výchozí `0`) | Velikost archivu v bajtech. Když je `download_url` vyplněné, musí být `> 0`. |
| `installed_size` | integer | ne (výchozí `0`) | Přibližná velikost po instalaci v bajtech. |
| `archive_format` | string | ne | `zip` (jediný podporovaný formát pro instalaci). Při vyplněném `download_url` musí být `zip`, jinak `UNSUPPORTED_ARCHIVE`. |
| `checksum_sha256` | string | ne | 64 hex znaků SHA-256 archivu (malá i velká písmena, normalizuje se na malá). Při vyplněném `download_url` je povinný a platný. |
| `download_mirrors` | array stringů | ne (výchozí `[]`) | Záložní HTTPS URL stejného archivu (řetězce nebo objekty `{"url": "..."}`). |
| `package_version` | string (semver) | ne | Verze balíčku; pokud je vyplněná, musí být platná semver. |

Pravidla při vyplněném `download_url`: URL musí být absolutní HTTPS, checksum
musí být platný SHA-256, `download_size > 0` a `archive_format` musí být `zip`.
Hra bez platné HTTPS `download_url` **nikdy nesmí být instalovatelná**.

### 2.4 `platforms` – přepisy pro platformu

Klíč objektu je ID platformy: `windows` nebo `linux` (jiné klíče jsou chyba
`UNSUPPORTED_PLATFORM`). Každá položka může přepsat distribuční pole a přidat
spouštěcí údaje:

| Pole | Typ | Povinné | Popis |
| --- | --- | --- | --- |
| `architecture` | array stringů | ne | Podporované architektury (`x86_64`, `amd64`, `x64`, `arm64`, `aarch64`). Prázdné = jakákoli architektura. |
| `minimum_os` | string | ne | Minimální verze OS (text). |
| `download_url` | string | ne | URL archivu pro platformu. Prázdné → použije se `distribution.download_url`. |
| `download_size` | integer | ne | Velikost archivu pro platformu (0 → výchozí). |
| `installed_size` | integer | ne | Velikost po instalaci (0 → výchozí). |
| `archive_format` | string | ne | `zip` (prázdné → výchozí). |
| `checksum_sha256` | string | ne | SHA-256 archivu platformy (prázdné → výchozí). |
| `download_mirrors` | array stringů | ne | Mirrory pro platformu (neprázdné přepíše výchozí). |
| `executable` | string | ne | Relativní cesta ke spustitelnému souboru v instalačním adresáři (prázdné → `launch.executable`). |
| `launch_arguments` | array stringů | ne | Argumenty předané hře při spuštění. |
| `launch_requirement` | string | ne | Volný text popisující požadavek na spuštění (čte `get_launch_requirement`). |

### 2.5 `requirements` – hardwarové požadavky

| Pole | Typ | Povinné | Popis |
| --- | --- | --- | --- |
| `minimum` | objekt | ne | Minimální požadavky. |
| `recommended` | objekt | ne | Doporučené požadavky. |

Doporučené klíče bloků (všechny nepovinné, textové): `os`, `architecture`,
`cpu`, `ram`, `gpu`, `vram`, `storage`, `graphics_api`, `notes`.

### 2.6 `versions` – verze a aktualizace

| Pole | Typ | Povinné | Popis |
| --- | --- | --- | --- |
| `current` | string (semver) | ne | Aktuální verze; nesmí být novější než kořenové `version`. |
| `minimum_supported` | string (semver) | ne | Nejstarší plně podporovaná verze. Starší instalace dostanou místo rozdílové aktualizace celý archiv. |
| `changelog_url` | string | ne | Markdown s historií změn (relativní nebo HTTPS). |
| `update_manifest_url` | string | ne | Manifest souborů (viz kapitola 5) pro aktualizace jen změněných souborů. Musí odpovídat verzi `version`. |

### 2.7 `launch` – spouštění

| Pole | Typ | Povinné | Popis |
| --- | --- | --- | --- |
| `executable` | string | ne* | Výchozí relativní cesta ke spustitelnému souboru uvnitř instalačního adresáře. *Hra `released` s publikovaným balíčkem musí mít executable alespoň na jedné platformě. |
| `launch_arguments` | array stringů | ne | Argumenty předané hře. Launch ticket se předává vždy jako `--hb-ticket=<cesta>` za oddělovačem `--`. |
| `required_hb_sdk` | boolean | ne (výchozí `false`) | Hra vyžaduje HB SDK (sloučí se do `security.sdk_required`). |
| `minimum_launcher_version` | string (semver) | ne | Minimální verze HB Launcheru; starší launcher hru nespustí (`LAUNCHER_OUTDATED`). |

### 2.8 `license` – licence

| Pole | Typ | Povinné | Popis |
| --- | --- | --- | --- |
| `license_name` | string | ne | Název licence. |
| `license_url` | string | ne | Odkaz nebo relativní cesta k textu licence (`LICENSE.md`). |
| `third_party_licenses_url` | string | ne | Text licencí třetích stran. |
| `copyright_holder` | string | ne | Držitel autorských práv. |

### 2.9 `security` – zabezpečení

| Pole | Typ | Povinné | Popis |
| --- | --- | --- | --- |
| `integrity_enabled` | boolean | ne (výchozí `true`) | Ověřovat SHA-256 balíčku a integritu instalace podle manifestu. |
| `signature_required` | boolean | ne (výchozí `false`) | Vyhrazeno pro budoucí podpis balíčků (launcher hodnotu eviduje). |
| `sdk_required` | boolean | ne (výchozí `false`) | Hra ověřuje Launch Ticket přes HB SDK. |
| `online_authorization_required` | boolean | ne (výchozí `false`) | Launcher musí před spuštěním získat podepsaný Launch Ticket. |

Pokud je `sdk_required` `true` a `online_authorization_required` `false`, vrátí
`publish_warnings()` upozornění `sdk_without_online_authorization`.

### 2.10 Chyby validace a publikace

`validate()` vrací tvrdé chyby (`code`, `field`, `message`) — metadata jsou
nepoužitelná. `publish_warnings()` vrací měkká upozornění, hra se zobrazí:

| Kód upozornění | Význam |
| --- | --- |
| `MISSING_DOWNLOAD_URL` | `released`/`deprecated` hra nemá žádnou `download_url`. |
| `missing_description` | Chybí `description` i `short_description`. |
| `missing_cover` / `missing_banner` | Chybí obrázek. |
| `missing_long_description` | Chybí `long_description_url`. |
| `missing_screenshots` | Prázdné `screenshots`. |
| `missing_executable` | Hra s balíčkem nemá executable. |
| `sdk_without_online_authorization` | `sdk_required` bez `online_authorization_required`. |

`availability_error(platform_id)` vrací `""` (instalovatelné), nebo kód:
`INVALID_METADATA`, `GAME_UNAVAILABLE` (stav `draft`/`testing`/`unavailable`),
`UNSUPPORTED_PLATFORM`, `MISSING_DOWNLOAD_URL`, `FORBIDDEN_PROTOCOL`
(non-HTTPS URL), `UNSUPPORTED_ARCHIVE`.

Kompletní příklad viz [`../games/example-game/game.json`](../games/example-game/game.json).

---

## 3. `news.json`

Novinky na stránce Domů.

| Pole | Typ | Povinné | Popis |
| --- | --- | --- | --- |
| `schema_version` | integer | ano | Musí být `1`. |
| `items` | array objektů | ano | Položky novinek. |

Položka `items[]`:

| Pole | Typ | Povinné | Popis |
| --- | --- | --- | --- |
| `id` | string | doporučeno | Unikátní ID položky. |
| `title` | string | ano | Titulek. |
| `date` | string `RRRR-MM-DD` | doporučeno | Datum zveřejnění. |
| `summary` | string | ne | Krátké shrnutí. |
| `body` | string | ne | Delší text. |
| `url` | string | ne | Odkaz (relativní k adresáři `news.json` nebo HTTPS). |
| `image` | string | ne | Obrázek (relativní nebo HTTPS). |

Relativní `url` a `image` launcher překládá vůči adresáři `news.json` (případně
na lokální složku v režimu `local`).

---

## 4. `launcher.json`

Samoaktualizace launcheru.

| Pole | Typ | Povinné | Popis |
| --- | --- | --- | --- |
| `schema_version` | integer | ano | Musí být `1`. |
| `current_version` | string (semver) | ano | Nejnovější verze launcheru. |
| `minimum_supported_version` | string (semver) | ano | Nejstarší podporovaná verze. Je-li verze launcheru nižší, zobrazí se povinné upozornění `LAUNCHER_OUTDATED`. |
| `release_notes_url` | string | ne | Relativní (k adresáři `launcher.json`) nebo HTTPS odkaz na poznámky k vydání. |
| `news_url` | string | ne | Volitelný odkaz na novinky (relativní nebo HTTPS). |
| `platforms` | objekt | ano | Klíče `windows` a `linux`. |

Položka `platforms.<platforma>`:

| Pole | Typ | Povinné | Popis |
| --- | --- | --- | --- |
| `download_url` | string | ano | HTTPS URL archivu launcheru; `""` = balíček není publikován → aktualizace se nenabídne. |
| `sha256` | string | ano | 64 hex znaků SHA-256 archivu (při vyplněném `download_url` povinné). |
| `size` | integer | ano | Velikost archivu v bajtech (`> 0` při vyplněném `download_url`). |
| `executable` | string | ano | Název spustitelného souboru uvnitř archivu (např. `HBLauncher.exe`). |
| `architecture` | array stringů | ano | Architektury pokryté balíčkem (`x86_64`, `amd64`, …). |

Balíček se stáhne jen pokud `download_url` je HTTPS, `sha256` je platný,
`size > 0`, `executable` je vyplněné a architektura odpovídá. Po stažení se
ověří SHA-256 a velikost, archiv se bezpečně rozbalí a teprve pak se předá ke
spuštění (`apply_staged_launcher_update`, pouze exportované buildy).

---

## 5. Manifest souborů (update a install manifest)

Schéma `schemas/manifest.schema.json`.

| Pole | Typ | Povinné | Popis |
| --- | --- | --- | --- |
| `schema_version` | integer | ano | `1`. |
| `game_id` | string | ano | ID hry. |
| `version` | string (semver) | ano | Verze, kterou manifest popisuje. Update manifest musí mít stejnou verzi jako `game.json`. |
| `files` | array objektů | ano | Seznam souborů. |
| `generated_at` | string (ISO 8601) | ne | Čas vygenerování. |
| `base_url` | string | ne | Základ pro relativní `url` souborů. |
| `installed_at` | string (ISO 8601) | ne | Jen install manifest (`.hb/install.json`). |
| `source_url` | string | ne | Jen install manifest: URL balíčku. |
| `package_sha256` | string | ne | Jen install manifest: SHA-256 balíčku. |
| `platform` | string | ne | Jen install manifest: platforma. |
| `executable` | string | ne | Jen install manifest: relativní cesta ke executable. |
| `integrity_enabled` | boolean | ne | Jen install manifest. |

Položka `files[]`:

| Pole | Typ | Povinné | Popis |
| --- | --- | --- | --- |
| `path` | string | ano | Relativní cesta uvnitř instalačního adresáře s `/`; bez `..`, bez absolutních cest a bez `\`. |
| `size` | integer | ano | Velikost souboru v bajtech (≥ 0). |
| `sha256` | string | ano | 64 hex znaků SHA-256 souboru. |
| `url` | string | ne | Jen update manifest: odkud soubor stáhnout (relativní k `base_url`/adresáři manifestu nebo HTTPS). |

Aktualizace podle manifestu: soubory se stejným `path` a `sha256` se
nestahují; změněné a nové se stáhnou, ověří a zapíšou; odstraněné soubory se
smažou. Před změnou se zálohují a při jakékoli chybě se provede rollback.

---

## 6. `github-config.json` a uživatelská konfigurace

`system-github/github-config.json` je výchozí distribuce, kterou addon
přikládá v `assets/config/github-config.json`. Uživatel ji může přepsat v
`user://hb_launcher/config.json` nebo v Nastavení launcheru (owner, repo,
branch) – bez zásahu do kódu.

| Pole | Typ | Popis |
| --- | --- | --- |
| `schema_version` | integer | `1`. |
| `repository.owner` / `repository.name` / `repository.branch` | string | Cílový GitHub repozitář a větev. |
| `repository.raw_base_url` | string (HTTPS) | Základ raw adres, např. `https://raw.githubusercontent.com/<owner>/<name>/<branch>`. |
| `endpoints.catalog` / `endpoints.launcher` / `endpoints.news` | string (HTTPS) | Absolutní URL dokumentů. |
| `endpoints.tickets` | string (HTTPS, končí `/`) | Adresář, ke kterému se přidává `<game_id>.ticket`. |
| `paths.games` / `paths.schemas` / `paths.tickets` | string | Relativní cesty v repozitáři. |
| `network.timeout_seconds` | integer | Timeout síťového požadavku v sekundách. |
| `network.cache_enabled` | boolean | Zapnutí metadata cache. |
| `network.cache_ttl_seconds` | integer | Doba platnosti cache. |
| `network.allow_https_only` | boolean | Vynutit HTTPS (doporučeno `true`). |
| `network.allow_loopback_http` | boolean | Povolit HTTP na `127.0.0.1`/`localhost`/`::1` pro lokální vývoj a testy. |
| `network.max_redirects` | integer | Maximum přesměrování. |
| `network.retry_count` | integer | Počet opakování při přechodné chybě. |
| `network.allowed_domains` | array stringů | Povolené domény pro stahování a metadata. |
| `network.mirrors` | array stringů | Volitelné záložní základny. |

Uživatelské `settings.json` (`user://hb_launcher/settings.json`) obsahuje
klíče: `language`, `install_directory`, `testing_mode`, `dev_ticket_mode`,
`auto_check_updates`, `auto_update_games`, `download_limit_kbps`, `data_source`
(`"github"` nebo `"local"`), `local_root`.
