#!/usr/bin/env bash
set -euo pipefail
device=${1:?expected pebble or toy}
action=${2:-check}
case "$device" in
  toy|pebble) ;;
  *) echo "unknown device: $device" >&2; exit 2 ;;
esac
here=$(cd "$(dirname "$0")" && pwd)
config=${device^}DefaultConfig
rtl="$PWD/examples/designs/$device/output/sims/device/$device/$config/arch/verilog/BBSimHarness"
out="$PWD/.fpga/build/$device"
[[ -f "$rtl/FpgaTop.sv" && -f "$rtl/filelist.f" ]] || { echo "missing FPGA RTL in $rtl" >&2; exit 1; }
mkdir -p "$out"
case "$action" in
  check)
    if [[ -n "${REFERENCE_ROOT:-}" ]]; then
      reference="$REFERENCE_ROOT/examples/designs/$device/output/sims/device/$device/$config"
      python3 "$here/compare.py" "$device" "$reference" "$rtl/../../.." >"$out/compare.json"
      cat "$out/compare.json"
    fi
    iverilog -g2012 -DSYNTHESIS -s tb_console -o "$out/console.vvp" \
      "$rtl/SystemControl.sv" "$here/tb_console.sv"
    vvp "$out/console.vvp"
    cd "$rtl"
    verilator --lint-only --top-module FpgaTop -DSYNTHESIS -DBUCKYBALL_DISABLE_DPI \
      -Wno-fatal -I. -f filelist.f >"$out/verilator.log" 2>&1 || {
      tail -60 "$out/verilator.log" >&2; exit 1;
    }
    tail -3 "$out/verilator.log"
    ;;
  rtl|synth)
    cd "$out"
    "${VIVADO:-vivado}" -mode batch -source "$here/synth.tcl" -tclargs \
      "$rtl" "${FPGA_PART:?set FPGA_PART to a Vivado part}" "$out/$action" "${PERIOD_NS:-10.0}" "$action"
    ;;
  *) echo "unknown action: $action" >&2; exit 2 ;;
esac
