# Containers, points and LandSandBoat NPC scripts in the WotG [S] zones

Generated counts from `objects.py`; per zone detail in `objects.csv` and `lsb_scripts.csv`. "Have row" means DSP or
the `wotg-zone-sweep` slice has it.

| Kind | In client | Have row | Have position | Note |
|---|---|---|---|---|
| Job coffers (Adder, Bison, Coyote, Dhole, Eland) | 375 | 150 | 150 | No script in DSP or LandSandBoat |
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
