import unittest

from decode import decode, validate_exchange


# Synthetic fixtures only. These fixed byte patterns are not capture evidence.
HEADER = bytes.fromhex("69 64 34 12")


def fixture(mode_header, body=b""):
    return (HEADER + mode_header + body).ljust(200, b"\0")


def exchange(count):
    sections = bytes.fromhex("10 32 54 76 10 32 54 76 01 02 E3 99") * 16
    return [
        fixture(bytes.fromhex("01 00 08 00"), bytes((32 + count, 0, 0, 0, 2, 0, 0, 128))),
        fixture(bytes((2, 0, 12 * count, 0)), b"\0" * 12 * count),
        fixture(bytes.fromhex("03 00 C0 00"), sections),
        fixture(bytes.fromhex("03 10 C0 00"), sections),
        fixture(bytes.fromhex("04 00 04 00 10 32 54 76")),
        fixture(bytes.fromhex("05 FF EE DD")),
    ]


class DecoderTests(unittest.TestCase):
    def test_synthetic_field_count_and_full_exchange(self):
        for count in range(1, 9):
            with self.subTest(count=count):
                self.assertEqual(validate_exchange(exchange(count)),
                                 {"entrants": count, "sections": 32, "places": list(range(count))})

    def test_stat_bits_appearance_and_padding(self):
        sample = bytes.fromhex("02 00 0C A5 62 DE AD BE FF 20 01 BF 00 02 00 90")
        packet = fixture(sample)[:-1] + b"\xA9"
        decoded = decode(packet)
        self.assertEqual(decoded["sync"], 0x1234)
        self.assertEqual(decoded["reserved"], 0xA5)
        self.assertTrue(decoded["tail"].endswith("a9"))
        self.assertEqual(decoded["raw_hex"], packet.hex())
        bird = decoded["racers"][0]
        self.assertEqual((bird["orders"], bird["item"], bird["reserved"]), (2, 6, "deadbe"))
        self.assertEqual(bird["stats"]["str"], {"raw": 255, "rank": 7, "rp_bits": 15, "trait": 1})
        self.assertEqual(bird["stats"]["rcp"], {"raw": 191, "rank": 5, "rp_bits": 31})
        self.assertEqual((bird["abilities"], bird["jockey_size"], bird["unknown_high_bit"]), ([1, 0], 1, 1))

    def test_low_nibble_first_and_unknown_trigger_retained(self):
        section = decode(exchange(8)[2])["sections"][0]
        self.assertEqual(section["from"], list(range(8)))
        self.assertEqual(section["trigger"], {"user": 1, "targets": 2, "param": 0xE3, "type": 0x99})
        end = exchange(8)[-1]
        self.assertEqual(decode(end)["raw_hex"], end.hex())

    def test_malformed_packets(self):
        invalid = {
            "truncated": exchange(8)[0][:-1],
            "extra": exchange(8)[0] + b"\0",
            "wrong id": b"\x68" + exchange(8)[0][1:],
            "wrong frame length": b"\x69\x62" + exchange(8)[0][2:],
            "unknown mode": fixture(bytes.fromhex("09 00 00 00")),
            "too many lanes": fixture(bytes.fromhex("01 00 08 00 29 00 00 00")),
            "partial entrant": fixture(bytes.fromhex("02 00 0D 00")),
            "bad chunk index": fixture(bytes.fromhex("03 11 0C 00")),
            "oversized chunk": fixture(bytes.fromhex("03 00 CC 00")),
            "bad result size": fixture(bytes.fromhex("04 00 05 00")),
        }
        for case, packet in invalid.items():
            with self.subTest(case=case), self.assertRaises(ValueError):
                decode(packet)

    def test_partial_chunk_decodes_but_full_demo_rejects_it(self):
        packets = exchange(8)
        packets[3] = fixture(bytes.fromhex("03 10 0C 00"))
        self.assertEqual(len(decode(packets[3])["sections"]), 1)
        with self.assertRaisesRegex(ValueError, "full chunks"):
            validate_exchange(packets)

    def test_rejects_cross_packet_inconsistencies(self):
        for index, replacement, reason in (
            (1, exchange(4)[1], "field count"),
            (3, exchange(8)[2], "full chunks"),
            (3, fixture(bytes.fromhex("03 10 C0 00")), "adjacent sections"),
            (4, fixture(bytes.fromhex("04 00 04 00")), "finishing places"),
            (5, exchange(8)[0], "mode order"),
        ):
            with self.subTest(reason=reason), self.assertRaisesRegex(ValueError, reason):
                packets = exchange(8)
                packets[index] = replacement
                validate_exchange(packets)


if __name__ == "__main__":
    unittest.main()
