# PR #10 follow-up validation

## Findings

Starting from `9fdcec6`, the review found two gaps in verification and no new errors in production RTL, Tcl or image checks. The fixes affected tests, result recording, documentation and CI. Production RTL, programming Tcl, chip configuration and firmware stayed at baseline. No new bitstream was generated, programmed or qualified on a board.

## Verification gaps and fixes

| Finding | Reproduction | Fix |
|---|---|---|
| Failed reruns could leave stale PASS files | Seed three entry points with PASS and fail the first check. All returned 1 but retained PASS. | `offline_check.py` writes RUNNING on startup and FAILED on exceptions. All three injection tests now report FAILED. |
| No check for persistent BVALID | Modify SCU in a build copy to clear BVALID regardless of BREADY. The old test passed. | Check CPU BVALID, response and ID on every stalled cycle and require BVALID deassertion after handshake. The new test rejects valid=0. |

`PASS_MUTATION_ORACLES` confirms detection behavior. The old test misses the mutation and exits 0. The new test rejects it and exits 1. The faulty RTL stays in a separate copy.

## Results

- All four interface groups passed, covering AXI fullwidth, SCU, platform responses and the DDR UART loader.
- All 20 Tcl return, exception, status and backup tests and ten normal/optimized image tests passed.
- All three real entry points rejected stale PASS after injected failures.
- Three RTL mutations produced expected results. The new case also caught the old `10→01` platform response error.
- This run preserved the 77 entries from the 2026-10-12 review and the earlier implementation and hardware records.

The isolated server regression had a 600-second timeout. Public mutation scripts allow 180 seconds overall and 60 seconds per compilation or simulation. See `RESULT.json` for results, digests and scope, individual test directories for logs, `sources/` for inputs and `stale-baseline/` for expected failures. These offline checks used CPU port fixtures without CPU behavior, physical MIG or real Vivado programming. They confer no hardware qualification.

## Reproduce

On Linux install Python, Tcl 8.6 and Icarus. Run from the platform root.

```bash
python3 scripts/check_board.py
python3 scripts/check_programming_scripts.py
python3 scripts/check_flash_guards.py
python3 scripts/check_runner_status.py
python3 scripts/check_platform_mutations.py
python3 scripts/verify_pr10_evidence.py
```

To reproduce stale PASS records, ensure Git contains `9fdcec6` and run `python3 scripts/check_runner_status.py --baseline-ref 9fdcec6`. This uses an isolated copy of the old entry points and writes to `runner-status-check`. Rerun in normal mode to restore current results.
