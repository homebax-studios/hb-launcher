# Požadavky – Example Game

## Minimální požadavky

| Součást | Požadavek |
| --- | --- |
| Operační systém | Windows 10 (64-bit) nebo Linux (glibc 2.31+, X11 nebo Wayland) |
| Architektura | x86_64 (amd64); na Linuxu také arm64 |
| Procesor | Dual-core 2,0 GHz |
| Operační paměť | 2 GB RAM |
| Grafická karta | Kompatibilní s OpenGL 3.3 / OpenGL ES 3.0 (renderer GL Compatibility) |
| Video paměť | 256 MB |
| Grafické API | OpenGL 3.3 (výchozí `gl_compatibility` v Godotu 4.8) |
| Úložiště | 150 MB volného místa (včetně dočasného místa pro aktualizaci) |
| Runtime | Godot Engine 4.8 nebo novější (proměnná `HB_LAUNCHER_GODOT`, `GODOT_BIN` nebo `godot` v `PATH`) |
| Launcher | HB Launcher 1.0.0 nebo novější |

## Doporučené požadavky

| Součást | Doporučeno |
| --- | --- |
| Procesor | Quad-core 3,0 GHz |
| Operační paměť | 4 GB RAM |
| Grafická karta | Dedikovaná GPU s OpenGL 3.3 a 512 MB VRAM |
| Úložiště | 500 MB volného místa (rezerva pro další verze) |
| Displej | 1280 × 720 nebo vyšší |

## Podporované operační systémy

| Platforma | Stav | Spustitelný soubor |
| --- | --- | --- |
| Windows 10 / 11 (64-bit) | Podporováno | `ExampleGame.bat` |
| Linux (x86_64, arm64) | Podporováno | `ExampleGame.sh` |
| macOS | Nepodporováno | – |
| Android | Nepodporováno (výhledově) | – |

## Poznámky k síti a autorizaci

- Hra samotná nevyžaduje síťové připojení. Síť používá pouze launcher při
  stahování balíčku a při získávání launch ticketu z nakonfigurovaného
  GitHub repozitáře.
- Bez platného launch ticketu se hra nespustí do autorizovaného stavu.
- Instalační adresář musí být zapisovatelný (výchozí je `user://library`
  v uživatelských datech Godotu).
