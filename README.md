# Pocket Bridge

Turn your Linux handheld into a USB-connected display and gamepad for Android devices.

Pocket Bridge is an experimental project that allows a Linux handheld to act as an external display and controller interface for an Android smartphone.

The Android device handles the processing, while the Linux handheld receives the mirrored screen and forwards physical controller input.

## Features

- USB connection between a Linux handheld and an Android device.
- Android screen mirroring using [scrcpy](https://github.com/Genymobile/scrcpy).
- Virtual gamepad forwarding through UHID.
- Physical button monitoring using Python and evdev.
- Configurable hardware button shortcut to exit the session.
- EmulationStation integration with automatic restoration after the session ends.

## Requirements

- A Linux handheld with USB OTG Host support.
- An Android device with USB debugging enabled.
- A USB data cable.
- Android Debug Bridge (ADB).
- [scrcpy](https://github.com/Genymobile/scrcpy), built with UHID gamepad support.
- Python 3 and python-evdev.
- systemd.

## Documentation

- [Installation](docs/installation.md)
- [Technical details](docs/technical-details.md)
- [Tested hardware](docs/tested-hardware.md)

## Project status

Pocket Bridge is experimental.

The initial implementation has been successfully tested with:

- **Linux handheld:** MiniLoong Pocket 1.
- **Android device:** POCO F7.

The complete session, including screen mirroring, gamepad forwarding, exit shortcut, and EmulationStation restoration, has been validated on this hardware combination.

Compatibility with other devices and configurations is not guaranteed.

See [Tested hardware](docs/tested-hardware.md) for more details.

## Credits

Created by **Alexandre Gueths**.

Repository: [github.com/agueths/pocket-bridge](https://github.com/agueths/pocket-bridge).

## License

This project is licensed under the [MIT License](LICENSE).

When redistributing this project or substantial portions of it, preserve the original copyright and license notices.
