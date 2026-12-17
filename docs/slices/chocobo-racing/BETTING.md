# Chocobo Circuit betting (issue #87, phase 3A/3B)

Off with racing. Betting also needs `sql/slices/chocobo-racing/003_betting.sql`; without that table the counters stay on their
"not accepting chocobets" event and the log says so. Reference: LandSandBoat `betting.lua` (`5f77448970`, GNU GPL); client event ids
were read from the installed zone 70 events (`ROM4/0/75.DAT`, NPCs 17064070-17064089, which exist in `npc_list.sql`).

## What a counter does

- A counter sells only its color's race, only while that race is open (from two slots ahead until `bettingClosesAt`), and only if
  the race's field is published. The close is checked against the schedule clock for every purchase.
- Menu options are LandSandBoat's (paddock, pick a pair, buy, leave, board). The pick option quotes the pair's current odds.
- A purchase (quinella: two different lanes, 1-999 quills, 100 gil each) is refused without any charge unless the pair, quantity,
  gil, free slot and race all check out. A full bag answers with the ticket's item id, as LandSandBoat documents.
- Ticket item is 2479 (chocobet ticket, in `item_basic.sql`). Extra data bytes 1-6 follow the client's slip layout (race number in 18
  bits, grade, the two lanes, quills); bytes 9-12 hold the wager serial. **The `circuit_wager` row is the authority**: a ticket whose
  race, grade, pair or quills disagree with its row, or whose serial is unknown, is "error" and pays nothing.
- Race identity is the full race number in the row. The 18-bit number on the ticket wraps; it is only checked against the row.

## Odds and money

- Pool per pair = issued quills. Payout per winning quill = floor(75 x all quills / quills on the pair), capped at 49999; a pair
  nobody bet on shows 50000 ("no bet"). So payouts never exceed 75% of the money bet. `test_betting.py` checks this over 300 random
  purchases and the live test checks it end to end. The tote board's odds packet (0x073) now carries these values.
- No synthetic money: when nobody bets, every pair reads "no bet".

## Wager states

`pending` -> `charged` (gil taken) -> `issued` (ticket in the bag, counted in the pool) -> `claimwin` / `claimrefund` -> `paid` /
`refunded`, or `disposed`. `void` and `claimvoid` are sales that never completed and are never in the pool.

- **Win:** ticket traded after the race completes, winning pair, "collect" -> state `claimwin` (one atomic update; a second
  attempt finds it taken), ticket removed, gil added, state `paid`.
- **Loss / expired:** "dispose" removes the ticket (`disposed`). A ticket is good for 672 races (a week); after that it never pays.
- **Not decided:** before the race ends, or while its result is not completed, the counter says the race is not decided.
- **Missed, unavailable or quarantined race:** the whole cost is refunded once, without an event (chat line, not retail text).
- **Gil cap:** a payout that would pass 999,999,999 gil is not paid or claimed.

## Interruptions (bounded recovery)

| Interrupted at | Result | Recovery |
|---|---|---|
| before the wager row exists | nothing charged | none needed |
| after charge record fails | gil returned in the same call | none |
| after gil is taken, before the ticket exists | row `charged`, no ticket | after 60 s the player's next counter visit or `!chocorace recover` refunds it (via `claimvoid`) |
| ticket exists, row still `charged` | ticket held, charged | next visit: becomes `issued` if betting is still open; after close it is refunded and the ticket is worthless |
| after claim, before the ticket is removed | `claimwin`, ticket still there | trading it again completes once; or recovery pays once |
| after the ticket is removed, before the gil | `claimwin`, no ticket | next visit / `!chocorace recover` pays once |

Window with no automatic recovery: a map-server crash in the single database statement between taking gil and recording the charge
loses that purchase's gil, because without a `charged` record a refund could be forged. It is recorded in the release backlog.

## Not covered here (owner decision or evidence needed)

- Pool and wager rows are not signed like race rows. Anyone with write access to the racing tables can change them.
- Tickets can be traded between players (the item flags are the retail ones); the counter pays whoever presents an `issued` ticket.
- Grandstand pass key item, grandstand entrance fee, gates and pads: see PHASE3C-ASSESSMENT.md.
- Retail dialogue for refunds and gil received is not in the client's text for this flow; plain chat lines are used and are not claimed to be retail.
