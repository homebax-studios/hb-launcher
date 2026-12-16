# Média – Example Game

Tato složka obsahuje obrázky publikované v katalogu a na detailu hry:

| Soubor | Rozměry | Použití |
| --- | --- | --- |
| `cover.png` | 480 × 640 | Obálka v knihovně a na detailu hry |
| `banner.png` | 1280 × 480 | Hlavní banner na stránce Domů a v detailu hry |
| `icon.png` | 256 × 256 | Ikona hry (atributy katalogu, případně systémové zástupce) |
| `screenshot-1.png` | 960 × 540 | Screenshot – autorizovaný stav |
| `screenshot-2.png` | 960 × 540 | Screenshot – průběh načítání |
| `screenshot-3.png` | 960 × 540 | Screenshot – chybový stav bez ticketu |
| `dist/example-game-1.0.0.zip` | – | Instalační balíček publikovaný v `distribution.download_url` |

## Jak doplnit vlastní média

1. Zachovejte názvy souborů a relativní cesty uvedené v `game.json`
   (`content.cover_url`, `content.banner_url`, `content.icon_url`,
   `content.screenshots`).
2. Používejte PNG, JPG nebo WebP. U externích odkazů je povoleno pouze HTTPS.
3. Obrázky by měly být optimalizované – launcher je stahuje přes HTTPS a
   ukládá do své obrazové cache.
4. Po výměně souborů zvyšte `updated_at` v `catalog.json` a `game.json`, aby
   se hra posunula mezi nedávno aktualizované.

Všechny obrázky v této složce jsou procedurálně generované
(`godot/tests/tools/generate_media.gd`) a jsou původním dílem Homebax Studios.
