# Auction House Follow-up Roadmap

This roadmap records deferred work; it does not authorize changes outside the
current closeout.

## Current disposition

1. Preserve the pagination candidate and automatic-opening correction as the
   recommended DSP-reference integration base.
2. Keep the occupancy-reset experiment isolated and disabled. No more client
   restriction experiments are part of this work.
3. Resume **AH-TXN-1A** as the next AH development item after the pagination
   candidate receives independent offline review.
4. Resume Chocobo development after that review boundary, in its own assignment.

## Deferred work

- **AH-TXN-1A — SQL transaction safety:** review and implement transactional
  safety for AH selling, buying, cancellation, gil, inventory, and listing-row
  changes as specified by that issue. This pagination closeout makes no SQL
  transaction changes. Review failure/rollback behavior and concurrent listing
  changes; do not infer that the current cancellation guard completes this work.
- **Issue #88 — performance qualification:** measure large listing counts,
  query plans/index use, per-page query cost, and contention before making
  performance claims or optimizations.
- **Native navigation controls:** investigate a client-supported native
  navigation UI separately. Current manual `!ahnext`, `!ahprev`, and `!ahpage`
  commands remain the supported navigation interface in this candidate.
- **Zone-session Sell restriction:** the restriction can persist across
  closing/reopening AH and reportedly clears on zoning. Cause, client message,
  and whether a blocked click sends a request remain unresolved. Do not use the
  failed occupancy-reset experiment as a workaround.
- **Valhalla integration:** DSP-reference development is accepted for planning.
  Before any Valhalla deployment claim, compare the target branch's packet
  handler, character state, config, SQL wrapper, command handling, build
  project, and tests; resolve concrete differences and qualify the result on
  that target. Do not add speculative compatibility layers.

## Exit conditions for this roadmap

- Independent offline review accepts the consolidated candidate and its
  qualification receipt.
- AH-TXN-1A can then proceed as a separate scoped assignment.
- Performance and native-control work remain separate until their owners and
  acceptance criteria are defined.
