# Monitor Brightness Control

AutoHotkey v2 script for controlling monitor brightness from the keyboard on Windows.  
Supports **DDC/CI** hardware brightness and **SDR content brightness** when HDR is on.

---

## Features

| Mode | Description |
|------|-------------|
| **DDC/CI** | Direct backlight control (e.g. Dell and other DDC/CI-capable monitors) |
| **HDR + SDR** | Controls the same “SDR content brightness” as Windows when HDR is enabled (DisplayConfig API) |
| **Gamma** | Software-only brightness fallback when the above are unavailable |

- Tries **SDR → DDC/CI → Gamma** in that order when adjusting
- Multi-monitor: same controls apply to all supported monitors
- Optional log file for method used and errors

---

## Requirements

- **Windows** 10 / 11 (SDR brightness control is best on Windows 11 22H2+)
- **AutoHotkey v2**  
  - Download: [https://www.autohotkey.com/](https://www.autohotkey.com/)
- **Monitor**
  - DDC/CI: digital connection (HDMI/DisplayPort), **enable DDC/CI** in the monitor OSD
  - HDR SDR: HDR-capable display with **HDR** turned on in Windows

---

## Project structure

```
monitor_control/
├── MonitorBrightness.ahk   ← Main script to run
├── Monitor.ahk             ← DDC/CI wrapper class
├── SdrWhiteLevel.ahk       ← HDR SDR brightness control
├── monitor_brightness.log  ← Log file (created when running)
├── docs/
│   └── Monitorian_SDR_방식_정리.md   ← Korean: SDR API notes
├── PLAN.md
└── README.md
```

---

## Documentation (other languages)

- **[한글 문서: Monitorian SDR 방식 정리](docs/Monitorian_SDR_방식_정리.md)** — HDR 시 SDR 밝기 제어(DisplayConfig API) 구현 정리 (Korean)

---

## How to use

### 1. Install AutoHotkey v2

1. Download and install **v2** from [AutoHotkey](https://www.autohotkey.com/).
2. Confirm you selected the **v2** installer.

### 2. Run the script

1. Place `Monitor.ahk`, `SdrWhiteLevel.ahk`, and `MonitorBrightness.ahk` in the **same folder**.
2. Double-click **MonitorBrightness.ahk** to run. (Script icon in the tray means it’s running.)
3. Use the hotkeys to change brightness.

### 3. Hotkeys

| Hotkey | Action |
|--------|--------|
| **Ctrl + Alt + ↑** | Brightness up |
| **Ctrl + Alt + ↓** | Brightness down |
| **Ctrl + Alt + 0** | Reset brightness (DDC/CI: 50% / SDR: 240 nits / Gamma: 100%) |
| **Ctrl + Alt + .** | Show current brightness (tooltip) |

---

## Configuration

Edit the variables at the top of `MonitorBrightness.ahk`:

| Variable | Default | Description |
|----------|---------|-------------|
| `BRIGHTNESS_STEP` | 10 | DDC/CI step (0–100) |
| `RESET_LEVEL` | 50 | DDC/CI level on reset (%) |
| `RESET_SDR_NITS` | 240 | SDR nits on reset |
| `GAMMA_MIN` / `GAMMA_MAX` | 20, 100 | Gamma fallback range (%) |
| `TOOLTIP_TIMEOUT` | 1200 | Tooltip duration (ms) |
| `LOG_ENABLED` | true | Enable logging |
| `LOG_PATH` | `monitor_brightness.log` in script folder | Log file path |

SDR step and range are in `SdrWhiteLevel.ahk`: `SDR_NITS_STEP`, `SDR_NITS_MIN`, `SDR_NITS_MAX`.

---

## Logging

- With `LOG_ENABLED := true`, `monitor_brightness.log` is created in the script folder.
- Logged: script start, method used (DDC/CI / SDR / Gamma) and value on each change, and some errors/diagnostics.
- When SDR fails and falls back to gamma, lines like `SDR 진단: targets=... get=... set=... err=...` help trace the cause.

---

## Troubleshooting

### DDC/CI not working

- Enable **DDC/CI** (or “Display control”) in the monitor OSD.
- Use a **digital** cable (HDMI/DisplayPort).
- Try running the script **as administrator** if needed.

### HDR on but SDR brightness not changing

- Confirm Windows 11 22H2 (build 22621) or newer.
- In Settings → System → Display, ensure **HDR** is on for that monitor.
- In the log, `SDR 진단:` with `err=50` (unsupported), `err=87` (invalid parameter), etc. can indicate the cause.

### Only gamma works

- If both DDC/CI and SDR fail, the script falls back to gamma.  
  A tooltip showing “밝기(감마)” means software gamma is being used instead of hardware/SDR.

---

## License / References

- DDC/CI wrapper: based on 348bestbox / Tigerlily style Monitor Configuration Class (AHK v2).
- SDR brightness: Windows DisplayConfig API (undocumented SET type).

---

## Acknowledgments

The method for controlling **SDR content brightness under HDR** was derived from the [Monitorian](https://github.com/emoacht/Monitorian) project.  
Monitorian is an open-source tool for adjusting brightness of multiple monitors on Windows; v4.13 added SDR white level control via the DisplayConfig API.  
This script’s SDR brightness behavior is an AHK v2 port of that approach. Thanks to Monitorian and its author emoacht.

- **Monitorian**: [https://github.com/emoacht/Monitorian](https://github.com/emoacht/Monitorian)  
- **Microsoft Store**: [Monitorian](https://www.microsoft.com/store/apps/9nw33j738bl0)
