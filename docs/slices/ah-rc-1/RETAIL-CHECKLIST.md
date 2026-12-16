# Retail-client acceptance checklist (OUTSTANDING)

Not performed: all client testing so far used the XIHeadless test client. Run on a disposable server with two
characters and record pass/fail for each line.

- [ ] List a single item and a full stack; fee and inventory update on screen.
- [ ] Options B and C: listing gil or an equipped item is not possible (option A keeps the legacy defect).
- [ ] Buy at the asking price and above it; the gil taken equals the bid.
- [ ] Bid too low, bid with a full inventory, bid for an owned rare item: normal refusal messages.
- [ ] Sale history shows completed sales only.
- [ ] Cancel a listing; the item returns once.
- [ ] Seller receives the gil in the delivery box once.
- [ ] Paging on: `!ahpage 2`, cancel on page 2 cancels the item shown, refresh is possible after 1.5 s.
- [ ] Paging on: list an item, reopen, the list is correct.
- [ ] Option C: ledger status messages are readable in the chat log.
- [ ] Zone and log out and back in after trading; nothing is duplicated or missing.

## Listing limit (test the rows for the option and configuration being adopted)

Read from the source; `ah_listing_limit` defaults to 7 (0 = no limit), `ah_unlimited_listings` to 0.
"Writable paging" means `ah_readonly_pages: 1` and `ah_poc_writable: 1`.

| Option | Configuration | Expected | Result |
|---|---|---|---|
| B | any (both settings are ignored) | 8th listing refused | |
| A | writable paging off, defaults | 8th listing refused after opening Sales Status | |
| A | writable paging off, limit above 7 | not enforced: the count is the cached list, at most 7 | |
| A | writable paging on | no limit, whatever the settings say | |
| C | writable paging off, defaults | 8th listing refused (counted in the database) | |
| C | writable paging off, limit N | listing N+1 refused | |
| C | writable paging off, `ah_unlimited_listings: 1` or limit 0 | no limit | |
| C | writable paging on | no limit, whatever the settings say | |

In option A the count is also empty until the player opens Sales Status, so check a listing made straight after zoning.
