# BlitzOS documentation

## 1. Requirements

| Requirement | Why |
|---|---|
| Fresh Windows 10 22H2 (build `19045`) or Windows 11 24H2 (build `26100`) | Older builds are not supported by the base |
| Activated Windows | BlitzOS does not touch activation |
| No pending Windows updates | The playbook refuses to run otherwise |
| No third-party antivirus | Conflicts with Defender handling |
| Internet connection | Downloads helper tools during setup |
| Laptop plugged in | Prevents a mid-install suspend |

Check your build: `winver` -> e.g. `Version 24H2 (OS Build 26100.xxxx)`.

## 2. Install

1. Do a clean install of Windows (this playbook expects a fresh system).
2. Download [AME Wizard](https://ameliorated.io).
3. Run AME Wizard as administrator.
4. Drag `BlitzOS_v1.0.0.apbx` into the window (or use **Select playbook**).
5. Review the options page and choose what you want:

   | Option | Default | Notes |
   |---|---|---|
   | Defender | Enabled | Disabling lowers security |
   | CPU mitigations | Default Windows | Disabling may help older CPUs |
   | Automatic updates | Disabled | Notifications still appear |
   | Hibernation | Off | Saves disk space |
   | Power saving | Off | Keeps devices awake |
   | Core isolation | Off | Needed by some anti-cheats when on |
   | Remove Snipping Tool / Edge | Off | Both can be reinstalled |
   | Browser | Brave | Chrome, Firefox, LibreWolf optional |

6. Apply and reboot when asked.

## 3. After install

A **Blitz** folder is placed on your desktop with everything toggleable:

```
Blitz\
  1. Software
  2. Drivers
  3. General Configuration
  4. Interface Tweaks
  5. Windows Settings
  6. Advanced Configuration
  7. Security
  8. Troubleshooting
```

Use **8. Troubleshooting** if something looks off. BlitzOS inherits AtlasOS's
health checks.

### What changed visually

- Boot entry: `BlitzOS 10 v1.0.0` / `BlitzOS 11 v1.0.0`
- Wallpaper: `Blitz Dark` (light and rings variants in Settings -> Personalisation)
- Lock screen: BlitzOS art
- Settings -> About: manufacturer `BlitzOS`, model `Blitz Playbook v1.0.0`
- `winver`: `Blitz Playbook v1.0.0`

All of it is reversible from Settings -> Personalisation.

## 4. Building

```powershell
.\build.ps1          # rebuild from the existing blitz/ working copy
.\build.ps1 -Fresh   # reset blitz/ from atlas-src/ and rebuild everything
```

Rebuild is quick (~30 s). The brand kit is regenerated each time from
`tools/make-assets.ps1`, so if you edit that script your wallpaper/logo changes
land on the next build.

To change the Discord invite or the YouTube channel, edit the `param` block at the
top of `tools/rebrand.ps1` (and the matching links in `site/index.html`), then
run `.\build.ps1 -Fresh`. There is no website, repo or docs URL in the playbook
yet - the "Learn more" buttons point at the Discord server.

### Verify a download

```powershell
Get-FileHash .\BlitzOS_v1.0.0.apbx -Algorithm SHA256
```

Compare with `dist\SHA256SUMS.txt` (also attached to every GitHub release).

## 5. Troubleshooting

| Problem | Fix |
|---|---|
| "Unsupported build" | You are not on `19045` or `26100`. Check `winver`. |
| Playbook stops at requirements | Fresh install needed, or updates pending, or antivirus present |
| Folder icon shows an "A" | You are running an old `.apbx`; rebuild and use `dist\BlitzOS_v1.0.0.apbx` |
| Wallpaper missing after install | Confirm `%windir%\BlitzModules\Wallpapers\blitz-dark.png` exists |
| A shortcut points at a dead site | Old build; rebuild |

## 6. Uninstall

BlitzOS is a set of Windows changes, not a separate OS. To go back to stock,
reinstall Windows. There is no in-place revert - same as AtlasOS.

## 7. Project files

| File | What it is |
|---|---|
| `README.md` | Overview, install, build |
| `CHANGES.md` | Everything different from AtlasOS 0.4.1 |
| `RELEASE_NOTES_v1.0.0.md` | Text for the GitHub release |
| `CONTRIBUTING.md` | How to build and submit changes |
| `SECURITY.md` | How to report a vulnerability |
| `TESTING.md` | First-install checklist for both Windows builds |
| `NOTICE` | Attribution and third-party licences |
| `site/README.md` | Landing page structure and deploy steps |
