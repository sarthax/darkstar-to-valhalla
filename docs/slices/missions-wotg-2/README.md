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

## Blocked on #113 (Raustigne)

Raustigne CS **148** completion + reward table is owned by open WotG-1. Petitions gather signatures; finish still needs Raustigne when #113 merges (or a follow-up). Helper grants `NORTHBOUND_PETITION` on first petition if missing.

## Deferred (not this pack)

Quiz minigames (Aurfet/Corseihaut/Farouel/Vichauxdat), Coucheutand orc trades, Rongelouts gnole claw, M14/23/24/31–33 instances, M37/46/50/51 BCNMs.
