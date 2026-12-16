# Hollow Signal

**Experimentální logická hra o dekódování zpráv** · testovací build 0.4.0 · 5. 12. 2026

Hollow Signal je atmosférická logická hra o prázdné rádiové stanici, ze které
se občas ozve zpráva. Každá frekvence skrývá jiný vzor, každé správné ladění
odemyká další vrstvu a každý přepis říká něco málo o tom, kdo zprávy posílá.

> **Testovací režim:** Toto je testovací build (`status: testing`). V katalogu
> se zobrazuje pouze při zapnutém testovacím režimu v Nastavení launcheru.
> Instalační balíček zatím nebyl publikován, hru proto zatím nelze nainstalovat.

## Herní mechaniky

- **Ladění frekvencí** – hráč otáčí knoflíkem přijímače a hledá nosné frekvence.
- **Dekódování vzorů** – každá zpráva je zakódovaná jiným způsobem (Morseovka,
  číselné řady, rytmus, rušení).
- **Zápisník** – nalezené přepisy se automaticky ukládají a lze je mezi sebou
  porovnávat.
- **Nápověda bez penalizace** – vestavěný systém postupných nápověd nikdy
  neblokuje postup dál.

## Ovládání

Hra je plně ovladatelná klávesnicí i myší. Veškeré ovládání je popsáno přímo
v herním nastavení a v úvodním tutoriálu.

## Informace o vývoji

- **Vývojář:** Homebax Studios
- **Vydavatel:** Homebax Studios
- **Verze:** 0.4.0 (testing)
- **Datum vydání:** 2026-12-05
- **Licence:** Homebax Studios Testing Build License (viz `LICENSE.md`)
- **Stav:** aktivní vývoj, testovací build pro uzavřené testování

## Technické poznámky

Hra je vyvíjena v Godot Engine 4.8 s rendererem GL Compatibility a nevyžaduje
dedikovanou grafickou kartu. Podrobnosti najdete v `REQUIREMENTS.md`. Po
publikování balíčku bude spuštění vyžadovat platný Launch Ticket vydaný
HB Launcheru a ověření přes `HBSdk.initialize()`.
