# Chocobo Circuit betting (issue #87, phase 3A/3B)

Off with racing. Betting schema v2 is required (v1 is refused). Betting also needs `sql/slices/chocobo-racing/003_betting.sql`; without that table the counters stay on their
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

## Wager states and interruptions (v2 candidate)

See [BETTING-SAFETY.md](BETTING-SAFETY.md) for the new conditional intent state machine. Only a confirmed debit with no issue attempt can be refunded automatically. An uncertain charge, issuance, payout, disposal or refund is held for administrator review, not automatically replayed. `!chocorace recover` reports those holds. This replaces the v1 recovery described in the #110 receipt; the earlier model and runtime passes do not qualify v2.

Normal winning/losing/expired ticket rules, grace period (672 races), and missed/unavailable/quarantined race refund policy are retained. Payouts above the gil cap are refused before a claim. Full economic and runtime qualification of the new candidate remains outstanding.

## Not covered here (owner decision or evidence needed)

- Pool and wager rows are not signed like race rows. Anyone with write access to the racing tables can change them.
- Tickets can be traded between players (the item flags are the retail ones); the counter pays whoever presents an `issued` ticket.
- Grandstand pass key item, grandstand entrance fee, gates and pads: see PHASE3C-ASSESSMENT.md.
- Retail dialogue for refunds and gil received is not in the client's text for this flow; plain chat lines are used and are not claimed to be retail.
