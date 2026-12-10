# Pocket Bridge

Turn your Linux handheld into a USB display and gamepad for Android devices.

Pocket Bridge is an experimental project that uses a Linux handheld
as a display and controller interface for an Android smartphone.

## Features

- USB connection between Linux handheld and Android device.
- Android screen mirroring using scrcpy.
- Virtual gamepad forwarding using UHID.
- Physical button monitoring.
- Configurable exit shortcut.
- EmulationStation integration.

## Documentation

- [Installation](docs/installation.md)
- [Technical details](docs/technical-details.md)
- [Tested hardware](docs/tested-hardware.md)

## Project status

The initial implementation was tested using a MiniLoong Pocket 1
and a POCO F7.

Compatibility with other devices is not guaranteed.

## Dependencies

- Linux
- Android Debug Bridge (ADB)
- scrcpy
- Python 3
- python-evdev
- systemd

## Credits

Pocket Bridge was created by **Alexandre Gueths**.

If you use, modify, or build upon this project, please preserve the original copyright notice and consider crediting the original project:

[Link para o repositório Pocket Bridge](https://github.com/agueths/pocket-bridge).

## License

This project is licensed under the [MIT License](LICENSE).
