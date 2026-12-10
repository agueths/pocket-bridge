#!/usr/bin/python3

import argparse
import os
import signal
import sys

from evdev import InputDevice, ecodes


def main():
    parser = argparse.ArgumentParser()

    parser.add_argument("scrcpy_pid", type=int)
    parser.add_argument("input_device")
    parser.add_argument("button_1", type=int)
    parser.add_argument("button_2", type=int)

    args = parser.parse_args()

    device = InputDevice(args.input_device)
    pressed = set()

    print(f"Monitorando controles: {device.path} ({device.name})")

    for event in device.read_loop():
        if event.type != ecodes.EV_KEY or event.value not in (0, 1):
            continue

        if event.value == 1:
            pressed.add(event.code)
        else:
            pressed.discard(event.code)

        if args.button_1 in pressed and args.button_2 in pressed:
            try:
                os.kill(args.scrcpy_pid, signal.SIGTERM)
            except ProcessLookupError:
                pass

            break


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError) as error:
        print(f"Erro no monitor de controles: {error}", file=sys.stderr)
        sys.exit(1)
