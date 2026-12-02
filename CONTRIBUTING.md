# Contributing to BlitzOS

Thanks for taking a look. BlitzOS is a fork of AtlasOS `0.4.1`, so the same
rules apply: keep changes small, explain *why* a tweak exists, and never ship
something you have not tested on a clean Windows install.

## Ground rules

- **GPL-3.0.** By contributing you agree your changes are licensed under the
  same terms as the rest of the project. See [LICENSE](LICENSE).
- **No ISO, no binaries of Windows.** The deliverable is an AME Wizard
  playbook (`.apbx`). Do not add Windows images, activation tools or cracks.
- **No telemetry or phone-home.** The playbook and the site must work offline.
- **Keep it reversible.** Every tweak should have a way back in the `Blitz`
  folder after install.

## What to change

| Area | Files |
|---|---|
| Branding (name, colours, assets) | `tools/make-assets.ps1`, `tools/rebrand.ps1` |
| Tweaks / modules | `blitz/src/playbook/Configuration/` |
| Manifest, requirements, options | `blitz/src/playbook/playbook.conf` |
| Landing page | `site/` |
| Docs | `README.md`, `DOCS.md`, `CHANGES.md` |

`atlas-src/` and `blitz/` are generated working copies. Edit the generators
(`tools/`) or upstream source, not the generated tree, or your change will be
lost on the next `build.ps1 -Fresh`.

## Build

```powershell
# assets -> rebrand -> package
powershell -ExecutionPolicy Bypass -File .\build.ps1

# start from a pristine AtlasOS 0.4.1 copy
powershell -ExecutionPolicy Bypass -File .\build.ps1 -Fresh
```

Requirements: Windows 10/11, PowerShell 5.1+, 7-Zip, internet for the first
fetch of the upstream source.

## Test before you open a PR

The maintainers cannot test every configuration. Please say what you tested:

- Windows build (`winver`) and edition
- fresh install vs. existing install
- which options you selected in AME Wizard
- what broke, with the relevant log line

Do **not** test on your daily driver without a backup. BlitzOS has no built-in
restore point; rolling back means reinstalling Windows.

## Pull requests

1. Fork, branch, make the change.
2. Rebuild and confirm `dist\BlitzOS_v*.apbx` is produced.
3. Update `CHANGES.md` for anything user-visible.
4. Describe the change and the test setup in the PR.

## Attribution

BlitzOS is based on AtlasOS by the Atlas team (https://atlasos.net). If you add
code or assets from another project, keep its licence and attribution.
