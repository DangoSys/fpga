# PR #10 review and corrections

We reviewed `f20b504` before applying corrections. The review preserved the chip configuration and previous results. It involved no programming or Flash changes. Earlier bitstreams predate the RTL fix.

## Applicability to the ROB branch

PR #10 started from main at `4bdd4e4`. All five affected files still matched that baseline byte for byte
on the ROB branch at `8f7bd63`. The issues survived ROB optimization and the new logs. The five-file patch passed `git apply --check`. It left the newer core, configuration and PR #9 and #11 records in place.

## Decisions

| Proposed change | Assessment | Resolution |
|---|---|---|
| Remove the reduction OR from `scu_bresp` | It collapsed `10` to `01`, turning SLVERR into EXOKAY | Keep both bits and test the real SCU through the CPU input |
| Replace prebuilt image assertions with explicit errors | `python -O` removes assertions | Keep the fix and tamper with four fields under both modes |
| Negate command results in three Tcl scripts | Valid successful results need not be Boolean | Handle Tcl exceptions and verify configuration status |

The bundled Vivado 2025.1 documentation and [UG835 device command](https://docs.amd.com/r/2025.1-English/ug835-vivado-tcl-commands/program_hw_devices) describe hardware objects or operation records. The [Flash command](https://docs.amd.com/r/2025.1-English/ug835-vivado-tcl-commands/program_hw_cfgmem) returns a record on success and reports errors on failure. The three commands lack a common zero-on-failure contract. Injecting valid success values offline triggered Boolean errors in all three original scripts. Running an offline script containing only `error` under `vivado.bat -mode batch` returned 1, demonstrating error propagation without programming hardware.

Updated Tcl checks the status from `catch` and preserves the error options. After programming JTAG or the Flash bridge, it refreshes the device and requires DONE/EOS=1 and CRC_ERROR=0. Erasure requires a successful 16 MiB backup. Programming or verification exceptions stop execution before any success marker.

## Other observations

- In `axi_fullwidth`, `addr + len×bytes_per_beat` is the start of the final beat. The existing alignment and size checks complete the range check. Keep `len` here. Rejecting 4 KiB crossings follows the [AXI rules](https://docs.amd.com/r/en-US/pg101-axi-protocol-checker/AXI-Protocol-Checks-and-Descriptions). This RTL stayed unchanged.
- A transient disconnect may cause a false failure in the Flash observer. We retained the disconnect requirement to preserve cold-boot semantics.
- An asynchronous worker exit code alone cannot establish success. Keep checking `RUN.json` and the bitstream. Scheduler changes were outside scope.

## Validation and qualification

- Offline injection reproduced the original Tcl success-path failure. All 20 corrected cases passed, covering return values, exceptions, DONE/EOS/CRC and short backups. The fixture uses neither Vivado nor hardware.
- Ten Python cases passed across normal and optimized modes, each with a valid record and four altered fields. A substitute Observer stopped at the programming boundary without serial or Vivado access.
- Four interface groups passed, covering AXI fullwidth, SCU, DDR loader and the platform B response. The new test uses the real platform and SCU for normal writes, illegal addresses, misalignment and bad bursts. It checks response, ID and stability under backpressure at the CPU inputs using a Chisel port fixture without simulating CPU behavior.
- The old platform returned `01` at `0x60030000` instead of `10` and failed as expected. The corrected build passed. See the [stage 03 review archive](../../history/03-rob-pr10/fixes/review/2026-10-12/RESULT.json).

SOURCE_LOCK tracked the updated sources. Historical Tcl, bitstreams, hardware logs and core generation digests retained their original values. Current scripts require separate checks. At review time the changed board RTL still needed synthesis, routing and hardware qualification. The 2026-10-12 ROB run used the PR #11 interface before the AXI fix.

## Follow-up checks on 2026-10-13

Two gaps surfaced. Failed reruns could leave stale PASS records, and the platform test did not directly check BVALID throughout backpressure. The offline runner now writes RUNNING at startup and FAILED on exceptions. The platform test checks BVALID, response and ID together and requires deassertion after handshake. All four interface groups, 20 Tcl cases and ten image cases passed again. Entry-point failure injection and RTL mutation covered both gaps. See the [report](../../history/03-rob-pr10/fixes/selfcheck/2026-10-13/REPORT.md) for sources, logs and limits. The October 12 run remains separate.
