<p align="center"><img src="src/app-preview.png" width="96" alt="MouseMacros icon"></p>

# MouseMacros

A tiny Windows tray app that replaces Razer Synapse for remapping the extra buttons on a **Razer Orochi V2**. Single ~110 KB executable, no installer, no SDK, no background services.

## Features

- **Button remapping** for the back side button, front side button and wheel click. Each button can:
  - keep its **default** click,
  - send a **key combo** (any key plus Ctrl / Alt / Shift / Win), optionally repeated,
  - or be **disabled**.
- **Device status** read directly from the mouse: connection (2.4 GHz receiver or Bluetooth), battery level, DPI, polling rate and firmware.
- **Low battery warning** as a tray notification.
- **Pointer settings**: pointer speed, scroll lines and "Enhance pointer precision".
- **Start with Windows**, optionally **as administrator** (via a scheduled task, so there is no UAC prompt at login) so macros also work in elevated apps.
- Pause/resume all macros from the tray menu.

Pressing a mouse button while the settings window is focused selects that button for editing instead of firing its macro.

## Building

Requires Windows with .NET Framework 4.x (included in Windows 10/11). Nothing else to install: it uses the C# compiler that ships with Windows.

```powershell
.\build.ps1
```

This produces `MouseMacros.exe` in the repo root. To regenerate the icon (`src/app.ico` and `src/app-preview.png`) after changing it, run `.\make-icon.ps1` first.

## Usage

Run `MouseMacros.exe`. The settings window opens and an icon appears in the system tray.

- Left-click the tray icon to open settings.
- Right-click it for: Settings, Macros enabled, Open config folder, Exit.

Only one instance runs at a time; launching it again just brings up the settings window.

### Command-line options

| Option | Description |
| --- | --- |
| `--tray` | Start minimized to the tray. |
| `--no-elevate` | Don't hand over to the elevated task even if "Run as administrator" is on. |
| `--diag` | Query the mouse and write a log to `%TEMP%\MouseMacros-diag.txt`, then exit. |

## Configuration

Settings are saved to `%APPDATA%\MouseMacros\config.json`. Without one, it starts with these defaults:

| Button | Action |
| --- | --- |
| Back side | Win+M |
| Front side | Ctrl+Alt+C |

## Project layout

```
src/Program.cs   config, mouse hook, key sending, Razer device queries, tray app
src/UI.cs        custom-drawn settings window
build.ps1        compiles the exe with csc.exe
make-icon.ps1    draws the app icon
```
