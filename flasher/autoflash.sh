#!/usr/bin/env bash

set -euo pipefail
shopt -s inherit_errexit

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Frozen prebuilt firmware. Flashing never rebuilds, so every board gets
# identical bytes regardless of the toolchain on this machine.
FIRMWARE_FILE="$SCRIPT_DIR/firmware/firmware_2.0.6.hex"

# Flash with the avrdude that ships inside PlatformIO, so the host needs no
# separately installed avrdude. Install it once with:
#   pio pkg install -g -t platformio/tool-avrdude
CORE_DIR="${PLATFORMIO_CORE_DIR:-$HOME/.platformio}"
AVRDUDE="$CORE_DIR/packages/tool-avrdude/avrdude"
CONF="$CORE_DIR/packages/tool-avrdude/avrdude.conf"
if [ ! -x "$AVRDUDE" ] || [ ! -f "$CONF" ]; then
    echo "Could not locate PlatformIO's avrdude." >&2
    echo "  avrdude: $AVRDUDE" >&2
    echo "Install it with: pio pkg install -g -t platformio/tool-avrdude" >&2
    exit 1
fi

SPEED=230400
DEVICE=attiny1616
PROTOCOL=serialupdi

PORT=$(ls /dev/tty.usbserial-* | tail -n 1)

PRESENCE_CMD="$AVRDUDE -p $DEVICE -c $PROTOCOL -b $SPEED -P $PORT -n -q -q -q"

while true; do
    echo "*** Insert device."
    if $PRESENCE_CMD > /dev/null 2>&1; then
        echo "*** Flashing $FIRMWARE_FILE..."
        $AVRDUDE -p $DEVICE  -C $CONF -c $PROTOCOL -b $SPEED -P $PORT -U "flash:w:$FIRMWARE_FILE:i"
        echo "*** Setting fuses to 20 MHz..."
        $AVRDUDE -p $DEVICE -C $CONF -v -P $PORT -c $PROTOCOL  -Ufuse0:w:0x00:m -Ufuse1:w:0x54:m -Ufuse2:w:0x02:m -Ufuse4:w:0x00:m -Ufuse5:w:0xC5:m -Ufuse6:w:0x06:m -Ufuse7:w:0x00:m -Ufuse8:w:0x00:m -Ulock:w:0xC5:m
        #$AVRDUDE -p $DEVICE -v -P $PORT -c $PROTOCOL  -Ufuse0:w:0x00:m -Ufuse1:w:0x54:m -Ufuse2:w:0x02:m -Ufuse4:w:0x00:m -Ufuse5:w:0xC5:m -Ufuse6:w:0x06:m -Ufuse7:w:0x00:m -Ufuse8:w:0x00:m -Ulock:w:0xC5:m
        # Not supported by the programmer - yet?
        #echo "*** Calibrating internal oscillator..."
        #avrdude -p $DEVICE -C $CONF -v -P $PORT -c $PROTOCOL -O
        echo "*** Done flashing $FIRMWARE_FILE. Remove device."
        echo -ne '\a'
        while $PRESENCE_CMD > /dev/null 2>&1; do
            sleep 1
        done
    else
        sleep 1
    fi
done
