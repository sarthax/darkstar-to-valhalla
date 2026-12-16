# Auction House Follow-up Roadmap

This roadmap records deferred work; it does not authorize changes outside the
current closeout.

## Current disposition

**Priority (owner decision, 2026-12-14): Auction House is the primary development
priority. Chocobo Raising and Racing development is deferred.**

1. Preserve the pagination candidate (`5e116cea`, tree `0eb0eff8`) and its
   automatic-opening correction as the recommended DSP-reference integration
   base. Revision 3 review documentation: [REVIEW-R3.md](REVIEW-R3.md).
2. Keep the occupancy-reset experiment isolated and disabled. No more client
   restriction experiments are part of this work.
3. **AH-TXN-1A** (issue #90) is the next AH development item. Its R3 managed
   SQL foundation is implemented and disposable-runtime qualified as a
   separate slice (not integrated into gameplay). Gameplay conversion of AH
   operations is a later, separately authorized assignment.
4. Valhalla integration (issue #89/#88 scope): port the six-file delta to the
   target branch, build with CMake on Linux, run the focused test and in-game
   test-server verification. See REVIEW-R3.md section 8 for confirmed target
   facts and the portability checklist.
5. Chocobo Raising and Racing resume only after the AH items above reach their
   own review boundaries, each in its own assignment.

## Deferred work

- **AH gameplay transaction safety (AH-TXN-1A follow-on):** review and implement transactional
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
- **Valhalla integration:** DSP-reference development is accepted for planning; Valhalla developer facts (2026-12-14) are recorded in REVIEW-R3.md.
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

## Backlog additions (2026-12-14)

- **#88 transaction-start/autocommit restoration risk** (REVIEW-R3.md section 7a):
  partial start leaves autocommit off, failed autocommit read restores "off",
  restore result unchecked, post-reconnect statements run on an autocommit
  session, failed and unknown commits indistinguishable, and a duplication
  window with MyISAM `AddItem`. Recorded only; no change made.
- **Listing-limit configuration:** writable pagination bypasses
  `ah_listing_limit` regardless of `ah_unlimited_listings`. Documented; a
  limit-honouring writable mode would be a code change under its own issue.
- **Missing `seller` index** on `auction_house` (performance, #88).

## Auction House transaction roadmap and backlog (updated 2026-12-16)

Canonical AH status. All items are draft PRs on `valhalla`; nothing is merged or deployed, and every switch is off by default.

| Item | State |
|---|---|
| AH-TXN-1A/1B/1C, ah-integration (PR #97), AH-SAFE-1 (#98), AH-EXP-1 (#99) | qualified on disposable stacks |
| AH-BUY-1 (#100) blind-auction purchase with durable obligation | qualified (model adapter) |
| AH-BUY-2 real-server purchase qualification (`docs/slices/ah-buy-2`) | qualified except E2/E3 below |

**Blocking before enabling `ah_purchase_ledger` anywhere**
- AH-GIL-1: funded purchase settlement. Implemented as deferred seller settlement (`docs/slices/ah-gil-1/README.md`), pending review. Residual: the debit is only as durable as MyISAM.
- AH-RECOVERY-1 (was AH-QUAR-1): quarantine inspection and resolution. Operator SQL exists (`sql/slices/ah-gil-1/`); inspection tooling and a way to resolve a stale state 2 of an absent buyer are open.
- AH-PREFLIGHT-1: production engine and schema preflight (`docs/slices/ah-exp-1/DEPLOYMENT-PREREQUISITES.md`; also apply `sql/slices/ah-buy-1/ah_purchase_return.sql`).

**Open**
- AH-SELL-1: reject currency (slot 0) and invalid inventory slots, validate item identity; sell is also not atomic.
- AH-IDX-1: database indexing and scalability (existing-table migration, needs approval).
- AH-PAGE-INTEGRATION-1: unify pagination with the transaction-safe backend (purchase from the paged display is refused by design).
- AH-DBOX-1: delivery-box capacity.
- AH-PERF-1: performance, large listing counts and large expiry backlogs (issue #88).
- AH-MULTIMAP-1: multiple map-server qualification.
- AH-CRASH-1: MariaDB process death and unknown COMMIT on the real server.
- AH-CLIENT-1: retail-client acceptance.
- AH-CANCEL-LEGACY: rows already sold at 0 remain cancelable on the legacy cancel path.
