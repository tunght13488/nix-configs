# Proposal

## Why

`pkgs/orca.nix` pins Orca 1.4.309, while upstream's latest stable release is [v1.4.326](https://github.com/stablyai/orca/releases/tag/v1.4.326). Updating keeps the desktop IDE and headless server current and brings in upstream's accumulated fixes, including a terminal crash fix in the latest release.

## What Changes

- Bump the pinned Orca AppImage from v1.4.309 to v1.4.326, the latest stable release at planning time, and replace its fixed-output hash with the prefetched hash.
- Preserve the existing `orca-app` package interface, `orca-ide` entry point, Home Manager installation, and headless server configuration.
- Do not change flake inputs or migrate the headless server to a different upstream artifact.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `orca-app`: update the pinned official Linux release requirement and reproducible-source scenario from v1.4.309 to v1.4.326. Installation, desktop integration, CLI availability, screen-reader isolation, and headless server requirements remain unchanged.

## Impact

- **Code**: `pkgs/orca.nix` only; update `version` and `hash`.
- **Dependencies**: Orca desktop IDE 1.4.309 → 1.4.326 from the existing `stablyai/orca` `orca-linux.AppImage` release asset.
- **Systems**: the `tung@nixos-vmware` Home Manager configuration, including both the desktop package and the `orca-server` user service that consumes `pkgs.orca-app`.
- **Verification**: build the package and Home Manager configuration, confirm the packaged version and `orca-ide` entry point, and check that the server command's existing flags remain supported. The user applies the verified configuration with `make home`.
