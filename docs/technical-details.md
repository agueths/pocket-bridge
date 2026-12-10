# Technical Details

## 1. Architecture

Pocket Bridge uses a Linux handheld as a display and input interface
for an Android device connected over USB.

The Android device performs the processing. The Linux handheld receives
the video stream and forwards physical controller input.

Main components:

- ADB: Android communication and debugging.
- scrcpy: screen mirroring and input forwarding.
- UHID: virtual input device exposed to Android.
- Python and evdev: physical button monitoring.
- systemd: independent session management.
- EmulationStation: frontend and launcher integration.

## 2. Video pipeline

scrcpy captures the Android screen and transmits the video stream
to the Linux client.

The initial tested configuration was:

```bash
--video-bit-rate 8M
--max-size 1280
--max-fps 30
--fullscreen
```

These values are starting points, not universal requirements.
Resolution, bitrate and frame rate can be adjusted according to
the handheld's performance and USB connection.

## 3. Gamepad forwarding

The initial implementation uses:

```bash
--gamepad=uhid
```

UHID allows Linux to create a virtual input device that can be
presented to Android as a game controller.

Support depends on the Linux kernel and device configuration.

scrcpy also offers other gamepad modes. Their compatibility should
be evaluated separately.

## 4. Physical input monitoring

The original implementation uses Python with evdev to monitor
the handheld's physical buttons.

The monitor receives the scrcpy process ID and watches for a
configured button combination.

When the combination is detected, it sends SIGTERM to the scrcpy
process.

The original MiniLoong Pocket 1 mapping used:
- BTN_MODE (Function)
- BTN_START (Start)

Other devices may use different event codes and input paths.

## 5. EmulationStation and DRM/KMS

The initial handheld uses EmulationStation with DRM/KMS.

Running scrcpy while EmulationStation is active can cause a conflict
over access to the graphics device.

The tested approach was:
1. Stop the EmulationStation systemd service.
2. Start the scrcpy session.
3. Monitor the physical exit shortcut.
4. Stop the input monitor when the session ends.
5. Restore EmulationStation.

The service name and graphics configuration are distribution-specific.

## 6. Independent systemd session

The launcher starts the session through systemd-run.

This is important because stopping EmulationStation must not terminate
the session process that was launched from its Ports menu.

The transient service runs independently of the frontend process.

The Linux user, environment variables, working directory and permissions
must be configured for each installation.

## 7. ADB recovery

During development, ADB sometimes failed to expose the connected
Android device after the handheld rebooted.

Restarting the ADB server with administrative privileges restored
communication in the tested environment:

```bash
sudo adb kill-server
sudo adb start-server
adb devices -l
```

The session script includes a recovery attempt when the device
is not initially accessible.

This workaround may not be necessary on other Linux distributions.
ADB permissions and server ownership should be evaluated before
using the same approach elsewhere.

## 8. Session lifecycle

The session should handle:
- Missing scrcpy client or server.
- Android device not connected.
- Android device not authorized.
- Failure to stop EmulationStation.
- scrcpy termination.
- Input-monitor termination.
- Restoration of EmulationStation.

Cleanup should be handled reliably, including when the session
is interrupted unexpectedly.

## 9. Hardware-specific configuration

The following values must not be assumed to be universal:
- USB OTG control paths.
- GPIO numbers and power-control behavior.
- Input event paths.
- Button codes.
- EmulationStation service name.
- Linux username.
- scrcpy installation path.
- Android device serial.

These values should be provided through configuration or detected
at runtime whenever possible.
