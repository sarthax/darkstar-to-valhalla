"""Emit six lines of decrypted fixture hex; never opens a network connection."""

from pathlib import Path

from serialize import serialize


SIMULATOR = Path(__file__).resolve().parent.parent / "chocobo-racing-sim" / "sim.lua"


def synthetic_race(seed=17, count=8):
    from lupa.luajit21 import LuaRuntime

    lua = LuaRuntime()
    simulator = lua.globals().dofile(SIMULATOR.as_posix())
    result = simulator.run(simulator.synthetic(seed, count))
    birds = []
    sections = []
    for lane in range(1, count + 1):
        bird = result.chocobos[lane]
        birds.append({
            "stats": {stat: bird.stats[stat] for stat in ("str", "end", "dsc", "rcp")},
            **{key: bird[key] for key in ("orders", "item", "ability1", "ability2", "weather")},
            # Experimental enum values: Easygoing, male, yellow, Hume male jockey.
            "temperament": 0, "gender": 0, "color": 0, "size": 1,
        })
    for index in range(1, 33):
        section = result.sections[index]
        sections.append({
            key: [section[key][lane] for lane in range(1, count + 1)] for key in ("from", "to")
        })
        if section.trigger is not None:
            sections[-1]["trigger"] = dict(section.trigger.items())
    return {
        "weather": result.weather, "chocobos": birds, "sections": sections,
        "places": [result.places[lane] for lane in range(1, count + 1)],
    }


if __name__ == "__main__":
    for packet in serialize(synthetic_race(), counter=0):
        print(packet.hex())
