# PR #10 offline review and regression

See the [review notes](../../../../../platforms/arty-a7-toy/REVIEW_FIXES.md) for baseline comparisons. `RESULT.json` lists the original and ROB commits, five file digests, patch compatibility and test limits. `MANIFEST.json` covers results, logs and input snapshots. Earlier implementation and hardware outcomes remain unchanged.

## Passing checks

- `board-unit/` covers four Icarus groups including B responses from the real SCU through the platform to CPU inputs.
- `programming-check/` covers 20 Tcl return, exception, configuration and backup checks.
- `flash-guard-check/` covers ten image record checks under normal Python and `python -O`.
- `session.log` contains the isolated run summary. The timeout was 600 seconds.

`sources/` holds input snapshots. CPU ports used a fixture. No CPU behavior or physical MIG was simulated. No serial or board access, bitstream generation or programming took place. These checks provide no hardware qualification.

## Expected failures

- `old-platform-negative.log` records `01` instead of `10` for illegal MMIO at `0x60030000` on the old platform. Exit code 1 confirms detection. `RESULT.json` identifies `old-platform.sv` by digest.
- `original-pr/` contains the three original Tcl scripts and offline logs. Treating valid object or operation results as Booleans caused API errors before any real programming.

## Reproduce

On Linux, install Python, Tcl 8.6 and Icarus Verilog. Run from the platform root.

```bash
python3 scripts/check_board.py
python3 scripts/check_programming_scripts.py
python3 scripts/check_flash_guards.py
python3 scripts/verify_pr10_evidence.py
```

On Windows select a native Tcl interpreter with `--tclsh`. Avoid wrappers that lose subprocess exit codes. Individual processes have timeouts. CI limits interface tests to 180 seconds and the job to ten minutes.
