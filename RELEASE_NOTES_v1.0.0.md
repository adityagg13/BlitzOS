# BlitzOS 1.0.0

**Fast by default.** A single AME Wizard playbook for Windows 10 22H2 and
Windows 11 24H2.

- **File:** `BlitzOS_v1.0.0.apbx` (6.7 MB)
- **SHA-256:** `C9169760F7F27E1251C9784E3C9DE68C52B35E4913CC9C03D65DC59779F389D9`
- **Licence:** GPL-3.0
- **Based on:** AtlasOS 0.4.1 (see `NOTICE`)

## Requirements

| | |
|---|---|
| Windows | 10 22H2 (build `19045`) or 11 24H2 (build `26100`) |
| State | Fresh install, activated, no pending updates |
| Other | No third-party antivirus, internet connection, laptop plugged in |
| Tool | [AME Wizard](https://ameliorated.io) |

`winver` shows your build. Anything else is rejected by the playbook.

## Install

1. Install a clean, activated Windows 10 22H2 or Windows 11 24H2.
2. Run AME Wizard as administrator.
3. Drag `BlitzOS_v1.0.0.apbx` into the window.
4. Pick your options (Defender, updates, hibernation, browser, ...).
5. Apply, then reboot when asked.

The playbook does not ship Windows and does not touch activation.

## What it does

- Cuts telemetry, ads, bloatware and unnecessary background services.
- Applies privacy group policies and performance tweaks.
- Keeps Defender, Windows Update and core isolation as user choices.
- Adds BlitzOS branding: boot entry, wallpapers, lock screen, dark theme,
  folder icon, OEM information.
- Leaves a `Blitz` folder on the desktop where every change can be toggled back.

No tweak, service or policy was changed beyond rebranding compared with
AtlasOS 0.4.1. Full list in `CHANGES.md`.

## Verify

```powershell
Get-FileHash .\BlitzOS_v1.0.0.apbx -Algorithm SHA256
```

The value must match the SHA-256 above and `SHA256SUMS.txt`.

## Known limitations

- **No built-in restore point.** Rolling back means reinstalling Windows.
- Only builds `19045` and `26100` are supported; 25H2 and newer are not.
- The playbook expects a fresh install and refuses to run otherwise.
- Not tested by the maintainer yet — please report results in the Discord.

## Links

- Download: https://github.com/adityagg13/BlitzOS/releases/latest
- Source: https://github.com/adityagg13/BlitzOS
- Discord: https://discord.gg/gtjEQ3BHav
- YouTube: https://youtube.com/@developerruntime
- Instagram: https://www.instagram.com/aditya.gg13

BlitzOS is not affiliated with Microsoft or the AtlasOS project. "Windows" is a
trademark of Microsoft Corporation.
