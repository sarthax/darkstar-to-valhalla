"""Read one decrypted S->C packet, or validate a complete pinned-LSB race exchange."""

import argparse
import json
import struct
from pathlib import Path


PACKET_SIZE = 0xC8


def nibbles(data):
    return [value for byte in data for value in (byte & 15, byte >> 4)]


def entrant(data):
    appearance = int.from_bytes(data[8:12], "little")
    stats = {}
    for index, stat in enumerate(("str", "end", "dsc", "rcp")):
        raw = data[4 + index]
        stats[stat] = {"raw": raw, "rank": raw >> 5, "rp_bits": raw & 31}
        if index < 3:
            stats[stat].update(rp_bits=(raw >> 1) & 15, trait=raw & 1)
    return {
        "orders": data[0] & 15, "item": data[0] >> 4,
        "reserved": data[1:4].hex(), "stats": stats,
        "appearance_word": appearance,
        "dna": [(appearance >> shift) & 7 for shift in (0, 3, 6)],
        "abilities": [(appearance >> shift) & 15 for shift in (9, 13)],
        "temperament": (appearance >> 17) & 7,
        "weather_preference": (appearance >> 20) & 15,
        "gender": (appearance >> 24) & 1,
        "color": (appearance >> 25) & 7,
        "jockey_size": (appearance >> 28) & 7,
        "unknown_high_bit": appearance >> 31,
    }


def decode(data):
    if len(data) != PACKET_SIZE:
        raise ValueError("expected exactly 200 bytes, including the common header")
    header, sync = struct.unpack_from("<HH", data)
    if (header & 0x1FF) != 0x069 or (header >> 9) * 4 != PACKET_SIZE:
        raise ValueError("incorrect packet ID or header length")
    mode, index, size, reserved = data[4:8]
    out = {"mode": mode, "sync": sync, "raw_hex": data.hex()}
    if mode == 5:
        return out  # Unlike modes 1–4, all remaining bytes are opaque.
    content = data[8:8 + size]
    out.update(index=index, param_size=size, reserved=reserved, tail=data[8 + size:].hex())
    if mode == 1 and index == 0 and size == 8:
        field, counter = struct.unpack("<II", content)
        count = field & 31
        if not 1 <= count <= 8:
            raise ValueError("entrant count must be 1–8")
        out.update(entrants=count, weather=field >> 5, counter=counter & 3, counter_word=counter)
    elif mode == 2 and index == 0 and 12 <= size <= 96 and size % 12 == 0:
        out["racers"] = [entrant(content[i:i + 12]) for i in range(0, size, 12)]
    elif mode == 3 and index in (0, 16) and 12 <= size <= 192 and size % 12 == 0:
        sections = []
        for i in range(0, size, 12):
            block = content[i:i + 12]
            sections.append({
                "from": nibbles(block[:4]), "to": nibbles(block[4:8]),
                "trigger": dict(zip(("user", "targets", "param", "type"), block[8:])),
            })
        out["sections"] = sections
    elif mode == 4 and size == 4:  # Offset 5 is padding in this subtype.
        out["places"] = nibbles(content)
    else:
        raise ValueError(f"unsupported mode or invalid index/ParamSize: {mode}/{index}/{size}")
    return out


def validate_exchange(packets):
    """Validate the 32-keyframe synthetic-demo profile, not all retail streams."""
    if len(packets) != 6:
        raise ValueError("expected six packets for the full demonstration")
    race, field, first, second, result, end = map(decode, packets)
    if [packet["mode"] for packet in (race, field, first, second, result, end)] != [1, 2, 3, 3, 4, 5]:
        raise ValueError("incorrect mode order")
    count = race["entrants"]
    if len(field["racers"]) != count:
        raise ValueError("field count does not match race header")
    if [first["index"], second["index"]] != [0, 16] or any(
        len(chunk["sections"]) != 16 for chunk in (first, second)
    ):
        raise ValueError("expected full chunks at indices 0 and 16")
    sections = first["sections"] + second["sections"]
    for left, right in zip(sections, sections[1:]):
        if left["to"][:count] != right["from"][:count]:
            raise ValueError("adjacent sections disagree on active lane positions")
    if sorted(result["places"][:count]) != list(range(count)):
        raise ValueError("active finishing places must be unique and in range")
    return {"entrants": count, "sections": len(sections), "places": result["places"][:count]}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--exchange", action="store_true")
    parser.add_argument("--hex", action="store_true", help="input files contain whitespace-separated hex digits")
    parser.add_argument("files", type=Path, nargs="+")
    args = parser.parse_args()
    if len(args.files) != (6 if args.exchange else 1):
        parser.error("provide one packet, or six in wire order with --exchange")
    try:
        packets = []
        for path in args.files:
            with path.open("rb") as source:
                data = source.read(4097 if args.hex else PACKET_SIZE + 1)
            if args.hex and len(data) > 4096:
                raise ValueError("hex packet file exceeds 4096 bytes")
            packets.append(bytes.fromhex(data.decode("ascii")) if args.hex else data)
        print(json.dumps(validate_exchange(packets) if args.exchange else decode(packets[0]), indent=2))
    except (OSError, ValueError) as error:
        parser.error(str(error))


if __name__ == "__main__":
    main()
