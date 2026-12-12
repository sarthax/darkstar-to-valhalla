"""Synthetic qualification; literal byte expectations are derived from pinned offsets."""

import unittest

from decode import decode, validate_exchange
from serialize import serialize
from synthetic_exchange import synthetic_race


def literal_race():
    bird = dict(orders=2, item=6, stats={"str": 0, "end": 255, "dsc": 32, "rcp": 31},
                ability1=1, ability2=2, temperament=3, weather=2, gender=1, color=4, size=7)
    sections = [{"from": [8, 8], "to": [8, 8]} for _ in range(32)]
    sections[0]["trigger"] = {"type": 0x20, "targets": 2}
    sections[16]["trigger"] = {"type": 5, "user": 1, "targets": 2, "param": 0xFE}
    return {"weather": 6, "chocobos": [bird, dict(bird, item=0)], "sections": sections, "places": [1, 0]}


class SerializerTests(unittest.TestCase):
    def test_literal_full_frames(self):
        self.assertEqual(serialize(literal_race(), counter=3, sync=0x1234), (
            bytes.fromhex("69 64 34 12 01 00 08 00 C2 00 00 00 03 00 00 80") + bytes(184),
            bytes.fromhex("69 64 34 12 02 00 18 00"
                          " 62 00 00 00 00 FF 20 1F 00 42 26 79"
                          " 02 00 00 00 00 FF 20 1F 00 42 26 79") + bytes(168),
            bytes.fromhex("69 64 34 12 03 00 C0 00 88 00 00 00 88 00 00 00 00 02 00 20")
            + bytes.fromhex("88 00 00 00 88 00 00 00 00 00 00 00") * 15,
            bytes.fromhex("69 64 34 12 03 10 C0 00 88 00 00 00 88 00 00 00 01 02 FE 05")
            + bytes.fromhex("88 00 00 00 88 00 00 00 00 00 00 00") * 15,
            bytes.fromhex("69 64 34 12 04 00 04 00 01 00 00 00") + bytes(188),
            bytes.fromhex("69 64 34 12 05") + bytes(195),
        ))

    def test_simulator_adapter_all_counts(self):
        for count in range(1, 9):
            with self.subTest(count=count):
                race = synthetic_race(17, count)
                packets = serialize(race, counter=2)
                self.assertEqual(validate_exchange(packets),
                                 {"entrants": count, "sections": 32, "places": race["places"]})
                self.assertEqual(decode(packets[2])["sections"][0]["from"][:count], [8] * count)
                self.assertEqual(decode(packets[1])["racers"][0]["stats"]["str"]["raw"],
                                 race["chocobos"][0]["stats"]["str"])

    def test_deterministic_fixture_and_changed_seed(self):
        first = serialize(synthetic_race(), counter=0)
        self.assertEqual(first, serialize(synthetic_race(), counter=0))
        self.assertNotEqual(first[2:4], serialize(synthetic_race(18), counter=0)[2:4])

    def test_rejects_invalid_input_and_overflow(self):
        cases = [
            lambda r: r.update(weather=7),
            lambda r: r.update(chocobos=[]),
            lambda r: r["chocobos"].extend(r["chocobos"] * 4),
            lambda r: r["chocobos"][0]["stats"].update(str=256),
            lambda r: r["chocobos"][0]["stats"].update(dsc=True),
            lambda r: r["chocobos"][0].update(ability1=16),
            lambda r: r["chocobos"][0].update(size=8),
            lambda r: r["chocobos"][0].update(item=-1),
            lambda r: r["sections"].pop(),
            lambda r: r["sections"][0].update(to=[8]),
            lambda r: r["sections"][0].update(to=[8, 16]),
            lambda r: r["sections"][0].update(to=[8, 9]),
            lambda r: r["sections"][0]["trigger"].update(targets=4),
            lambda r: r["sections"][0]["trigger"].update(param=256),
            lambda r: r["sections"][0]["trigger"].update(type=255),
            lambda r: r.update(places=[0, 0]),
        ]
        for index, mutate in enumerate(cases):
            with self.subTest(index=index), self.assertRaises(ValueError):
                race = literal_race()
                mutate(race)
                serialize(race, counter=0)
        for args in ({"counter": 4}, {"counter": 0, "sync": 65536}):
            with self.subTest(args=args), self.assertRaises(ValueError):
                serialize(literal_race(), **args)


if __name__ == "__main__":
    unittest.main()
