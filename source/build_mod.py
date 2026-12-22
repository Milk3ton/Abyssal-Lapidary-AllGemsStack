#!/usr/bin/env python3
"""Rebuild the AllGemsStack mod from the original legacy assets.

Inputs (inside ModProject):
  _work/legacy_original/GCMC/...   Original files extracted from the game with retoc.
  _tools/retoc/retoc.exe           retoc v0.1.5 (x86_64-pc-windows-msvc).

Output:
  dist/GCMC-AllGemsStack-v1.0.2/GCMC-AllGemsStack_P.{utoc,ucas,pak}

The original game directory is never written to by this script.
"""

from __future__ import annotations

import hashlib
import json
import shutil
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
PROJ = HERE.parent
ORIG = PROJ / "_work" / "legacy_original"
STAGE = PROJ / "_work" / "legacy_patched"
RETOC = PROJ / "_tools" / "retoc" / "retoc.exe"
DIST = PROJ / "dist" / "GCMC-AllGemsStack-v1.0.2"

REL_JEWELRY = Path("GCMC/Content/AGCMC/OreAndGem/Adornment/BP_JewelryActor")
REL_CHARACTER = Path("GCMC/Content/AGCMC/CharacterAndItem/BP_CharacterSubsystem")

EXPECTED_ORIGINAL = {
    REL_JEWELRY.with_suffix(".uasset"): "a9adb96f08dc3d312aa6ea7f5591988611d72c9b30a16e4da47033305cbc8273",
    REL_JEWELRY.with_suffix(".uexp"): "eeaf4679181abdc049bad94055019191a85cfd7acf317b6d135694f47b2a790e",
    REL_CHARACTER.with_suffix(".uasset"): "cb3c44e17728c43ecaec68727adcbdb3dfb395388b5033cbec70f0c0b43c41fd",
    REL_CHARACTER.with_suffix(".uexp"): "d64571611e88b4c12ba02f5b242a675725144ccf1ac9fb8716f7a2599dd2e0da",
}

EXPECTED_PATCHED = {
    REL_JEWELRY.with_suffix(".uexp"): "020bad21dc6486c48bad0ecb20f0d7734fcd37a1c156d30bb21206be48b6fbbc",
    REL_CHARACTER.with_suffix(".uexp"): "2fc83197f54e92251853c435fe29c35d9ca6ebf018f3696cbd0d45e34b59d8c5",
}


def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def require(condition: bool, message: str) -> None:
    if not condition:
        raise SystemExit("ERROR: " + message)


def swap(data: bytearray, offset: int, old: bytes, new: bytes, label: str) -> None:
    require(len(old) == len(new), label + ": replacement must keep byte length")
    require(data[offset:offset + len(old)] == old,
            f"{label}: unexpected original bytes at {offset}: {bytes(data[offset:offset + len(old)]).hex()}")
    require(data.count(old) == 1, f"{label}: original byte pattern is not unique")
    data[offset:offset + len(old)] = new


