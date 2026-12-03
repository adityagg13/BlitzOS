# Changes from the upstream 0.4.1 playbook

BlitzOS is a derivative of the GPL-3.0 upstream 0.4.1 playbook. Upstream
attribution is recorded in [NOTICE](NOTICE). This file lists every change, as
required by the licence.

## Identity

| Field | Upstream 0.4.1 | BlitzOS 1.0.0 |
|---|---|---|
| Playbook name | upstream name | `BlitzOS` |
| Username | upstream username | `Blitz` |
| Title | upstream title | `BLITZ OS Playbook v1.0.0` |
| Version | `0.4.1` | `1.0.0` |
| UniqueId | upstream value | new, deterministic per version (`8A0658D9-68BB-5F5A-A10F-1E1D285B6516`) |
| Website | upstream site | removed - no site published |
| Install guide | upstream docs | removed - "Learn more" points at Discord |
| Git | upstream repository | `adityagg13/BlitzOS` |
| Links kept | Discord, upstream GitHub | Discord, YouTube, Instagram, GitHub |

## Filesystem

- Modules now live in `%windir%\BlitzModules`.
- Desktop folder is now `%windir%\BlitzDesktop`.
- Configuration folder is now `Configuration\blitz\`.
- PowerShell module pointer is now `.blitzPsModulesPath`.
- All references updated consistently (YAML, PowerShell, cmd, XML).

## Registry

- `HKLM\SOFTWARE\Blitz` replaces the upstream product key.

## Branding assets

| Asset | Change |
|---|---|
| `playbook.png` | Replaced with the BlitzOS icon |
| `Executables/user.png` | Replaced with the BlitzOS avatar |
| `Wallpapers\*` | Six images redrawn: `blitz-dark`, `blitz-light`, `blitz-rings-dark`, `blitz-rings-light`, `blitz-solid`, `lockscreen` |
| Upstream theme files | Renamed to `blitz-*.theme`; upstream version numbers dropped from file names and display names |
| `BlitzDesktop\*.url` | Upstream links replaced; Discussions renamed to Community |
| `Other\blitz-folder.ico` | New multi-size folder icon (16-256 px) replacing the upstream mark |

Brand palette: background `#06090E` / `#0E1B2E`, accent `#00E5FF` -> `#2E6BFF`.

## OEM information

- Boot entry description: `BlitzOS <10|11> v1.0.0`
- `OEMInformation\Manufacturer`: `BlitzOS`
- `OEMInformation\Model`: `Blitz Playbook v1.0.0`
- `OEMInformation\SupportURL`: project Discord
- `OEMInformation\SupportPhone`: **removed** (pointed at a site that does not exist)
- **Added** `OEMInformation\Logo` -> `%windir%\BlitzModules\oemlogo.bmp` (new,
  not present upstream)
- `RegisteredOrganization` (winver): `Blitz Playbook v1.0.0`

## Links and dead content

- Removed the `Website`, `Git` and `InstallGuide` manifest entries.
- Every "Learn more" button now opens the Discord invite.
- Removed 18 shortcuts that pointed at upstream docs, GitHub or the website.
- Removed `FUNDING.yml` and the upstream social/docs links.
- Removed the remaining upstream acknowledgement shortcut; attribution is kept
  in `NOTICE`, as GPL requires.

## Behaviour

None. No tweak, service, component or registry policy was added, removed or
altered beyond the string/path renames above. BlitzOS behaves exactly like the
upstream 0.4.1 release.

## Build changes

- Build with no `-Removals` so `SupportedBuilds` and `ProductCode` stay intact
  (the upstream dev script strips them for testing).
- Output renamed to `BlitzOS_v1.0.0.apbx`.
- `config-oem-information.yml` version placeholder renamed to
  `BlitzVersionUndefined`, and `local-build.ps1` updated to match.
- `tools/make-assets.ps1` regenerates the full brand kit (logo, avatar,
  wallpapers, lock screen, OEM BMP, folder icon).
- `tools/rebrand.ps1` applies the identity and verifies the result.
- `dist/SHA256SUMS.txt` is generated for every release.

## Upstream credit

See [NOTICE](NOTICE) for upstream attribution, copyright and licensing.
