# Proposal

## Why

The custom-package audit found that `pkgs/orca.nix` pins Orca 1.4.326 while upstream's latest stable release is [v1.4.328](https://github.com/stablyai/orca/releases/tag/v1.4.328). Updating keeps both the desktop IDE and the headless server on the current upstream release without disturbing packages that are already current or intentionally pinned for compatibility.

## What Changes

- Repin the Orca AppImage from v1.4.326 to v1.4.328 and replace its fixed-output hash with the prefetched hash.
- Preserve the existing `orca-app` package interface, `orca-ide` entry point, Home Manager installation, desktop integration, and headless server configuration.
- Leave GitHub Copilot 1.8.0, Herdr Core 0.1.23, Herdr App 0.1.21, legacy Herdr 0.9.5, JetBrains Toolbox 3.10.2.90612, Nono 0.84.0, Obsidian 1.16.2, and Postman 12.42.3 unchanged because they already match the latest stable upstream versions checked on 2026-12-30.
- Leave Maven 3.6.3 and Prisma 5.17.0 unchanged because existing toolchains require those exact versions.
- Keep `flake.lock` and all flake inputs unchanged; the Orca update uses its existing fixed-output package source.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `orca-app`: update the pinned official Linux release requirement and reproducible-source scenario from v1.4.326 to v1.4.328. Installation, desktop integration, CLI availability, screen-reader isolation, and headless server requirements remain unchanged.

## Impact

- **Code**: `pkgs/orca.nix` only; update `version` and `hash`.
- **Dependencies**: Orca desktop IDE 1.4.326 → 1.4.328 from the existing `stablyai/orca` `orca-linux.AppImage` release asset.
- **Systems**: the `tung@nixos-vmware` Home Manager configuration, including both the desktop package and the `orca-server` user service that consumes `pkgs.orca-app`.
- **Verification**: build the package and Home Manager configuration, confirm the packaged version and `orca-ide` entry point, and check that the server command's existing flags remain supported. The user applies the verified configuration with `make home`.
