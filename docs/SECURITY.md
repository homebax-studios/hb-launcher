# Zabezpečení – SECURITY

Tento dokument popisuje bezpečnostní model HB Launcheru, HB SDK, správy klíčů,
ochrany stahování a instalace a **zejména omezení klientské ochrany**. Cílem je
poctivě popsat, co launcher zaručuje a co naopak zaručit nemůže.

## 1. Model hrozeb

Hráč spouští launcher a hry na vlastním počítači, ke kterému má plná
oprávnění. Útočník může být:

1. **Pasivní útočník v síti** – snaží se odposlechnout nebo změnit metadata,
   balíčky nebo launch tickety.
2. **Falešný server / podvržený repozitář** – snaží se dodat upravená metadata
   nebo škodlivý balíček.
3. **Záškodník v repozitáři distribuce** (kompromitovaný účet nebo CDN) – snaží
   se vydat škodlivou aktualizaci.
4. **Uživatel s plnou kontrolou nad vlastním zařízením** – snaží se spustit
   hru mimo launcher, replikovat ticket, upravit proces nebo binárku hry.

Proti kategoriím 1–3 se snaží launcher bránit co nejlépe (HTTPS, validace,
SHA-256, bezpečné rozbalování, atomická instalace). Proti kategorii 4 poskytuje
čistý GDScript SDK pouze **odrazovací bariéru**, nikoli absolutní ochranu
(viz kapitola 6).

## 2. Transport a integrita metadat

- Všechny síťové požadavky jdou přes vlastní asynchronní klient `HBHttp` nad
  Godot `HTTPClient` s vynuceným **HTTPS** (TLS ověřuje Godot/OS). `http://` je
  odmítnuto s `FORBIDDEN_PROTOCOL`; výjimka je jen explicitní
  `allow_loopback_http` pro `127.0.0.1`/`localhost`/`::1` v lokálním vývoji a
  testech.
- Povolené domény řídí `network.allowed_domains` (výchozí GitHub domény).
  Přesměrování jsou omezena (`max_redirects`) a každý cíl přesměrování se
  znovu validuje proti stejným pravidlům.
- Metadata (`catalog.json`, `game.json`, `news.json`, `launcher.json`) jsou
  validována proti schématům a pravidlům (`HBGameData.validate`). Neplatná
  metadata se odmítnou s `INVALID_METADATA`; uživatel vidí srozumitelnou
  hlášku, nikdy surový stack trace.
- Cache metadat je v `user://hb_launcher/cache/`. Při výpadku sítě launcher
  použije poslední platnou cache (stale fallback) a stav jasně označí.
- Ochrana proti path traversal: relativní cesty v metadatech nesmí obsahovat
  `..`, relativní URL se řeší výhradně vůči adresáři dokumentu.

## 3. Stahování a instalace

1. **Ověření URL a velikosti** – stahuje se pouze HTTPS URL z povolené domény;
   před zahájením se kontroluje volné místo (`INSUFFICIENT_STORAGE`).
2. **Streamování na disk** – data se zapisují po částech do `.part` souboru,
   ne do paměti. Pokračování po pauze nebo restartu používá HTTP `Range` a
   server musí odpovědět `206`; pokud vrátí celý soubor (`200`), stahování se
   korektně restartuje od začátku.
3. **Kontrola odpovědi** – HTTP stav, `Content-Length`/velikost a limit
   přesměrování. Přenos lze kdykoli zrušit, chybové stavy jsou mapovány na
   kódy (`DOWNLOAD_FAILED`, `CHECKSUM_MISMATCH`, …).
4. **SHA-256** – po dokončení se vypočítá SHA-256 celého souboru a porovná s
   `checksum_sha256` z metadat. Nesouhlas → `CHECKSUM_MISMATCH`, `.part` se
   odstraní a nic se neinstaluje.
5. **Bezpečné rozbalování ZIP** – `ZIPReader` + `HBInstaller` odmítne položky s
   absolutní cestou, `..`, cestou mimo cílový adresář, nepodporované typy a
   symbolické odkazy; chrání se i proti zip bombě (limity velikosti a počtu
   souborů). Rozbalené soubory se ověřují proti očekávanému obsahu.
6. **Atomická instalace** – obsah se rozbalí do dočasné složky (`.staging-*`),
   zkontroluje se přítomnost spustitelného souboru a teprve poté se složka
   přejmenuje na cílovou. Při jakékoli chybě se staging uklidí a původní
   instalace (pokud existovala) zůstane nedotčená.
7. **Manifest integrity** – instalace zapíše `.hb/install.json` se SHA-256
   každého souboru. Před každým spuštěním hry launcher ověří integritu
   instalace (`CHECKSUM_MISMATCH` při změně souborů).
