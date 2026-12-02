# Security policy

## Supported versions

| Version | Supported |
|---|---|
| 1.0.x | Yes |
| < 1.0 | No |

## What BlitzOS is

BlitzOS is an **AME Wizard playbook**, not a Windows distribution. It contains
PowerShell scripts, registry files, YAML configuration and brand assets. It does
not include, patch or activate Windows, and it does not phone home.

## Reporting a vulnerability

Please **do not open a public issue** for a security problem.

1. DM a maintainer on Discord: https://discord.gg/gtjEQ3BHav
2. Include:
   - the BlitzOS version (`1.0.0`) and Windows build (`winver`)
   - the file or tweak involved
   - steps to reproduce
   - impact (privilege escalation, data loss, network exposure, ...)

You should get an acknowledgement within a few days. Once a fix is ready we
will credit you in `CHANGES.md` unless you ask to stay anonymous.

## Scope

In scope:

- the playbook itself (`blitz/src/playbook/`)
- the build scripts (`build.ps1`, `tools/`)
- the website (`site/`)

Out of scope:

- vulnerabilities in Windows, AME Wizard or third-party tools
- issues caused by running the playbook on a modified or unsupported install
- social engineering

## A note on trust

Applying any playbook runs code with administrator rights. Read what you run.
You can inspect every file in this repository, and `build.ps1` rebuilds the
package from source. Compare the SHA-256 of any download with the value in
`dist/SHA256SUMS.txt`.
