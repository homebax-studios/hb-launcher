# Nastavení GitHubu – GITHUB_SETUP

HB Launcher používá jako distribuční kanál **veřejný GitHub repozitář** a jeho
raw HTTPS obsah. Není potřeba žádný server, databáze ani placené API – vše je
zdarma a dostupné 24/7. Tento návod popisuje vytvoření repozitáře, propojení
s launcherem, nastavení tajných klíčů a změnu repozitáře bez zásahu do kódu.

## 1. Vytvoření repozitáře

1. Na GitHubu vytvořte **veřejný** repozitář (doporučené jméno
   `HB-Launcher-System`; výchozí konfigurace počítá s organizací
   `HOMEbax-Studios` a větví `main`).
2. Do repozitáře nahrajte obsah složky `system-github/` (včetně skryté složky
   `.github/workflows/`):

   ```sh
   cd system-github
   git init -b main
   git add .
   git commit -m "Initial HB Launcher System distribution"
   git remote add origin https://github.com/<owner>/<repo>.git
   git push -u origin main
   ```

3. Po nahrání ověřte, že raw adresy fungují:

   ```text
   https://raw.githubusercontent.com/<owner>/<repo>/main/catalog.json
   https://raw.githubusercontent.com/<owner>/<repo>/main/games/example-game/game.json
   ```

   GitHub raw obsah může být několik minut cachovaný (CDN); po úpravě souboru
   se změna může projevit až za ~5 minut. Launcher má proto vlastní cache s
   TTL (výchozí 15 minut) a tlačítko pro vynucené obnovení.

## 2. Propojení launcheru s repozitářem

Adresa repozitáře je **pouze v konfiguraci**, nikdy v kódu addonu:

- `system-github/github-config.json` – výchozí distribuce repozitáře;
- `godot/addons/sdh-hb-launcher/assets/config/github-config.json` – kopie,
  kterou addon přikládá jako výchozí konfiguraci;
- `user://hb_launcher/config.json` – uživatelské přepsání konfigurace
  (vytvoří se, když uživatel v Nastavení změní vlastníka / název / větev
  repozitáře);
- Nastavení launcheru → sekce **Repozitář** (vlastník, název, větev).

### Změna na jiný repozitář bez úpravy kódu

**Varianta A – v Nastavení launcheru:** otevřete Nastavení → Repozitář, zadejte
nového vlastníka, název a větev a uložte. Launcher přepočítá všechny endpointy
(`raw_base_url`, katalog, launcher.json, novinky, tickety) a uloží přepsání do
`user://hb_launcher/config.json`. Tlačítko pro obnovení výchozího repozitáře
přepsání odstraní.

**Varianta B – v souboru `github-config.json`:** pokud distribuujete vlastní
build launcheru, upravte `repository.owner`, `repository.name`,
`repository.branch`, `repository.raw_base_url` a `endpoints` v
`assets/config/github-config.json`. Nový build pak bude výchozí adresu používat
bez jakýchkoli změn ve skriptech.

**Varianta C – fork nebo vlastní repozitář:** obsah složky `system-github/`
můžete vložit do vlastního veřejného repozitáře na GitHubu (například přes
tlačítko **Fork** nebo jako nový repozitář). Podmínkou je veřejná viditelnost
(raw adresy GitHubu jsou bez přihlášení dostupné jen u veřejných repozitářů),
větev s nahranými soubory a správně vyplněné `repository` a `endpoints`
v `github-config.json` (nebo přepsání v Nastavení launcheru). Workflow
`.github/workflows/tickets.yml` funguje i ve forku – stačí v něm nastavit
vlastní tajný klíč `HB_TICKET_PRIVATE_KEY` (viz část 4).

### Alternativa: GitHub Pages

Stejné soubory lze místo raw adres publikovat přes **GitHub Pages**
(Settings → Pages → Deploy from a branch). Launcher pak stačí nasměrovat na
adresu Pages: v přepsání konfigurace (`user://hb_launcher/config.json`) nebo
v `github-config.json` nastavte `repository.raw_base_url` na adresu Pages
(např. `https://<uživatel>.github.io/<repozitář>`) a odpovídajícím způsobem
`endpoints` (`<base>/catalog.json`, `<base>/launcher.json`, `<base>/news.json`,
`<base>/tickets/`). Adresa musí používat HTTPS; domény Pages a GitHubu jsou v
`network.allowed_domains` povolené. GitHub Pages mají vlastní limity velikosti
a rychlosti publikace, proto je výchozím doporučeným hostitelem raw GitHub.

### Struktura konfigurace

```json
{
  "schema_version": 1,
  "repository": {
    "owner": "HOMEbax-Studios",
    "name": "HB-Launcher-System",
    "branch": "main",
    "raw_base_url": "https://raw.githubusercontent.com/HOMEbax-Studios/HB-Launcher-System/main"
  },
  "endpoints": {
    "catalog": "https://raw.githubusercontent.com/HOMEbax-Studios/HB-Launcher-System/main/catalog.json",
    "launcher": "https://raw.githubusercontent.com/HOMEbax-Studios/HB-Launcher-System/main/launcher.json",
    "news": "https://raw.githubusercontent.com/HOMEbax-Studios/HB-Launcher-System/main/news.json",
    "tickets": "https://raw.githubusercontent.com/HOMEbax-Studios/HB-Launcher-System/main/tickets/"
  },
  "paths": { "games": "games/", "schemas": "schemas/", "tickets": "tickets/" },
  "network": {
    "timeout_seconds": 30,
    "cache_enabled": true,
    "cache_ttl_seconds": 900,
    "allow_https_only": true,
    "allow_loopback_http": false,
    "max_redirects": 4,
    "retry_count": 2,
    "allowed_domains": [
      "raw.githubusercontent.com",
      "github.com",
      "objects.githubusercontent.com",
      "codeload.github.com"
    ],
    "mirrors": []
  }
}
```

