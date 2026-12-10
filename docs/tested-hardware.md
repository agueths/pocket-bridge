# Tested Hardware

This document records the hardware used during the initial
Pocket Bridge development.

A device listed here was part of the development setup.
It does not imply compatibility with every hardware revision
or software version.

## 1. Linux handheld

| Property | Tested configuration |
|---|---|
| Device | MiniLoong Pocket 1 |
| SoC | Rockchip RK3566 |
| Architecture | ARM64 |
| Operating system | dArkOS |
| Base distribution | Debian 13 (Trixie) |
| Kernel | Linux 5.10.226 |
| Frontend | EmulationStation |
| Graphics | DRM/KMS |

### Validated on this device

The complete Pocket Bridge session was successfully tested
using the public repository clone.

- USB OTG Host connection and 5V power.
- ADB communication with Android.
- Automatic Android device detection.
- ADB server recovery with root privileges.
- scrcpy client and server execution.
- Android screen mirroring.
- Fullscreen display.
- UHID gamepad forwarding.
- Physical button monitoring through evdev.
- Function + Start exit shortcut.
- scrcpy process termination.
- Input monitor cleanup.
- EmulationStation restoration after session exit.
- Launching through the Ports menu.

## 2. Android device

| Property | Tested configuration |
|---|---|
| Device | POCO F7 |
| Operating system | Android |
| Connection | USB |
| Debugging | USB debugging enabled |

### Validated on this device

- USB data connection.
- ADB authorization.
- Screen mirroring through scrcpy.
- Receiving gamepad input through UHID.

## 3. Pending tests

The following scenarios have not yet been validated:

- Simultaneous HDMI output from the handheld to a TV.
- Bluetooth controller connected directly to Android during mirroring.
- Audio forwarding and playback behavior.
- Recovery after unexpected USB disconnection.
- Other Linux handheld models.
- Other Android smartphone models.
- Different kernel and distribution versions.

## 4. Compatibility notes

Compatibility depends on more than CPU architecture.

Important factors include:

- USB OTG Host support.
- USB power implementation.
- Kernel UHID support.
- Input subsystem and controller mapping.
- Graphics stack and DRM/KMS behavior.
- ADB permissions.
- systemd service configuration.

Testing on additional devices is required before claiming broader compatibility.
