# Retail-client acceptance checklist (OUTSTANDING)

Not performed: all client testing so far used the XIHeadless test client. Run on a disposable server with two
characters and record pass/fail for each line.

- [ ] List a single item and a full stack; fee and inventory update on screen.
- [ ] Listing gil or an equipped item is not possible; an 8th listing is refused with the normal message.
- [ ] Buy at the asking price and above it; the gil taken equals the bid.
- [ ] Bid too low, bid with a full inventory, bid for an owned rare item: normal refusal messages.
- [ ] Sale history shows completed sales only.
- [ ] Cancel a listing; the item returns once.
- [ ] Seller receives the gil in the delivery box once.
- [ ] Paging on: `!ahpage 2`, cancel on page 2 cancels the item shown, refresh is possible after 1.5 s.
- [ ] Paging on: list an item, reopen, the list is correct.
- [ ] Ledger status messages are readable in the chat log.
- [ ] Zone and log out and back in after trading; nothing is duplicated or missing.
