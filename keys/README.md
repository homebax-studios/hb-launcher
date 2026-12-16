# Klíče pro Launch Tickety

Tato složka je určena pro **veřejné** části podpisových klíčů a dokumentaci
rotace. Soukromý klíč se sem nikdy neukládá.

## Aktuální produkční klíč

| ID klíče (`key_id`) | Algoritmus | Použití | Veřejný klíč v klientovi |
| --- | --- | --- | --- |
| `hb-prod-2026-01` | RSA-2048, SHA-256 (PKCS#1 v1.5) | Podepisování launch ticketů | `godot/addons/sdh-hb-launcher/assets/keys/ticket_public_key.pem` a konstanta `TRUSTED_KEYS["hb-prod-2026-01"]` v `hb_sdk.gd` |

Soukromý klíč produkčního podpisu je uložen výhradně jako tajný klíč GitHub
Actions repozitáře `HB-Launcher-System` pod názvem `HB_TICKET_PRIVATE_KEY`
(viz `docs/GITHUB_SETUP.md`). Do repozitáře, do addonu ani do žádného buildu
launcheru se nikdy nedostane.

## Rotace klíče

1. Vygenerujte nový pár RSA-2048 (`openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -out new_private.pem`, veřejná část `openssl rsa -in new_private.pem -pubout -out new_public.pem`).
2. Nový veřejný klíč přidejte do `assets/keys/` a do `TRUSTED_KEYS` v `hb_sdk.gd` pod novým `key_id` (např. `hb-prod-2026-02`). Starý klíč v klientovi ponechte alespoň po dobu maximální platnosti ticketů (24 hodin), ideálně do vydání další verze launcheru.
3. Nový soukromý klíč nahraďte v tajném klíči `HB_TICKET_PRIVATE_KEY` v GitHub Actions.
4. V `scripts/issue_tickets.sh` změňte výchozí `HB_TICKET_KEY_ID` na nové ID.
5. Ověřte vydání ticketu ručním spuštěním workflow a jeho ověření v launcheru.

## Vývojové klíče

Vývojové tickety se **nikdy** nepodepisují produkčním klíčem. Debug buildy
launcheru umí v režimu `dev_ticket_mode` použít lokální vývojovou autoritu
(`HBDevTicketAuthority`), která si vygeneruje vlastní pár do
`user://hb_launcher/dev/keys/` a podepisuje tickety s `key_id = hb-dev-local`.
Tento režim je v exportovaném (release) buildu vypnutý.

## Veřejný klíč (zkráceně)

Plný PEM soubor je v `../../godot/addons/sdh-hb-launcher/assets/keys/ticket_public_key.pem`.
Otisk (SHA-256) veřejného klíče lze ověřit příkazem:

```sh
openssl rsa -pubin -in ticket_public_key.pem -outform DER | sha256sum
```
