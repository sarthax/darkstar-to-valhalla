# WotG item effects

Effects missing from items dropped by the WotG hunt NM and zone sweep slices.
Values come from LandSandBoat `data/items.yaml` and are not checked against retail.

Import (Git Bash or cmd, from the repo root): `mysql -u <user> -p <database> < sql/slices/wotg-item-effects/wotg_item_latents.sql`,
then restart the map server.

**This slice now needs a server rebuild, and the rebuild and this import must go together.** `src/map/latent_effect.cpp`
now gives damage-taken latents to the player. With the new build but without the import, Sirius Axe would raise its
wielder's damage taken in a party.

| Item | Condition | Effect |
| --- | --- | --- |
| Kyoshu Kyahan (11405) | Footwork | Attack+20, Accuracy+20 |
| Patriot's Ring (15830) | Allied Tags | MP+3% |
| Demagogue's Sash (15924) | Allied Tags | INT+5, MND+5, CHR+5 |
| Malagigi's Trousers (16354) | Allied Tags | Fast Cast+10, Store TP+5 |
| Papilio Kirpan (19126) | TP below 100% | Attack+14, Accuracy+5, DMG+6 |
| Louhi's Mask (11474) | Daytime | Ranged damage taken -3% |
| Nasatya's Ring (15852) | Always | Ranged damage taken -1% |
| Terror Shield (16181) | Allied Tags | Damage taken -10% |

The code change also makes three existing latents work for the first time: damage taken -30% on items 13421 and 13422, and
-20% on item 13433, while HP is 25% or lower and TP 100% or lower. Before, the bonus was attached to the item and did nothing.

Ecphoria Ring (15817) had no use script; `scripts/globals/items/ecphoria_ring.lua` removes amnesia.

Papilio Kirpan's DMG bonus uses the main hand modifier, so in the sub hand it would raise the main weapon instead.
Allied Tags latents only show once something grants Allied Tags.

Not done:

- Birdbanes (18767), accuracy+3 against birds: DSP has no creature type condition.

From the check of all 161 dropped items against LandSandBoat, also needing code:

- Vicious Mufflers (15013), Absorb spell duration +10: our Absorb boosts decay to zero after 72 seconds, so a longer
  duration would do nothing until the decay model is changed.
- Morana Pigaches (11408), Shiva magic accuracy+6: LandSandBoat does it with a summon listener.
- Pinch of Stygian Ash (19210), accuracy and hit effect used in the Dark Ixion fight, which is not ported.

The Lyft weapons already have latent rows. Their fault was in the server code, fixed on `feature/party-size-latents`.
