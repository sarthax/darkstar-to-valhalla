"""Offline production-Lua service and codec checks; no SQL connections."""
from pathlib import Path

from lupa.luajit21 import LuaRuntime

ROOT = Path(__file__).resolve().parents[3]


def runtime():
    lua = LuaRuntime(unpack_returned_tuples=True)
    lua.execute("function cqr_dofile(path) return dofile(path) end")
    return lua


def test_codec_roundtrip_and_rejects_corruption():
    lua = runtime()
    lua.globals().codec_path = (ROOT / "scripts/globals/chocobo_racing/codec.lua").as_posix()
    codec = lua.eval("dofile(codec_path)")
    value = lua.table_from({"text": "race", "number": 42, "nested": lua.table_from({1: True})})
    encoded = codec.encode(value)
    decoded = codec.decode(encoded)
    assert decoded["text"] == "race"
    assert decoded["number"] == 42
    assert decoded["nested"][1] is True
    for invalid in ("", "CQR1?", "CQR1M\xff\xff\xff\xff", encoded + "x"):
        try:
            codec.decode(invalid)
        except Exception:
            pass
        else:
            raise AssertionError(f"accepted invalid codec input: {invalid!r}")


def test_disabled_service_and_invalid_config_are_closed():
    lua = runtime()
    lua.globals().service_path = (ROOT / "scripts/globals/chocobo_racing/service.lua").as_posix()
    service = lua.eval("dofile(service_path)")
    config = lua.table_from({
        "enabled": False, "period": 900, "epochOffset": 1848287,
        "registrationOpen": 23, "registrationClose": 29, "bettingClose": 47,
        "bettingCloseNotice": 53, "start": 359, "finish": 555,
        "fieldSeed": 7531, "simulatorSeed": 23197,
    })
    calls = {"clock": 0}

    def clock():
        calls["clock"] += 1
        return 0

    instance = service.new(config, None, clock, None)
    assert instance.enabled is False
    assert len(instance.tick()) == 0
    assert instance.getRace(0) is None
    assert instance.getResult(0) is None
    assert calls["clock"] == 0
    config["finish"] = 359
    try:
        service.validate(config)
    except Exception:
        pass
    else:
        raise AssertionError("invalid schedule configuration accepted")


if __name__ == "__main__":
    test_codec_roundtrip_and_rejects_corruption()
    test_disabled_service_and_invalid_config_are_closed()
    print("PASS Lua codec and disabled/config service checks")
