"""Compare a clean upstream elaboration with the same device's FPGA elaboration."""

import argparse
import hashlib
import json
from pathlib import Path


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def sources(root):
    rtl = root / "arch/verilog/BBSimHarness"
    names = (rtl / "filelist.f").read_text().splitlines()
    paths = [rtl / name for name in names if name.strip()] + list(rtl.rglob("*.svh"))
    if any(not p.is_file() or not p.resolve().is_relative_to(rtl.resolve()) for p in paths):
        raise ValueError("missing or external RTL input")
    return {str(p.relative_to(rtl)): sha(p) for p in paths}


def compare(reference, candidate, device):
    src, dst = sources(reference), sources(candidate)
    removed = set(src) - set(dst)
    added = set(dst) - set(src)
    changed = {p for p in src.keys() & dst.keys() if src[p] != dst[p]}
    allowed = {
        "Controller.sv", "DeviceTop.sv", "SystemControl.sv", "extern_modules.sv",
        "Trace_1.sv" if device == "pebble" else "Trace_2.sv",
    }
    if added != {"FpgaTop.sv"} or changed != allowed or removed != {
        "BBSimDRAM.v", "BBSimHarness.sv", "BdbClkDPI.v", "SCUReadDPI.v",
        "SCUWriteDPI.v", "SimSoc.sv", "TraceDPI.v",
    }:
        raise ValueError(f"unexpected RTL delta: {added=} {changed=} {removed=}")
    design = sha(candidate / "generated/design.pb")
    if design != sha(reference / "generated/design.pb"):
        raise ValueError("device config differs")
    core = "SMatMulBall.sv" if device == "pebble" else "GemminiBall.sv"
    return {
        "device": device,
        "design_pb_sha256": design,
        "same_files_including_headers": len(dst) - len(changed) - len(added),
        "changed": sorted(changed),
        "removed": sorted(removed),
        "added": sorted(added),
        "sha256": {
            key: dst[key] for key in ("FpgaTop.sv", "BootRomLines.sv", core, "PE.sv")
        },
    }


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("device", choices=("pebble", "toy"))
    parser.add_argument("original", type=Path)
    parser.add_argument("fpga", type=Path)
    args = parser.parse_args()
    print(json.dumps(compare(args.original, args.fpga, args.device), indent=2))
