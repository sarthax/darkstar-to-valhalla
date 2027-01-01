# WotG item effects

Latent effects for five items dropped by the WotG hunt NM and zone sweep slices.
Values come from LandSandBoat `data/items.yaml` and are not checked against retail.

Import (Git Bash or cmd, from the repo root): `mysql -u <user> -p <database> < sql/slices/wotg-item-effects/wotg_item_latents.sql`,
then restart the map server.

| Item | Condition | Effect |
| --- | --- | --- |
| Kyoshu Kyahan (11405) | Footwork | Attack+20, Accuracy+20 |
| Patriot's Ring (15830) | Allied Tags | MP+3% |
| Demagogue's Sash (15924) | Allied Tags | INT+5, MND+5, CHR+5 |
| Malagigi's Trousers (16354) | Allied Tags | Fast Cast+10, Store TP+5 |
| Papilio Kirpan (19126) | TP below 100% | Attack+14, Accuracy+5, DMG+6 |

Papilio Kirpan's DMG bonus uses the main hand modifier, so in the sub hand it would raise the main weapon instead.
Allied Tags latents only show once something grants Allied Tags.

Not done:

- Terror Shield (16181), Allied Tags damage taken -10%: DSP applies a `DMG` latent to the weapon object, not the player. Needs a code change.
- Birdbanes (18767), accuracy+3 against birds: DSP has no creature type condition.

The Lyft weapons already have latent rows. Their fault was in the server code, fixed on `feature/party-size-latents`.
