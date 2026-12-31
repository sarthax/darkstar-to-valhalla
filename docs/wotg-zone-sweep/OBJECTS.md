# Containers, points and LandSandBoat NPC scripts in the WotG [S] zones

Generated counts from `objects.py`; per zone detail in `objects.csv` and `lsb_scripts.csv`. "Have row" means DSP or
the `wotg-zone-sweep` slice has it.

| Kind | In client | Have row | Have position | Note |
|---|---|---|---|---|
| Coffers named Adder, Bison, Coyote, Dhole, Eland | 375 | 150 | 150 | No script in DSP or LandSandBoat |
| Treasure chests and coffers | 45 | 24 | 24 | No script in either; `treasure.lua` has no [S] entry |
| Armoury Crates | 21 | 18 | 7 | Placed by battle or event scripts |
| `???` points | 218 | 196 | 97 | Quest and pop points; each needs its own script |
| System objects (rifts, pyxis, survival guides and so on) | 152 | 128 | 124 | Partly scripted |

So containers need positions from captures or in-game collection, plus their loot logic. LandSandBoat cannot supply
either.

## LandSandBoat NPC scripts DSP does not have

34 scripts, 24 of them matching a client name (`lsb_scripts.csv`), for example the Hunt Registries, Lycopodiums,
Symphonic Curators, Hampu-Kampu, Rodeupansat and Heptachiond. They have not been read or ported. LandSandBoat uses a
different Lua API, so each needs adapting to DSP.

## NPC script port (24 LandSandBoat scripts)

Event numbers were checked against this client's event data; text ids were read from its dialog DATs.
The Lua parses with the server's `lua51_64.dll`. **None of it is live-tested.**

| Result | NPCs |
|---|---|
| Ported (15) | Lycopodium x3, Symphonic_Curator x2, Melina, Milloure, Lidaise (chocobo, Allied Notes), `_2i1` Corroded Gate, Iron_Portcullis, Kevan, Hampu-Kampu, Pecca-Pocca, Rodeupansat, Heptachiond |
| Partial (1) | Shanene: default event only. The trust cipher needs a key item (`BUNDLE_OF_HALF_INSCRIBED_SCROLLS`) that neither server defines. |
| Not ported (8) | Hunt_Registry x3 (no hunt system); Shixo, Shenni, Shuvo (no seasonal extravaganza system); Stonehoused_Adit, Corroded_Door (no Ruhotz Silvermines instance) |

Kevan, Shanene and Bastok Markets' Symphonic_Curator only appear after the zone-sweep SQL is imported.
Lycopodium records the unlock bit; nothing in DSP reads it yet.
