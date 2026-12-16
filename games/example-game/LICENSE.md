# Licence – Example Game

## Licence hry

**Homebax Studios Example License 1.0**

Copyright (c) 2026 Homebax Studios. Všechna práva vyhrazena.

Tento balíček (zejména skripty `main.gd`, scéna `main.tscn`, shimy
`ExampleGame.bat` a `ExampleGame.sh` a dokumentace) je poskytován výhradně za
účelem ukázky integrace s HB Launcherem a HB SDK:

1. Smíte balíček používat, kopírovat a upravovat pro testování a vývoj her
   distribuovaných přes HB Launcher.
2. Smíte jej redistribuovat jako součást svého projektu pouze s přiloženým
   textem této licence.
3. Balíček je poskytován „tak, jak je“, bez jakýchkoli záruk, výslovných nebo
   odvozených, včetně záruk prodejnosti nebo vhodnosti k určitému účelu.
4. V žádném případě nenese Homebax Studios odpovědnost za přímé, nepřímé nebo
   následné škody vzniklé použitím tohoto balíčku.

Tato licence se nevztahuje na Godot Engine ani na HB SDK (viz níže).

## Copyright

- **Držitel autorských práv:** Homebax Studios
- **Rok:** 2026

## Použité externí knihovny a jejich licence

| Komponenta | Verze | Licence | Odkaz |
| --- | --- | --- | --- |
| Godot Engine | 4.8+ | MIT | <https://godotengine.org/license> |
| HB SDK (`hb_sdk.gd`) | 1.0.0 | MIT (součást HB Launcher addonu) | viz repozitář HB Launcher / `system-github/docs/SECURITY.md` |

Example Game nepoužívá žádné další knihovny třetích stran, žádné placené
assety ani externí fonty. Veškerá grafika je generována procedurálně
v Godotu a výchozí font je součástí enginu.

## Odkazy na licence assetů

- Ikony a obrázky ve složce `media/` jsou původní procedurálně generovaná díla
  Homebax Studios a vztahuje se na ně licence výše.
- Herní engine a jeho vestavěné fonty: licence MIT, viz odkaz na Godot Engine.
- HB SDK: licence MIT, text je uveden v dokumentaci HB Launcheru
  (`system-github/docs/SECURITY.md`) a v hlavičce souboru
  `addons/sdh-hb-launcher/core/hb_sdk.gd`.