8. **Limit rychlosti a ochrana proti zahlcení** – stahování respektuje
   volitelný rate limit (limit v kB/s v Nastavení); počet přesměrování je
   omezen `max_redirects`, počet opakování `retry_count` a každý požadavek má
   timeout. Limit lze nastavit i v `network` konfiguraci, takže zneužitý
   klient nezpůsobí neomezené stahování.

## 4. Aktualizace

- **Aktualizace hry:** rozdílové soubory se stahují jednotlivě, každý se ověří
  svým SHA-256 a velikostí; před zápisem se stávající soubory zazálohují a při
  jakékoli chybě se provede rollback. Odstraněné soubory se mažou až po
  úspěšném zápisu všech nových. Při nekompatibilní staré verzi
  (`versions.minimum_supported`) se použije celý balíček.
- **Aktualizace launcheru:** balíček se stáhne jen tehdy, když
  `launcher.json` obsahuje HTTPS `download_url`, platný `sha256`, `size > 0`,
  `executable` a architektura odpovídá. Po stažení se ověří velikost a SHA-256,
  archiv se bezpečně rozbalí, znovu se ověří SHA-256 spustitelného souboru a
  teprve potom je připraven k předání (`apply_staged_launcher_update`, pouze
  exportované buildy). **Běžící launcher nikdy nepřepíše neověřeným souborem.**

## 5. HB SDK a Launch Tickety

### 5.1 Formát ticketu

```text
HB1.<base64url(payload_json)>.<base64url(signature)>
```

Payload (JSON, `schema_version: 1`):

| Pole | Typ | Popis |
| --- | --- | --- |
| `schema_version` | integer | `1`. |
| `game_id` | string | ID hry, pro kterou ticket platí. |
| `game_version` | string | Verze hry. |
| `launcher_version` | string | Verze launcheru, který ticket vydal. SDK přijímá tickety stejné major verze. |
| `issued_at` | string (ISO 8601 UTC) | Čas vydání. |
| `expires_at` | string (ISO 8601 UTC) | Čas expirace. Max. životnost 24 hodin, doporučeno 5–15 minut. |
| `nonce` | string | Jedinečný náhodný identifikátor (32 hex znaků). |
| `key_id` | string | ID klíče, např. `hb-prod-2026-01`. |
| `device_id` | string (nepovinné) | Vazba na zařízení; prázdné = ticket pro všechna zařízení. |

