# BlitzOS ⚡

**Fast by default.**

BlitzOS is a fast, private and lightweight Windows build. It keeps your apps,
games and drivers working while stripping out the background noise: telemetry,
bloatware, ads and the services nobody needs.

- **Based on:** AtlasOS `v0.4.1`
- **Supports:** Windows 10 22H2 (`19045`) and Windows 11 24H2 (`26100`)
- **Format:** AME Wizard playbook (`.apbx`), not an ISO
- **License:** GPL-3.0

---

## What you get

| Area | BlitzOS |
|---|---|
| Privacy | Telemetry and data collection cut, group policies applied |
| Performance | Background services trimmed, latency tweaks, cleaner startup |
| Look | BlitzOS wallpaper, lock screen, dark theme, own icon and OEM branding |
| Control | Every tweak stays toggleable from the `Blitz` folder after install |
| Compatibility | Defender, updates and core isolation remain user choices |

After install Windows shows:

- **Boot entry:** `BlitzOS 10 v1.0.0` / `BlitzOS 11 v1.0.0`
- **Settings → About:** `Blitz Playbook v1.0.0`, manufacturer `BlitzOS`
- **`winver`:** `Blitz Playbook v1.0.0`
- **System logo:** BlitzOS mark

---

## Install

BlitzOS is applied **on top of a clean Windows install**. It does not ship Windows.

1. Install a **fresh, activated** Windows 10 22H2 or Windows 11 24H2.
2. Get [AME Wizard](https://ameliorated.io).
3. Drop `BlitzOS_v1.0.0.apbx` onto AME Wizard.
4. Pick your options, apply, reboot.

> Requirements are enforced by the playbook: fresh install, no pending updates,
> no third-party antivirus, internet connection, laptop plugged in.

This 1.0.0 build has **not been tested by the maintainer yet**. If you are the
first to run it, follow [TESTING.md](TESTING.md) and report the result.

See [DOCS.md](DOCS.md) for details, or
[RELEASE_NOTES_v1.0.0.md](RELEASE_NOTES_v1.0.0.md) for the release summary.

---

## Website

**Live:** https://adityagg13.github.io/BlitzOS/

`site/` is a static landing page — no framework, no build step, no third-party
calls. GitHub Actions deploys it to Pages on every push that touches `site/`.

```powershell
# no Python needed: tiny local server, opens http://localhost:8080
powershell -ExecutionPolicy Bypass -File .\tools\serve-site.ps1
```

Or any static server, e.g. `python -m http.server 8080 --directory site`.

Contents: hero with a live playbook mockup, what-it-changes cards, install
steps, switchable module list, wallpaper gallery, stats, FAQ, download card.
Details and deploy steps in [site/README.md](site/README.md).

---

## Build from source

Everything is reproducible from this repository.

```powershell
# one-shot: assets -> rebrand -> package
powershell -ExecutionPolicy Bypass -File .\build.ps1

# or rebuild from a pristine AtlasOS 0.4.1 copy
powershell -ExecutionPolicy Bypass -File .\build.ps1 -Fresh
```

Output: `dist\BlitzOS_v1.0.0.apbx` — a password-protected zip (password `malte`,
as AME expects). `dist\SHA256SUMS.txt` has the matching hash.

CI (`.github/workflows/build.yml`) rebuilds on a `v*` tag or manual run and
uploads the package as a workflow artifact. Publishing the GitHub release stays
manual so the notes and hash always match the file you tested.

### Layout

```
atlas-src/          pristine AtlasOS v0.4.1 (reference, untouched)
blitz/              working fork that gets built
branding/           logo.svg, PNG marks, wallpapers, OEM logo
site/               static landing page (GitHub Pages ready)
tools/make-assets.ps1   regenerates the whole brand kit with GDI+
tools/rebrand.ps1       applies the BlitzOS identity to blitz/
tools/serve-site.ps1    local static server for site/ (no Python needed)
dist/               release artifacts (`.apbx` + `SHA256SUMS.txt`)
```

### Requirements to build

- Windows 10/11, PowerShell 5.1+
- [7-Zip](https://7-zip.org) (used to package the `.apbx`)

---

## Legal

BlitzOS is a **modification**, not a Windows distribution.

- **No Windows ISO is redistributed.** The `.apbx` contains only scripts and
  assets and runs on Windows you already own and activated.
- BlitzOS inherits **GPL-3.0** from AtlasOS. Source is this repository.
- Full list of changes from AtlasOS 0.4.1: [CHANGES.md](CHANGES.md).
- How to build and contribute: [CONTRIBUTING.md](CONTRIBUTING.md).
- Report a vulnerability privately: [SECURITY.md](SECURITY.md).
- "Windows" is a trademark of Microsoft. BlitzOS is not affiliated with
  Microsoft or with the AtlasOS project.
- Based on AtlasOS by the Atlas team — https://atlasos.net

---

## Links

| Thing | Value |
|---|---|
| Website | `https://adityagg13.github.io/BlitzOS/` |
| Source | `https://github.com/adityagg13/BlitzOS` |
| Download | `https://github.com/adityagg13/BlitzOS/releases/latest` |
| Discord | `https://discord.gg/gtjEQ3BHav` |
| YouTube | `https://youtube.com/@developerruntime` |

The playbook's "Learn more" buttons still open Discord. Once a custom domain is
live, point them at the site in `tools/rebrand.ps1` (`$Website`) and rebuild.
