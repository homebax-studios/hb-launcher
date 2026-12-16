# Example Game

**Referenční hra Homebax Studios pro HB SDK** · verze 1.0.0 · vydáno 10. 12. 2026

Example Game je malá ukázková aplikace, která předvádí celý životní cyklus hry
distribuované přes HB Launcher: stažení balíčku, ověření SHA-256, atomickou
instalaci, spuštění s krátkodobým podepsaným Launch Ticketem a jeho ověření
uvnitř hry pomocí `HBSdk.initialize()`.

## Příběh hry

Example Game nemá příběh v klasickém slova smyslu. Je to „živý vzor“: po
spuštění z HB Launcheru zobrazí, zda byl launch ticket úspěšně ověřen, pro
kterou hru a verzi byl vydán a jakou verzi launcheru hráč používá. Při spuštění
mimo launcher (bez platného ticketu) se hra odmítne autorizovat a zobrazí
důvod – přesně tak, jak má vypadat povinné ověřování spuštění.

## Popis gameplaye

1. Hráč nainstaluje hru z katalogu HB Launcheru.
2. Launcher stáhne balíček, ověří jeho velikost a SHA-256 a bezpečně ho rozbalí.
3. Při spuštění launcher vydá (nebo načte z repozitáře) launch ticket a předá
   ho hře v argumentu `--hb-ticket=<cesta>` a proměnné prostředí
   `HB_LAUNCH_TICKET`.
4. Hra zavolá `HBSdk.initialize()`. SDK ověří podpis veřejným klíčem, platnost
   ticketu, shodu `game_id`, `game_version` a `device_id` a zamezí opakovanému
   použití stejného ticketu.
5. Po úspěchu hra zobrazí zelenou hlášku „HB SDK: autorizováno“ a umožní hru
   ukončit tlačítkem.

## Funkce

- Ověření RSA-SHA256 podpisu launch ticketu přímo v GDScriptu (Godot `Crypto`).
- Čisté API `HBSdk.initialize()`, `is_authorized()`, `get_game_id()`,
  `get_game_version()`, `get_launcher_version()`, `shutdown()`.
- Krátkodobé tickety s expirací, nonce a vazbou na zařízení.
- Spuštění na Windows (`ExampleGame.bat`) i Linuxu (`ExampleGame.sh`).
- Žádné externí závislosti kromě Godot Engine 4.8+.

## Informace o vývoji

Example Game je vyvíjena jako součást repozitáře HB Launcheru ve složce
`godot/examples/example_game_project`. Balíček publikovaný v
`system-github/games/example-game/dist/` se sestavuje nástrojem
`godot/tests/tools/build_example_package.gd`, který do archivu přidá i
`hb_sdk.gd`, takže hra je soběstačná.

- **Vývojář:** Homebax Studios
- **Vydavatel:** Homebax Studios
- **Datum vydání:** 2026-12-10
- **Licence:** Homebax Studios Example License 1.0 (viz `LICENSE.md`)
- **Kontakt:** viz profil organizace Homebax Studios na GitHubu

## Spuštění a požadavky

Podrobnosti najdete v `REQUIREMENTS.md`. Hra vyžaduje Godot Engine 4.8 nebo
novější; balíček obsahuje shimy, které použijí proměnnou `HB_LAUNCHER_GODOT`
(Windows) respektive `GODOT_BIN` / `godot` v `PATH` (Linux).
