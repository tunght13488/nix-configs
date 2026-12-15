# Proposal

## Why

The host, standalone Home Manager profile, and Nixvim configuration are pinned to the 26.05 release branches. Moving all three to 26.11 keeps them on a supported, mutually compatible release line and picks up the package and module updates provided by the new release.

## What Changes

- Change `nixpkgs` from `nixos-26.05` to `nixos-26.11`, `home-manager` from `release-26.05` to `release-26.11`, and `nixvim` from `nixos-26.05` to `nixos-26.11`.
- Refresh the lock entries for those inputs while preserving Home Manager's `nixpkgs.follows` relationship and leaving unrelated direct inputs on their existing branches and revisions.
- Preserve `nixpkgs-2511` on `nixos-25.11` and the `mysql80-packages` overlay so the local development stack keeps MySQL 8.0.
- Keep `system.stateVersion` and `home.stateVersion` at `25.11`; a release upgrade does not imply a state-version migration.
- Repair only configuration incompatibilities exposed by evaluation or builds on 26.11, without broad package or module restructuring.
- Update current-release documentation and generalize the Obsidian spec's nixpkgs reference from a hard-coded release to the primary stable input.
- Build both configurations, then hand off activation through the existing boot-first NixOS upgrade process.

Non-goals:

- No migration from MySQL 8.0, no change to the unstable package overlay's application pins, and no unrelated input refresh.
- No activation by the agent and no state-version change.
- No cleanup of historical release references in archived changes or generated OpenWiki content.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `obsidian-app`: The official AppImage wrapper must use `appimageTools.wrapType2` from the primary stable nixpkgs input rather than naming the 26.05 branch explicitly; all other Obsidian behavior remains unchanged.

## Impact

- `flake.nix` and `flake.lock`: primary release-branch declarations and their selected lock entries.
- `nixos/`, `home-manager/`, `overlays/`, and `pkgs/`: existing configuration must continue to evaluate and build against 26.11; targeted compatibility fixes may be needed.
- `AGENTS.md`: current release-branch convention and Home Manager module-source URL.
- `openspec/specs/obsidian-app/spec.md`: receives the generalized stable-input requirement when the delta is synchronized.
- MySQL 8.0 remains sourced from the independent 25.11 compatibility input; both state versions remain unchanged.
- Validation requires `make os-build` and `make home-build`. The user stages NixOS with `make os-boot`, reboots, and then applies Home Manager with `make home`.
