# Auction House Pagination — Implementation Closeout

## Recommended integration candidate

Use the DSP reference implementation at `5e116cea4bdeb71bb2b004e952692a17230853d3`.
It consists of the published pagination/cancellation candidate
`6de2263737c0a929e0736cc3567462270f91a011` and the subsequent local
automatic-opening correction. The correction keeps Sales Status opening
(`0x05`) distinct from history replay (`0x0A`), so replay cannot implicitly
open the Sales Status screen.

The unsuccessful occupancy-reset experiment is **not** part of this candidate.
Its source history remains at `0de9544c72f01ea1b9bf75014815c8d4be73029f` and
later experiment-handoff commits on
`codex/ah-pagination-hardening-1-review`. Do not remove or transplant those
commits. The experiment's setting is absent from the recommended candidate.

## Implemented behavior

- Server-side listing count is independent of the seven native Sales Status
  slots. Writable pagination permits additional listings; the seven-slot
  native layout is used as the page size.
- Operator chat commands `!ahnext`, `!ahprev`, and `!ahpage N` navigate pages.
  Page selection is retained, navigation wraps at either end, and direct page
  jumps clamp to the last available page.
- Pagination refreshes use a 1.5-second cooldown.
- The per-character page cache stores the exact database listing row identity.
  Cancellation eligibility is armed independently for each displayed slot and
  consumed against that identity. Cache invalidation, stale-page refusal, and
  clearing of unused slots on partial pages are covered by offline regression
  tests.
- AH packet diagnostics are gated by `ah_trace`; they are not unconditional
  production logging.
- Sales Status opening is separated from history replay to prevent the
  previously reported automatic-opening behavior.

These are DSP-reference source behaviors, not a claim of deployed Valhalla
compatibility. The configured listing limit and pagination/write gates still
need to be reviewed against the target deployment before integration.

## Qualification record

- **Offline qualification:** focused `auction_display_test.cpp` regression run
  and Release x64 map-server build passed for the code candidate. Exact outputs,
  hashes, and resource/cleanup accounting are in `COORDINATION.md`.
- **Isolated manual qualification (owner-reported):** automatic Sales Status
  opening correction passed; pagination and cancellation passed in the
  occupancy-reset pass. These observations do not establish live production
  qualification or successful unlimited repeated selling.
- **Unresolved:** entering Sales Status can leave Sell blocked; closing and
  reopening the AH did not clear it, while zoning did. The client may reject a
  further attempt before sending a server request; no client packet capture or
  client source/DAT validation establishes the exact cause or message.
- **Occupancy reset:** the attempted empty-parcel reset did not restore selling
  according to the owner. It is not a qualified native client-state reset and
  must remain excluded/default-off. Preserve its source and experiment
  evidence; do not conduct further restriction experiments in this work.
- **Not qualified:** production/live deployment, transaction safety under
  failures/concurrency, large-list performance, native navigation controls,
  and target Valhalla build compatibility.

## Integration boundary

Development may continue against the DSP reference implementation without
waiting for Valhalla developer feedback. For a future Valhalla integration,
first identify concrete source/config/API differences, review affected
conflict-prone packet/map seams, port only necessary changes, and run the
target branch's focused tests and Release x64 build. Do not claim deployment
compatibility until that integration review and target validation are complete.

See [REVIEW-R3.md](REVIEW-R3.md) for the Revision 3 review package narrative (Valhalla facts, config corrections, #88 risks), [ROADMAP.md](ROADMAP.md) for deferred work and sequencing, and
[COORDINATION.md](COORDINATION.md) for commit identities and qualification
receipts.
