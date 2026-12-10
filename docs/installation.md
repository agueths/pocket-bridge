# Installation

This document describes the initial setup of Pocket Bridge on a compatible
Linux handheld.

The instructions are based on the original development environment.
Hardware-specific configuration may be required.

## 1. Requirements

- Linux handheld with USB OTG Host support.
- Android device with USB debugging enabled.
- USB cable capable of data transfer.
- ADB (Android Debug Bridge).
- scrcpy 3.3.4 or a compatible version.
- Python 3 and python-evdev.
- systemd.
- EmulationStation, for the original Ports integration.

## 2. Install dependencies

On Debian-based systems:

```bash
sudo apt update

sudo apt install \
  git \
  build-essential \
  pkg-config \
  meson \
  ninja-build \
  libsdl2-dev \
  libavcodec-dev \
  libavdevice-dev \
  libavformat-dev \
  libavutil-dev \
  libswresample-dev \
  libusb-1.0-0-dev \
  libv4l-dev \
  libdrm-dev \
  ffmpeg \
  adb \
  python3 \
  python3-evdev \
  evtest
```

Some packages may not be necessary on every distribution.

## 3. Build scrcpy

Create a source directory:

```bash
mkdir -p "$HOME/src"
cd "$HOME/src"
```

Clone the tested version:

```bash
git clone \
  --depth 1 \
  --branch v3.3.4 \
  https://github.com/Genymobile/scrcpy.git

cd scrcpy
```

Download the matching prebuilt server:

```bash
wget \
  https://github.com/Genymobile/scrcpy/releases/download/v3.3.4/scrcpy-server-v3.3.4 \
  -O scrcpy-server
```

Configure and compile:

```bash
meson setup build-client \
  --buildtype=release \
  -Dprebuilt_server="$PWD/scrcpy-server"

ninja -C build-client
```

The client executable should be available at:

```bash
build-client/app/scrcpy
```

## 4. Configure Android and USB connection

On the Android device:

1. Enable Developer Options.
2. Enable USB debugging.
3. Connect the device to the Linux handheld using a data-capable USB cable.
4. Select File Transfer (MTP), if required by the Android device.
5. Approve the USB debugging authorization prompt.

Check the physical USB connection:

```bash
lsusb
```

The Android device should appear in the USB device list.

Check ADB connectivity:

```bash
adb devices -l
```

The device should appear with the state `device`.

### ADB permissions

On some handhelds, the ADB server may need to run with root privileges
to access the USB device.

If the Android device appears in `lsusb` but not in `adb devices`,
try restarting the ADB server:

```bash
adb kill-server
sudo adb start-server
adb devices -l
```

Pocket Bridge attempts this recovery automatically when necessary.

If the device appears as `unauthorized`, unlock Android and approve
the USB debugging authorization prompt.

## 5. USB OTG configuration

The handheld must operate as a USB Host and provide power to the
connected Android device.

Some handhelds require a hardware-specific procedure to:

- Enable USB OTG Host mode.
- Enable 5V power output on the OTG port.

On the tested MiniLoong Pocket 1 environment, both settings must
be enabled before connecting the Android device.

The exact procedure depends on the handheld and its hardware.
Use the device-specific configuration script or documentation.

Do not reuse GPIO numbers, sysfs paths or power-control commands
from another handheld without verifying its hardware documentation.

After enabling OTG Host mode and 5V power, verify the connection:

```bash
lsusb
adb devices -l
```

The Android device should be visible to USB and authorized by ADB.

## 6. Input device identification

List available input-device paths:

```bash
ls -l /dev/input/by-path/
```

For interactive inspection:

```bash
sudo evtest
```

Identify the handheld's physical gamepad and its button codes.

The input event path and button mapping are hardware-specific.
Do not assume that /dev/input/event2 or the original Function + Start
combination will work on another device.

## 7. Initial scrcpy test

From the directory containing the compiled scrcpy client and server:

```bash
SCRCPY_SERVER_PATH="$PWD/scrcpy-server" \
  "$PWD/build-client/app/scrcpy" \
  --video-bit-rate 8M \
  --max-size 1280 \
  --max-fps 30 \
  --gamepad=uhid \
  --fullscreen
```

This is an initial manual test. It does not configure the complete
Pocket Bridge session or the EmulationStation integration.

## 8. Next configuration steps

The complete installation also requires:

- Configuring the Pocket Bridge session script.
- Configuring the physical input monitor.
- Setting the Android device selection.
- Configuring the correct Linux user and paths.
- Integrating the launcher with EmulationStation, if applicable.
- Testing session cleanup and frontend restoration.

These steps are being prepared as part of the public, configurable
implementation. The original development scripts should not be
copied directly without adapting their device-specific settings.
