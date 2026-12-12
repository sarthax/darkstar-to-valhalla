"""Experimental offline writer for pinned LSB's complete 0x069 exchange."""

import struct


def unsigned(value, maximum, field):
    if type(value) is not int or not 0 <= value <= maximum:
        raise ValueError(f"{field} must be an integer in [0, {maximum}]")
    return value


def nibble_bytes(values, count):
    if len(values) != count:
        raise ValueError("lane array length does not match entrant count")
    lanes = [unsigned(value, 15, "lane nibble") for value in values]
    lanes.extend([0] * (8 - count))
    return bytes(lanes[i] | lanes[i + 1] << 4 for i in range(0, 8, 2))


def entrant_bytes(bird):
    orders = unsigned(bird["orders"], 2, "orders")
    item = unsigned(bird["item"], 9, "item")
    stats = bytes(unsigned(bird["stats"][stat], 255, stat) for stat in ("str", "end", "dsc", "rcp"))
    # Source defaults: DNA, leading pad and the high unknown bit are zero.
    appearance = 0
    for field, maximum, offset in (
        ("ability1", 6, 9), ("ability2", 6, 13), ("temperament", 7, 17),
        ("weather", 10, 20), ("gender", 1, 24), ("color", 7, 25), ("size", 7, 28),
    ):
        appearance |= unsigned(bird[field], maximum, field) << offset
    return bytes((orders | item << 4, 0, 0, 0)) + stats + struct.pack("<I", appearance)


def section_bytes(section, count):
    packed = nibble_bytes(section["from"], count) + nibble_bytes(section["to"], count)
    trigger = section.get("trigger")
    if trigger is None:
        return packed + bytes(4)
    mask = (1 << count) - 1
    kind = unsigned(trigger["type"], 255, "trigger type")
    if kind not in {*range(10), 0x20, 0x21}:
        raise ValueError("unsupported trigger type")
    return packed + bytes((
        unsigned(trigger.get("user", 0), mask, "user mask"),
        unsigned(trigger.get("targets", 0), mask, "target mask"),
        unsigned(trigger.get("param", 0), 255, "raw auxiliary byte"),
        kind,
    ))


def frame(mode, sync, payload=b"", index=0):
    return (struct.pack("<HHBBBB", 0x6469, sync, mode, index, len(payload), 0) + payload).ljust(200, b"\0")


def serialize(race, *, counter, sync=0):
    """Return six fixed-size decrypted frames, with offline-only sync default 0."""
    sync = unsigned(sync, 65535, "sync")
    counter = unsigned(counter, 3, "counter")
    weather = unsigned(race["weather"], 6, "race weather")
    if weather not in (1, 6):
        raise ValueError("expected Sunshine or Rain")
    count = len(race["chocobos"])
    if not 1 <= count <= 8:
        raise ValueError("expected 1–8 racers")
    field = b"".join(map(entrant_bytes, race["chocobos"]))
    sections = race["sections"]
    if len(sections) != 32:
        raise ValueError("expected 32 sections")
    keyframes = [section_bytes(section, count) for section in sections]
    for left, right in zip(keyframes, keyframes[1:]):
        if left[4:8] != right[:4]:
            raise ValueError("adjacent keyframes disagree")
    places = race["places"]
    result = nibble_bytes(places, count)
    if sorted(places) != list(range(count)):
        raise ValueError("places must be a zero-based permutation")
    return (
        frame(1, sync, struct.pack("<II", weather << 5 | count, 0x80000000 | counter)),
        frame(2, sync, field),
        frame(3, sync, b"".join(keyframes[:16])),
        frame(3, sync, b"".join(keyframes[16:]), index=16),
        frame(4, sync, result),
        frame(5, sync),
    )
