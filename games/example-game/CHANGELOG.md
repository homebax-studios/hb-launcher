# Historie změn – Example Game

Formát vychází z [Keep a Changelog](https://keepachangelog.com/cs/1.1.0/) a
verze používají sémantické číslování `MAJOR.MINOR.PATCH`.

## [1.0.0] – 2026-12-10

### Přidáno

- První veřejné vydání referenční hry pro HB SDK.
- Ověření launch ticketu přes `HBSdk.initialize()` včetně kontroly podpisu,
  expirace, vazby na hru a verzi.
- Zobrazení autorizačního stavu, ID hry, verze hry a verze launcheru.
- Shimy pro Windows (`ExampleGame.bat`) a Linux (`ExampleGame.sh`).
- Kompletní dokumentace: `README.md`, `REQUIREMENTS.md`, `LICENSE.md`.
- Balíček `dist/example-game-1.0.0.zip` s přiloženým `hb_sdk.gd`.

### Opraveno

- Hra se při spuštění bez platného ticketu korektně ukončí chybovou hláškou
  místo tichého pokračování bez autorizace.

### Změny obsahu

- Texty v ukázkové scéně jsou v češtině.

## Budoucí verze

- `1.0.x` – opravy chyb bez změny API.
- `1.1.0` – ukázka volitelného nativního verifikátoru (Rust GDExtension).