Podepisuje se přesně ASCII řetězec `HB1.<payload_b64>` algoritmem
**RSA-2048 + SHA-256 (PKCS#1 v1.5)**. Podpis je binární, zakódovaný base64url
bez paddingu.

### 5.2 Ověření ve hře (`HBSdk.initialize()`)

SDK postupně zkontroluje:

1. tvar ticketu a `schema_version == 1`,
2. povinná pole payloadu,
3. že `key_id` je mezi důvěryhodnými klíči (produkční klíč `hb-prod-2026-01`
   je vložen v `hb_sdk.gd`; v debug buildu lze navíc použít vývojové klíče),
4. kryptografický podpis veřejným klíčem,
5. časová razítka: `expires_at > issued_at`, životnost ≤ 24 h, není
   expirovaný, není vydán v budoucnosti (tolerance 120 s),
6. shodu `game_id` a major verze `launcher_version`,
7. vazbu `device_id` (pokud je v ticketu i v prostředí),
8. jednorázovost `nonce` – použité nonce se ukládají do
   `user://hb_launcher/sdk_used_tickets.json` a při opakování SDK ticket
   odmítne.

Chybové kódy (`HBSdk.get_last_error_code()`): `ticket_malformed`,
`ticket_incomplete`, `ticket_unknown_key`, `ticket_bad_signature`,
`ticket_lifetime_too_long`, `ticket_expired`, `ticket_not_yet_valid`,
`ticket_game_mismatch`, `ticket_version_mismatch`, `ticket_device_mismatch`,
`ticket_replayed`, `ticket_missing`, `native_verifier_rejected`.

Veřejné API:

```gdscript
HBSdk.initialize()            # -> bool; ověří ticket a claims
HBSdk.is_authorized()         # -> bool
HBSdk.get_game_id()           # -> String
HBSdk.get_game_version()      # -> String
HBSdk.get_launcher_version()  # -> String
HBSdk.shutdown()              # uvolní stav SDK (volat při ukončení hry)
```

### 5.3 Předání ticketu hře

Launcher předává ticket hře:

- argumentem `--hb-ticket=<cesta k souboru>` (za oddělovačem `--`), nebo
  `--hb-ticket=<token>` je-li předán přímo řetězec,
- proměnnými prostředí `HB_LAUNCH_TICKET`, `HB_GAME_ID`, `HB_GAME_VERSION`,
  `HB_LAUNCHER_VERSION`, `HB_DEVICE_ID`, `HB_INSTALL_DIR` a v debug buildu s
  vývojovou autoritou `HB_DEV_PUBLIC_KEY`.

### 5.4 Produkční vs. vývojové tickety

- **Produkce:** tickety vydává GitHub Action `.github/workflows/tickets.yml`
  do `tickets/<game_id>.ticket`. Soukromý klíč je pouze v GitHub secretu
  `HB_TICKET_PRIVATE_KEY`, nikdy v klientovi, repozitáři ani buildu.
  Launcher ticket stáhne, ověří a teprve pak předá hře.
- **Vývoj (pouze debug build):** `HBDevTicketAuthority` vygeneruje lokální pár
  do `user://hb_launcher/dev/keys/`, vydá ticket s TTL 900 s a `key_id`
  `hb-dev-local`. Veřejnou část předá hře přes `HB_DEV_PUBLIC_KEY` (nebo ji
  hra načte z `user://hb_launcher/dev/keys/`). V exportovaném (release) buildu
  je tento režim zablokovaný funkcí `OS.is_debug_build()`.

### 5.5 Volitelný nativní verifikátor (Rust GDExtension)

Čistý GDScript `Crypto.verify` je pomalý a klíč v paměti procesu lze teoreticky
vytáhnout. Proto je připravené rozhraní pro volitelný nativní modul:

- Pokud existuje autoload/singleton `HBSdkNative` s metodou
  `verify_ticket(signed_b64: String, signature_b64: String) -> Dictionary`
  vracející `{"ok": bool}`, SDK jej automaticky použije (**fail-closed**:
  neúspěch nativního ověření ticket odmítne). Nativní modul není součástí
  tohoto repozitáře a není vyžadován.
- Rozhraní je záměrně minimální, aby šlo implementovat ověření podpisu
  v Rustu (např. `rsa` + `sha2` crate) bez znalosti zbytku SDK.

## 6. Omezení klientské ochrany (důležité)

Čistý GDScript SDK běžící uvnitř hry **není a nemůže být absolutní ochranou**.
Každý, kdo má plnou kontrolu nad svým počítačem, může:

- upravit `hb_sdk.gd` nebo binárku hry a ověřování obejít,
- zachytit ticket z příkazové řádky nebo prostředí při startu a před jeho
  registrací nonce jej replikovat,
- pozměnit systémový čas nebo nahradit veřejný klíč v paměti procesu,
- spustit hru s podvrženým `HB_DEV_PUBLIC_KEY` v debug buildu.

Proto launch tickety chrapte jako **odrazovací bariéru a základ pro serverovou
autorizaci**, nikoli jako neprolomitelný DRM:

- Pokud potřebujete silnější záruku, ověřujte ticket na vlastním serveru nebo
  použijte nativní modul (Rust GDExtension) a podepisujte dlouhodobé relace.
- Nepoužívejte debug režim (`dev_ticket_mode`) v produkčních buildech – v
  release buildu je vypnutý.
- Nikdy nesdílejte produkční soukromý klíč mimo GitHub Secrets; při úniku
  okamžitě proveďte rotaci (viz `system-github/keys/README.md`).

## 7. Zpracování chyb a logy

- Každá chyba má stabilní kód (`HBErrors`: `GITHUB_UNAVAILABLE`,
  `INVALID_METADATA`, `GAME_UNAVAILABLE`, `MISSING_DOWNLOAD_URL`,
  `DOWNLOAD_FAILED`, `CHECKSUM_MISMATCH`, `INSUFFICIENT_STORAGE`,
  `UNSUPPORTED_PLATFORM`, `SDK_MISSING`, `INVALID_LAUNCH_TICKET`,
  `LAUNCHER_OUTDATED`, `INVALID_JSON`, …), český i anglický text a technický
  kontext. Kompletní seznam je v `core/hb_errors.gd` (`HBErrors.all_codes()`).
- Chyby se logují do `user://logs/` (rotace starých souborů). **Uživatel
  nikdy nevidí surový stack trace** – UI zobrazí lokalizovanou hlášku a kód.
- Logy neobsahují obsah launch ticketů ani tajné klíče.

## 8. Hlášení zranitelností

Zranitelnost prosím nahlaste soukromě správcům organizace Homebax Studios na
GitHubu (Security → Report a vulnerability), nikoli veřejným issue. Do zprávy
uveďte verzi launcheru, popis a kroky k reprodukci.
