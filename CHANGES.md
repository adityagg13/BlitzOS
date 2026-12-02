# Changes from AtlasOS 0.4.1

BlitzOS is a fork of [AtlasOS](https://github.com/Atlas-OS/Atlas) `v0.4.1`
(GPL-3.0). This file lists every change, as required by the license.

## Identity

| Field | AtlasOS 0.4.1 | BlitzOS 1.0.0 |
|---|---|---|
| Playbook name | `AtlasOS` | `BlitzOS` |
| Username | `Atlas` | `Blitz` |
| Title | `AtlasOS Playbook v0.4.1` | `BLITZ OS Playbook v1.0.0` |
| Version | `0.4.1` | `1.0.0` |
| UniqueId | `00000000-0000-4000-6174-6c6173203a33` | new, deterministic per version (`8A0658D9-68BB-5F5A-A10F-1E1D285B6516`) |
| Website | `atlasos.net` | removed - no site published |
| Install guide | `docs.atlasos.net/...` | removed - "Learn more" points at Discord |
| Git | `Atlas-OS/Atlas` | removed - no public repo yet |
| Links kept | Discord, GitHub (upstream) | Discord invite + YouTube channel |

## Filesystem

- `%windir%\AtlasModules` -> `%windir%\BlitzModules`
- `%windir%\AtlasDesktop` -> `%windir%\BlitzDesktop`
- `Executables\AtlasModules` -> `Executables\BlitzModules`
- `Executables\AtlasDesktop` -> `Executables\BlitzDesktop`
- `Configuration\atlas\` -> `Configuration\blitz\`
- `.atlasPsModulesPath` -> `.blitzPsModulesPath`
- All references updated consistently (YAML, PowerShell, cmd, XML).

## Registry

- `HKLM\SOFTWARE\Atlas` -> `HKLM\SOFTWARE\Blitz`

## Branding assets

| Asset | Change |
|---|---|
| `playbook.png` | Replaced with the BlitzOS icon |
| `Executables/user.png` | Replaced with the BlitzOS avatar |
| `Wallpapers\*` | Six images redrawn: `blitz-dark`, `blitz-light`, `blitz-rings-dark`, `blitz-rings-light`, `blitz-solid`, `lockscreen` |
| `Themes\atlas-*.theme` | Renamed to `blitz-*.theme`; upstream version numbers dropped from file names and display names |
| `BlitzDesktop\*.url` | Five Atlas links replaced; Discussions renamed to Community |
| `Other\blitz-folder.ico` | New multi-size folder icon (16-256 px) replacing the Atlas "A" |

Brand palette: background `#06090E` / `#0E1B2E`, accent `#00E5FF` -> `#2E6BFF`.

## OEM information

- Boot entry description: `BlitzOS <10|11> v1.0.0`
- `OEMInformation\Manufacturer`: `BlitzOS`
- `OEMInformation\Model`: `Blitz Playbook v1.0.0`
- `OEMInformation\SupportURL`: project Discord
- `OEMInformation\SupportPhone`: **removed** (pointed at a site that does not exist)
- **Added** `OEMInformation\Logo` -> `%windir%\BlitzModules\oemlogo.bmp` (new,
  not present in AtlasOS)
- `RegisteredOrganization` (winver): `Blitz Playbook v1.0.0`

## Links and dead content

- Removed the `Website`, `Git` and `InstallGuide` manifest entries.
- Every "Learn more" button now opens the Discord invite.
- Removed 18 shortcuts that pointed at AtlasOS docs, GitHub or the website.
- Removed `FUNDING.yml` and the upstream social/docs links.
- Kept one attribution link: `Blitz Utilities (Zusier).url` points at the
  upstream Atlas-Utilities source, as GPL requires.

## Behaviour

None. No tweak, service, component or registry policy was added, removed or
altered beyond the string/path renames above. BlitzOS behaves exactly like
AtlasOS 0.4.1.

## Build changes

- Build with no `-Removals` so `SupportedBuilds` and `ProductCode` stay intact
  (the upstream dev script strips them for testing).
- Output renamed to `BlitzOS_v1.0.0.apbx`.
- `config-oem-information.yml` version placeholder renamed to
  `BlitzVersionUndefined`, and `local-build.ps1` updated to match.
- `tools/make-assets.ps1` regenerates the full brand kit (logo, avatar,
  wallpapers, lock screen, OEM BMP, folder icon, OG card, favicon).
- `tools/rebrand.ps1` applies the identity and verifies the result.
- `dist/SHA256SUMS.txt` is generated for every release.

## Upstream credit

AtlasOS - https://atlasos.net - GPL-3.0.
BlitzOS is not affiliated with or endorsed by the Atlas team.