Při změně repozitáře na jiný hostitel nezapomeňte do
`network.allowed_domains` doplnit jeho domény (launcher stahuje jen z
povolených domén).

## 3. Lokální vývoj bez GitHubu

Pro vývoj a testy lze v Nastavení přepnout **Zdroj dat** na `local` a zadat
cestu ke složce `system-github` (absolutní, nebo relativní k projektu Godotu).
Launcher pak čte soubory přímo z disku a adresy `https://raw.githubusercontent.com/<owner>/<repo>/<branch>/…`
mapuje na odpovídající soubory v této složce. Stahování balíčků funguje také
lokálně (s stejnou kontrolou SHA-256, velikosti, progressem a pauzou).

## 4. Tajný klíč pro podepisování launch ticketů

Workflow `.github/workflows/tickets.yml` potřebuje soukromý klíč, kterým
podepisuje launch tickety. **Soukromý klíč nikdy necommitujte.**

1. Vytvořte (nebo použijte existující) pár RSA-2048. Veřejná část musí
   odpovídat klíči vloženému v addonu (`hb_sdk.gd`, `TRUSTED_KEYS`, klíč
   `hb-prod-2026-01` a `assets/keys/ticket_public_key.pem`).
2. V repozitáři GitHub otevřete **Settings → Secrets and variables → Actions →
   New repository secret**.
3. Název: `HB_TICKET_PRIVATE_KEY`, hodnota: celý PEM soukromého klíče
   (`-----BEGIN PRIVATE KEY-----` … `-----END PRIVATE KEY-----`).
4. Ověřte workflow ručním spuštěním: **Actions → Issue launch tickets → Run
   workflow**.
5. Workflow vypíše `issued <game_id> <version> -> tickets/<game_id>.ticket`.
   Soubory `tickets/*.ticket` se commitnou do repozitáře a launcher je začne
   používat.

Bezpečnostní pravidla:

- Klíč je dostupný jen běhům workflow v tomto repozitáři.
- Workflow zapisuje klíč do dočasného souboru mimo checkout, po běhu ho maže.
- Přístup k repozitáři omezujte jen na důvěryhodné správce.
- Při podezření na únik klíče proveďte rotaci (viz `keys/README.md`) a tajný
  klíč v GitHubu přepište.

## 5. Oprávnění workflow

Workflow potřebuje právo zapisovat obsah (`permissions: contents: write`), aby
mohlo commitovat nové tickety. V nastavení repozitáře (**Settings → Actions →
General → Workflow permissions**) proto povolte **Read and write permissions**,
nebo použijte workflow s uvedeným `permissions`.

Pokud je repozitář chráněný (branch protection), povolte botovi zápis do větve
`main` nebo použijte pull-request flow.

## 6. Aktualizace launcheru (`launcher.json`)

Launcher se sám aktualizuje podle `launcher.json` v kořeni repozitáře:

1. Vytvořte ZIP s exportovaným buildem launcheru (např. pro Windows
   `HBLauncher.exe` + přiložené soubory).
2. Nahrajte ZIP do repozitáře nebo jako release asset na GitHubu (musí to být
   HTTPS adresa, kterou povolují `allowed_domains`; u GitHub release assetů
   přidejte `objects.githubusercontent.com`, `github.com` a
   `release-assets.githubusercontent.com`).
3. Do `launcher.json` vyplňte `current_version`, `minimum_supported_version`,
   `release_notes_url`, a u příslušné platformy `download_url`, `sha256`,
   `size`, `executable` a `architecture`.
4. Launcher nabídne aktualizaci, stáhne balíček, ověří velikost a SHA-256,
   bezpečně ho rozbalí, znovu ověří spustitelný soubor a teprve pak nabídne
   restart. Neověřený soubor nikdy nepřepíše běžící aplikaci.

Dokud není balíček publikovaný, ponechte `download_url`, `sha256` prázdné a
`size` `0` – launcher aktualizaci nenabídne a nic nestahuje.

## 7. Řešení potíží

| Problém | Příčina / řešení |
| --- | --- |
| `GITHUB_UNAVAILABLE` | Špatná adresa repozitáře, větev, neveřejný repozitář nebo výpadek sítě. Ověřte raw URL v prohlížeči. |
| `INVALID_METADATA` | JSON neodpovídá schématu nebo `id` v `game.json` nesouhlasí s katalogem. |
| `GAME_UNAVAILABLE` | Hra je ve stavu `draft`, `testing` (bez testovacího režimu) nebo `unavailable`. |
| `MISSING_DOWNLOAD_URL` | Hra nemá vyplněnou `download_url` – balíček nebyl publikován. |
| `CHECKSUM_MISMATCH` | Stažený soubor neodpovídá `checksum_sha256` (špatný soubor nebo poškozený přenos). |
| `SDK_MISSING` / `INVALID_LAUNCH_TICKET` | Chybí `tickets/<game_id>.ticket` nebo je neplatný / expirovaný. Zkontrolujte workflow a tajný klíč. |
| `LAUNCHER_OUTDATED` | Verze launcheru je nižší než `minimum_supported_version`. |
| `UNSUPPORTED_PLATFORM` | Hra nemá položku pro vaši platformu/architekturu. |
| `INSUFFICIENT_STORAGE` | Na disku není dost místa pro stažení a rozbalení. |

Logy launcheru jsou v `user://logs/` (na Windows
`%APPDATA%\Godot\app_userdata\<projekt>\logs`).
