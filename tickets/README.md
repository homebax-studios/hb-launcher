# Launch tickety

Tato složka obsahuje **krátkodobě platné podepsané Launch Tickety** ve formátu
`<game_id>.ticket` (například `hb-0001.ticket`). Ticket vydává a podepisuje
automatická GitHub Action (`.github/workflows/tickets.yml`) soukromým klíčem
uloženým v tajném klíči repozitáře `HB_TICKET_PRIVATE_KEY`; veřejný klíč je
součástí klienta HB Launcheru (`hb-prod-2026-01`).

> **Důležité:** Do repozitáře se nikdy necommituje soukromý klíč. Složka
> neobsahuje žádné reálné tickety – ty vznikají až během běhu workflow, který
> je zapíše přes GitHub API (nebo je publikuje jako commit z bot účtu). Ukázkový
> tvar souboru:

```text
HB1.<base64url(payload_json)>.<base64url(RSA-SHA256-signature)>
```

## Formát payloadu

```json
{
  "game_id": "hb-0001",
  "game_version": "1.0.0",
  "launcher_version": "1.0.0",
  "issued_at": "2026-12-16T12:00:00Z",
  "expires_at": "2026-12-16T12:15:00Z",
  "nonce": "3f0c…(32 hex znaků)",
  "device_id": "",
  "key_id": "hb-prod-2026-01"
}
```

- Podepisuje se přesně ASCII řetězec `HB1.<payload_b64>` algoritmem RSA-2048
  s SHA-256 (PKCS#1 v1.5), podpis je zakódován base64url bez „=“.
- `expires_at` musí být nejvýše 24 hodin po `issued_at`. Doporučená platnost je
  5–15 minut; klient povoluje odchylku hodin 120 sekund.
- `device_id` může být prázdné (ticket není vázán na zařízení). Pokud je
  vyplněné, hra ověří shodu s `HB_DEVICE_ID` předaným launcheru.
- `key_id` musí odpovídat klíči, kterým je ticket podepsán. Aktuální produkční
  klíč má ID `hb-prod-2026-01`.

## Jak tickety vznikají

Workflow `.github/workflows/tickets.yml` běží každých 10 minut a při ručním
spuštění. Pro každou hru v `catalog.json` se stavem `released` nebo `testing`
zavolá `scripts/issue_tickets.sh`, který přečte verzi hry z jejího `game.json`
a vytvoří ticket. Výsledné soubory se publikují do této složky.

## Bezpečnostní poznámky

- Ticket je krátkodobý a jednorázový (nonce); SDK odmítne jeho opakované použití.
- Bez platného podpisu, po expiraci nebo při změně kteréhokoli pole SDK ticket
  odmítne (`INVALID_LAUNCH_TICKET`).
- Klientská ochrana je odrazovací bariéra, nikoli absolutní ochrana proti
  uživateli s plnou kontrolou nad vlastním počítačem. Podrobnosti viz
  `docs/SECURITY.md`.
