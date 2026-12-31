# Flash cold boot and recovery

The platform retains `boot/`, `host/flash.py`, `host/observe_flash_boot.py` and the associated Tcl scripts. **Only stage 02 has a verified Flash bundle.** The current ROB/PR10 release uses UART.

## Compatible artifacts

Flash bitstream `78d2e703…23c18` and the original 17.4 MB Linux image passed programming, readback and physical power cycling. See the [boot record](../../history/02-toy-linux/flash/2026-10-12/README.md) and [results](../../history/02-toy-linux/flash/2026-10-12/FLASH_RESULT.json). Use the matched Flash files from the [2026-10-12 release](https://github.com/DangoSys/fpga/releases/tag/arty-a7-toy-2026-10-12). Never mix the old MCS with the current UART bitstream or new software.

- With JP1 shorted and SW0=0, SPI configures the FPGA. Boot ROM decompresses the image from Flash into DDR and starts OpenSBI and Linux.
- Set SW0=1 and press BTN0 for UART recovery. DDR and initramfs changes disappear on power loss.
- The ROB/PR10 configuration still needs Flash implementation and cold-boot validation.

## Build and program

In an isolated Linux environment, generate the register-based ROB and original software before building the Flash target.

```bash
python3 -m pip install -r boot/requirements.txt
bash boot/build.sh
python3 scripts/prepare_flash_boot.py --payload build/board-software/fw_payload.bin --boot-bin build/flash-boot/boot.bin
python3 scripts/start_board_build.py --flash
```

Use `board/make_flash_image.tcl` and `board/program_flash.tcl` or `host/flash.py`. Confirm the actual Flash part and save a local backup of all 16 MiB before erasing. The [original procedure](../../history/02-toy-linux/flash/docs/FLASH_BOOT.md) lists parameters, partitions and CRC checks. After programming and verification, run `host/observe_flash_boot.py --require-disconnect`. Disconnect every power source and reconnect. Confirm Linux checks pass without reconfiguration or reloading. Archive implementation, image, programming and cold-boot evidence separately for every new combination.