def main() -> int:
    if not RETOC.is_file():
        raise SystemExit("retoc.exe not found: " + str(RETOC))
    if not ORIG.is_dir():
        raise SystemExit("legacy_original not found: " + str(ORIG))

    for rel, expected in EXPECTED_ORIGINAL.items():
        got = sha256((ORIG / rel).read_bytes())
        require(got == expected, f"unexpected original asset: {rel} sha256={got}")

    if STAGE.exists():
        shutil.rmtree(STAGE)
    STAGE.mkdir(parents=True)
    shutil.copytree(ORIG / "GCMC", STAGE / "GCMC")

    # 1. BP_JewelryActor::RebuildMainGem
    #    JumpIfNot(IsEmpty) target 688 -> 560. Every non-imitation gem is now appended
    #    to FunctionalGemItemData; the old compare/clear/keep-best block is unreachable.
    p1 = STAGE / REL_JEWELRY.with_suffix(".uexp")
    d = bytearray(p1.read_bytes())
    swap(d, 76460, bytes.fromhex("07 B0 02 00 00"), bytes.fromhex("07 30 02 00 00"),
         "RebuildMainGem JumpIfNot 688->560")
    p1.write_bytes(d)

    # 2. BP_CharacterSubsystem::ApplyAdornmentItemModifiers
    #    The "i == 0" guard calls EqualEqual_IntInt (import #-235). Retarget just that
    #    EX_CallMath StackNode to GreaterEqual_IntInt (import #-243), so the condition
    #    becomes "i >= 0", which is always true for the non-negative loop index.
    #    Structure and lengths stay identical; no opcode or bytecode grammar is changed.
    p2 = STAGE / REL_CHARACTER.with_suffix(".uexp")
    d = bytearray(p2.read_bytes())
    require(d[29418] == 0x68, "ApplyAdornmentItemModifiers: EX_CallMath token not found")
    require(d[29419:29423] == bytes.fromhex("15 ff ff ff"),
            "ApplyAdornmentItemModifiers: EqualEqual_IntInt StackNode not found")
    require(d[29063:36000].count(bytes.fromhex("15 ff ff ff")) == 1,
            "ApplyAdornmentItemModifiers: EqualEqual_IntInt StackNode is not unique")
    d[29419:29423] = bytes.fromhex("0d ff ff ff")

    # 3. In the same function: bSelectMax = CallFunc_Map_Find_Value.bSelectMax
    #    Keep the original 34-byte StructMemberContext expression intact and only
    #    retarget its property name: NameMap index 65 (bSelectMax) -> 54
    #    (bDestroyNextDay). bDestroyNextDay is false on all 90 entries of
    #    DT_MineralModifiers, so bSelectMax is assigned false; the bytecode grammar,
    #    expression boundaries and byte lengths are unchanged.
    require(d[30827] == 0x14, "bSelectMax: EX_LetBool not found")
    require(d[30828] == 0x42 and d[30829:30833] == (1).to_bytes(4, "little")
            and d[30833:30837] == (65).to_bytes(4, "little"),
            "bSelectMax: unexpected LHS")
    require(d[30862] == 0x42 and d[30863:30867] == (1).to_bytes(4, "little")
            and d[30867:30871] == (65).to_bytes(4, "little")
            and d[30875:30879] == bytes.fromhex("22 fe ff ff")
            and d[30879] == 0x00 and d[30880:30884] == (1).to_bytes(4, "little")
            and d[30884:30888] == (195).to_bytes(4, "little"),
            "bSelectMax: unexpected RHS StructMemberContext")
    d[30867:30871] = (54).to_bytes(4, "little")
    p2.write_bytes(d)

    for rel, expected in EXPECTED_PATCHED.items():
        got = sha256((STAGE / rel).read_bytes())
        require(got == expected, f"patched asset hash mismatch: {rel} sha256={got}")

    DIST.mkdir(parents=True, exist_ok=True)
    for ext in (".utoc", ".ucas", ".pak"):
        target = DIST / ("GCMC-AllGemsStack_P" + ext)
        if target.exists():
            target.unlink()

    out_utoc = DIST / "GCMC-AllGemsStack_P.utoc"
    print("Repacking with retoc...")
    subprocess.run([str(RETOC), "to-zen", str(STAGE), str(out_utoc), "--version", "UE5_7"], check=True)
    subprocess.run([str(RETOC), "verify", str(out_utoc)], check=True)

    record = {
        "legacy_uexp_sha256": {
            "original": {str(k).replace("\\", "/"): v for k, v in EXPECTED_ORIGINAL.items()},
            "patched": {str(k).replace("\\", "/"): v for k, v in EXPECTED_PATCHED.items()},
        },
        "edits": [
            {"file": "GCMC/Content/AGCMC/OreAndGem/Adornment/BP_JewelryActor.uexp",
             "function": "RebuildMainGem", "offset": 76460,
             "original_hex": "07b0020000", "patched_hex": "0730020000",
             "description": "JumpIfNot target 688 -> 560; append every non-imitation gem."},
            {"file": "GCMC/Content/AGCMC/CharacterAndItem/BP_CharacterSubsystem.uexp",
             "function": "ApplyAdornmentItemModifiers", "offset": 29419,
             "original_hex": "15ffffff", "patched_hex": "0dffffff",
             "description": "CallMath StackNode EqualEqual_IntInt (#-235) -> GreaterEqual_IntInt (#-243); the i==0 guard becomes i>=0 (always true for loop index)."},
            {"file": "GCMC/Content/AGCMC/CharacterAndItem/BP_CharacterSubsystem.uexp",
             "function": "ApplyAdornmentItemModifiers", "offset": 30867,
             "original_hex": "41000000", "patched_hex": "36000000",
             "description": "RHS property name index bSelectMax (65) -> bDestroyNextDay (54), which is false on every DT_MineralModifiers row; bSelectMax is assigned false without changing bytecode structure."}
        ],
        "output": {}
    }
    for ext in (".utoc", ".ucas", ".pak"):
        f = DIST / ("GCMC-AllGemsStack_P" + ext)
        record["output"][f.name] = {"size": f.stat().st_size, "sha256": sha256(f.read_bytes())}
    record_path = DIST / "build-record.json"
    record_path.write_text(json.dumps(record, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print("Built:", out_utoc)
    print(json.dumps(record["output"], indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
