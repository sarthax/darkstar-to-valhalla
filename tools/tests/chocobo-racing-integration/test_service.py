"""Offline production-Lua service and codec checks; no SQL connections."""
from pathlib import Path
import argparse
import hashlib
import hmac
import subprocess

from lupa.luajit21 import LuaRuntime

ROOT = Path(__file__).resolve().parents[3]


def runtime():
    lua = LuaRuntime(unpack_returned_tuples=True)
    lua.execute("function cqr_dofile(path) return dofile(path) end")
    return lua


def test_codec_roundtrip_and_rejects_corruption():
    lua = runtime()
    lua.execute("""
        chocoboRacingSign = function(payload) return string.rep('s', 32) end
        chocoboRacingVerify = function(payload, signature)
            return signature == string.rep('s', 32)
        end
    """)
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


def test_enabled_service_requires_every_durable_repository_capability():
    lua = runtime()
    lua.globals().service_path = (ROOT / "scripts/globals/chocobo_racing/service.lua").as_posix()
    service = lua.eval("dofile(service_path)")
    config = lua.table_from({
        "enabled": True, "period": 900, "epochOffset": 1848287,
        "registrationOpen": 23, "registrationClose": 29, "bettingClose": 47,
        "bettingCloseNotice": 53, "start": 359, "finish": 555,
        "fieldSeed": 7531, "simulatorSeed": 23197,
    })
    clock = lua.eval("function() return 0 end")
    partial = lua.table_from({"load": lambda key: None})
    try:
        service.new(config, partial, clock, None)
    except Exception:
        pass
    else:
        raise AssertionError("enabled scheduler accepted an incomplete repository")

    repository = lua.eval("""function()
        return {
            load=function() end, publish=function() end, claim=function() end,
            commit=function() end, finish=function() end, due=function() end,
            watermark=function() end, observe=function() end, checkpoint=function() end
        }
    end""")()
    instance = service.new(config, repository, clock, None)
    assert instance.enabled is True
    instance.close()


def test_native_hmac(probe):
    cases = [
        (bytes(range(32)), b""),
        (bytes(range(32)), b"\x00\xffpayload\x00with\x00nuls"),
        (bytes((255 - i) for i in range(64)), bytes(range(256)) * 32),
    ]
    domain = b"offline-circuit-record-v1\0"
    for key, payload in cases:
        encoded_key = key.hex()
        encoded_payload = payload.hex()
        actual = subprocess.run(
            [probe, "sign", encoded_key, encoded_payload],
            check=True, capture_output=True, text=True,
        ).stdout.strip()
        expected = hmac.new(key, domain + payload, hashlib.sha256).hexdigest()
        assert actual == expected, (actual, expected)
        assert subprocess.run(
            [probe, "verify", encoded_key, encoded_payload, actual],
            check=True, capture_output=True, text=True,
        ).stdout.strip() == "1"

        tampered = bytes([payload[0] ^ 1]) + payload[1:] if payload else b"\x01"
        assert subprocess.run(
            [probe, "verify", encoded_key, tampered.hex(), actual],
            check=True, capture_output=True, text=True,
        ).stdout.strip() == "0"
        assert subprocess.run(
            [probe, "verify", encoded_key, encoded_payload, actual[:-2] + "00"],
            check=True, capture_output=True, text=True,
        ).stdout.strip() == "0"

    short = subprocess.run(
        [probe, "sign", b"too short".hex(), b"payload".hex()],
        capture_output=True,
    )
    assert short.returncode != 0


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--native-probe", type=Path,
                        default=ROOT.parent.parent / "tmp/chocobo-racing-native-codec/chocobo-racing-codec-probe.exe")
    args = parser.parse_args()
    test_codec_roundtrip_and_rejects_corruption()
    test_disabled_service_and_invalid_config_are_closed()
    test_enabled_service_requires_every_durable_repository_capability()
    if not args.native_probe.is_file():
        raise SystemExit(
            f"native codec probe missing: build tools/tests/chocobo-racing-integration/codec_probe.vcxproj "
            "Release|x64 first"
        )
    test_native_hmac(str(args.native_probe))
    print("PASS Lua codec, native HMAC compatibility/tamper, "
          "disabled/config, and repository-capability checks")
