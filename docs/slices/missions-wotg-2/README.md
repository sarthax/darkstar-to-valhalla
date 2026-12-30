# missions-wotg-2 — WotG M21 Proof of Valor petitions

Fill-gaps vs LSB `ee1f794` `21_Proof_of_Valor.lua`. Separate charvars only (no MissionStatus reuse).

## Vars

| Var | Role |
|-----|------|
| `ProofOfValorBits` | Petition bitfield (LSB Status) |
| `ProofOfValorCount` | Signature total (LSB Option) |
| `ProofOfValorRemind` | Remind bitfield |
| `ProofOfValorProg` | Rongelouts progress (reserved) |
| `ProofOfValorTradeSig` | Transient trade signature count |

## Files

- `scripts/globals/wotg_proof_of_valor.lua` — shared helpers
- Southern San d'Oria [S] petition NPCs (10 simple + Hauberliond/Eumielle/Sabiliont trades)
- `TextIDs.lua` — MUST_GATHER / CURRENT_PETITIONS / HAVE_GATHERED from LSB IDs.lua
- `sql/npc_list.sql` + slice — rename 17105510 `blank` → `Hauberliond` for script bind

## Raustigne CS 148 turn-in

`wotg_proof_of_valor.onRaustigneTrigger/Finish`: ≥20 `ProofOfValorCount` → CS **148**; option **1** grants tier item (LSB thresholds) + completes → `A_SANGUINARY_PRELUDE`. Shared helper with #167.

## Deferred (not this pack)

Quiz minigames (Aurfet/Corseihaut/Farouel/Vichauxdat), Coucheutand orc trades, Rongelouts gnole claw, M14/23/24/31–33 instances, M37/46/50/51 BCNMs.
