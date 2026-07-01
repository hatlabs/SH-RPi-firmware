# SH-RPi production flashing

Flashes the frozen SH-RPi firmware onto the ATtiny1616 MCU, one board after
another, over a SerialUPDI programmer. The hex in `firmware/` is fixed and is
**never rebuilt** — every board gets identical bytes.

## One-time setup

`autoflash.sh` flashes with the avrdude that ships inside PlatformIO's core
packages (`~/.platformio`), so no separately installed avrdude is needed. With
PlatformIO Core installed, fetch just the avrdude package globally — no project
checkout required:

```bash
pio pkg install -g -t platformio/tool-avrdude
```

Set `PLATFORMIO_CORE_DIR` if PlatformIO's core lives somewhere other than
`~/.platformio`.

## Flashing

Connect the SerialUPDI programmer. Double-click `flash.command` (opens a Terminal
window), or run `./autoflash.sh`.

Then, per board:

1. Connect the board to the programmer.
2. Wait for the beep and `Done flashing … Remove device.`
3. Disconnect it and connect the next one.

Press Ctrl-C to stop.

Each board is flashed with `firmware_2.0.6.hex` and has its fuses set for the
20 MHz internal oscillator.

## Contents

| Path | Purpose |
|------|---------|
| `autoflash.sh` | Flash loop (drives PlatformIO's avrdude over serialupdi) |
| `flash.command` | Double-click launcher for `autoflash.sh` |
| `firmware/` | Frozen firmware hexes; flashes `firmware_2.0.6.hex` |

## Refreshing the firmware

Building is a separate, deliberate step in the parent firmware project. To ship a
new frozen binary, build it (`pio run`), copy the hex into
`firmware/firmware_<version>.hex`, point `FIRMWARE_FILE` in `autoflash.sh` at it,
and push to the Manufacturing shared drive with `./run sync-drive`.
