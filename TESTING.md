# Testing BlitzOS 1.0.0

The maintainer has **not** run this build on real hardware or a VM yet. This is
the checklist for the first real pass. Do it on a throwaway VM, never on a
machine you need.

## Before you start

1. Take a VM snapshot. BlitzOS has **no built-in restore point**; rolling back
   means reinstalling Windows.
2. Use a **fresh, activated** install:
   - Windows 10 22H2, build `19045`
   - Windows 11 24H2, build `26100`
3. No pending updates, no third-party antivirus, internet connected, laptop
   plugged in.
4. Download `BlitzOS_v1.0.0.apbx` from the
   [release](https://github.com/adityagg13/BlitzOS/releases/latest) and check its
   SHA-256 against `SHA256SUMS.txt`.
5. Install [AME Wizard](https://ameliorated.io) and run it as administrator.

## Pass checklist

Record the result of each line for both Windows versions.

### Requirements and install

- [ ] AME Wizard accepts the playbook (no "unsupported build").
- [ ] Requirements page passes (fresh install, no pending updates, no AV).
- [ ] Options page shows Defender, updates, hibernation, power, core isolation,
      Snipping Tool, Edge and browser choices.
- [ ] Apply finishes without an error and reboots when asked.
- [ ] `winver` shows `Blitz Playbook v1.0.0`.

### Branding

- [ ] Boot menu entry says `BlitzOS 10 v1.0.0` / `BlitzOS 11 v1.0.0`.
- [ ] Desktop wallpaper is the Blitz dark wallpaper.
- [ ] Lock screen shows the BlitzOS art.
- [ ] Settings -> Personalisation lists `Blitz Dark`, `Blitz Light`,
      `Blitz Rings Dark`, `Blitz Rings Light`, `Blitz Solid`.
- [ ] Settings -> About shows manufacturer `BlitzOS`, model
      `Blitz Playbook v1.0.0`, and the BlitzOS logo.
- [ ] A folder shortcut uses the blue-bolt folder icon, not an "A".
- [ ] Desktop `Blitz` folder opens and every category is present.

### Behaviour

- [ ] `Blitz -> 8. Troubleshooting` opens and its checks run.
- [ ] Defender is on (default) and can be toggled from the folder.
- [ ] Windows Update still opens; automatic updates follow the chosen option.
- [ ] Explorer, Settings, Wi-Fi, audio and sleep work.
- [ ] A browser installs/opens; a game or anti-cheat still launches.
- [ ] No shortcut points at a dead site.
- [ ] No "Atlas" text anywhere in Settings, `winver`, the `Blitz` folder or the
      boot menu (the GPL attribution in the source README is expected).

### Rollback

- [ ] Individual toggles in the `Blitz` folder revert their change.
- [ ] Reinstalling Windows is the only full rollback (expected).

## Report

Open an issue with:

- Windows build and edition
- VM or real hardware
- options you selected
- which checklist lines failed, with a screenshot or log line
- whether the failure reproduces on a second fresh install

Do not open a public issue for a security problem; see
[SECURITY.md](SECURITY.md).
