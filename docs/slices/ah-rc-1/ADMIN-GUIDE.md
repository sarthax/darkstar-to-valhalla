# Auction House release: administrator guide

Nothing here is deployed. Every new switch is off by default.

## How this compares

| | Original DSP | This release (enhanced package) | Modern LandSandBoat |
|---|---|---|---|
| Listing | Writes the listing, then removes the item; gil could be listed | Listing commits only after the item has left; currency, held and changed items refused | Item and listing in one transaction |
| Purchase | Lowest listing at or below the bid, paid at sale | Same selection and bid pricing; seller paid only after the buyer's charge and item are confirmed | One database transaction over sale, gil and item |
| Cancel | Deletes the listing and adds the item | Durable return record, never repeated blindly | One transaction |
| Expiry | Separate insert and delete | One transaction per listing | Transaction per listing |
| `char_inventory` | MyISAM | MyISAM (unchanged) | InnoDB |
| Indexes | `itemid` only | Optional set in `sql/slices/ah-rc` | Shipped |
| Sales list | 7 listings | Optional server-side pages of 7 | Custom module |

Modern LandSandBoat is stronger on durability: its inventory is transactional, so a purchase is atomic. This release does
not make that claim. A **process** crash is handled: unfinished purchases are completed, cancelled or held for an
operator. A **power or host failure** can still lose a recent MyISAM inventory write (gil or item) while the InnoDB
auction records survive. Keep backups and do not treat the ledger as protection against hardware failure.

## Before enabling the ledgers (enhanced package)

1. Stop DSGame, DSSearch and DSConnect; take a full backup.
2. `auction_house`, `delivery_box` must be InnoDB (converting them is a separate, backed-up step; see
   `docs/slices/ah-exp-1/DEPLOYMENT-PREREQUISITES.md`).
3. Apply `sql/slices/ah-cancel-consumer/ah_cancel_return_v2.sql`, `sql/slices/ah-buy-1/ah_purchase_return.sql` and
   `sql/slices/ah-rc/ah_recovery_audit.sql`. A database holding an earlier `ah_purchase_return` must have that table
   dropped first, and only when it is empty.
4. `py -3 tools/ah_recovery.py preflight` must report `admitted: true`.
5. Install **both** the new DSGame and DSSearch.
6. In `conf/map_darkstar.conf`: `ah_cancel_ledger: 1`, `ah_purchase_ledger: 1`. Optional paging:
   `ah_readonly_pages: 1`, and `ah_poc_writable: 1` to allow cancel and listing from the paged view.

## Routine checks

`py -3 tools/ah_recovery.py report` is read-only. Look at it after any crash and periodically. For each entry, check the
character's inventory, gil and delivery box before choosing an action:

| You find | Command |
|---|---|
| Delivered, seller unpaid | `resolve purchase ID settle` |
| Buyer was charged and has the item | `resolve purchase ID completed` |
| Buyer has no item and was not charged | `resolve purchase ID cancel` |
| Buyer has no item but was charged | `resolve purchase ID cancel --refund` |
| Cancelled listing, seller has the item | `resolve cancel ID delivered` |
| Cancelled listing, seller does not have it | `resolve cancel ID redeliver` |

`resolve` only previews until you add `--authorize`, `--operator` and `--reason`. Applied changes are recorded in
`ah_recovery_audit`. Rows changed in the last five minutes, and unfinished rows of online players, are refused.

## Disabling or rolling back

1. Keep the ledgers on. Let players open the Auction House, restart DSGame once, then run `report`.
2. Resolve what is left until `py -3 tools/ah_recovery.py drain` exits 0.
3. Stop the servers, set both ledger switches to 0 (and paging to 0), restart. To return to the old binaries, do this
   first; an old DSGame or DSSearch does not understand reserved listings.
4. Keep the ledger tables; they are the audit history. Never delete rows that `report` still lists.
5. Indexes: `sql/slices/ah-rc/ah_indexes_down.sql`.

If the database process dies: stop DSGame, DSConnect and DSSearch (they do not reconnect), start MariaDB, run
`CHECK TABLE char_inventory` (repair if asked), start the servers, then run `report`.
