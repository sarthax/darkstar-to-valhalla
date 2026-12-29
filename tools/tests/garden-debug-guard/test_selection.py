#!/usr/bin/env python3
"""Offline synthetic tests for gardenutils::SelectDebugTargets (sarthax#60 / GARD-09).

Source mapping (reconcile against the server commit that lands this harness):
  LOC_MOGSAFE  = 1, LOC_MOGSAFE2 = 9, MAX_CONTAINER_SIZE = 120
    -> src/map/item_container.h
  SelectDebugTargets / IsReadOnlyGardenAction / DebugCommand guard
    -> src/map/utils/gardenutils.cpp
  Lua binding gardenDebug(action, value, slot, container)
    -> src/map/lua/lua_baseentity.cpp
  Command surface !garden ... {slot} {container}
    -> scripts/commands/garden.lua

These tests exercise the pure selection policy only (no CharEntity, DB, or packets).
"""

from __future__ import annotations

LOC_MOGSAFE = 1
LOC_MOGSAFE2 = 9
MAX_CONTAINER_SIZE = 120

READ_ONLY = {"info", "results"}


def select_debug_targets(candidates, action, slot_filter, container_filter):
    """Mirror of gardenutils::SelectDebugTargets. Returns (error_or_None, selected)."""
    selected = []

    if container_filter >= 0 and container_filter not in (LOC_MOGSAFE, LOC_MOGSAFE2):
        return "invalid container: use 1 (Mog Safe) or 9 (Mog Safe 2)", []
    if slot_filter >= 0 and slot_filter > MAX_CONTAINER_SIZE:
        return "invalid slot: out of bounds", []

    for container_id, slot_id in candidates:
        if container_id not in (LOC_MOGSAFE, LOC_MOGSAFE2):
            continue
        if container_filter >= 0 and container_filter != container_id:
            continue
        if slot_filter >= 0 and slot_filter != slot_id:
            continue
        selected.append((container_id, slot_id))

    if action not in READ_ONLY and slot_filter >= 0 and container_filter < 0:
        if len(selected) > 1:
            return (
                "ambiguous slot: pots exist in more than one Safe; pass container (1 or 9) with the slot",
                [],
            )

    if not selected:
        return (
            "no flowerpot found in Mog Safe / Safe 2 (or slot/container filter matched nothing)",
            [],
        )
    return None, selected


def assert_case(name, candidates, action, slot, container, expect_error_substr, expect_selected):
    err, selected = select_debug_targets(candidates, action, slot, container)
    if expect_error_substr is None:
        assert err is None, f"{name}: unexpected error {err!r}"
        assert selected == expect_selected, f"{name}: selected={selected!r} expected={expect_selected!r}"
    else:
        assert err is not None and expect_error_substr in err, f"{name}: err={err!r}"
        assert selected == [], f"{name}: expected no selection on error, got {selected!r}"
    print(f"PASS {name}")


def main():
    two_same_slot = [(LOC_MOGSAFE, 3), (LOC_MOGSAFE2, 3)]
    one_safe = [(LOC_MOGSAFE, 3)]
    two_different_slots = [(LOC_MOGSAFE, 1), (LOC_MOGSAFE2, 2)]

    # Two pots same slot in Safe 1 / Safe 2: mutating slot-only is ambiguous.
    assert_case(
        "ambiguous-mutate-slot-only",
        two_same_slot,
        "mature",
        3,
        -1,
        "ambiguous slot",
        None,
    )
    # Same setup: info may still list both (read-only).
    assert_case(
        "info-lists-both-safes",
        two_same_slot,
        "info",
        3,
        -1,
        None,
        two_same_slot,
    )
    # Disambiguate with container.
    assert_case(
        "mutate-with-container",
        two_same_slot,
        "mature",
        3,
        LOC_MOGSAFE2,
        None,
        [(LOC_MOGSAFE2, 3)],
    )
    # One safe pot: legacy slot-only still works.
    assert_case(
        "one-safe-compat",
        one_safe,
        "clean",
        3,
        -1,
        None,
        one_safe,
    )
    # Missing pot.
    assert_case(
        "missing-pot",
        one_safe,
        "clean",
        9,
        -1,
        "no flowerpot found",
        None,
    )
    # Invalid container scope.
    assert_case(
        "invalid-container",
        two_same_slot,
        "clean",
        3,
        0,
        "invalid container",
        None,
    )
    # Invalid slot bounds.
    assert_case(
        "invalid-slot",
        two_same_slot,
        "clean",
        MAX_CONTAINER_SIZE + 1,
        -1,
        "invalid slot",
        None,
    )
    # No filter: bulk mutate still selects every candidate (explicit all-pots mode).
    assert_case(
        "bulk-no-filter",
        two_different_slots,
        "ready",
        -1,
        -1,
        None,
        two_different_slots,
    )
    # Container-only filter is unambiguous even with multiple pots.
    assert_case(
        "container-only",
        two_same_slot + [(LOC_MOGSAFE, 4)],
        "wilt",
        -1,
        LOC_MOGSAFE,
        None,
        [(LOC_MOGSAFE, 3), (LOC_MOGSAFE, 4)],
    )
    # results is read-only: same-slot both safes OK.
    assert_case(
        "results-readonly-both",
        two_same_slot,
        "results",
        3,
        -1,
        None,
        two_same_slot,
    )

    print("PASS all garden-debug-guard selection cases")


if __name__ == "__main__":
    main()
