# Proposal

## Why

The flake lockfile pins the exact upstream revisions used by the NixOS and Home Manager configurations. Refreshing those revisions picks up current fixes and package updates while retaining the repository's existing release-branch and compatibility-input boundaries.

## What Changes

- Refresh the lockfile for all declared flake inputs with the repository's existing `make update` workflow.
- Preserve every input URL and follows relationship, including the 26.11 NixOS, Home Manager, and Nixvim branches, the `nixpkgs-2511` MySQL 8.0 compatibility pin on `nixos-25.11`, and Herdr's `v0.9.5` tag.
- Repair only configuration incompatibilities exposed by evaluation or builds after the refresh; do not make unrelated package, module, or overlay changes.
- Keep `system.stateVersion` and `home.stateVersion` unchanged and leave activation to the user.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None. This is dependency and lockfile maintenance with no intended spec-level behavior change; `.openspec.yaml` sets `skip_specs: true`.

## Impact

- `flake.lock` and all NixOS, Home Manager, Nixvim, overlay, package, and development-shell outputs that consume the refreshed inputs.
- Existing files under `nixos/`, `home-manager/`, `overlays/`, `pkgs/`, or `modules/` may need targeted fixes only if the refreshed inputs expose an actual incompatibility.
- `flake.nix` input declarations, release branches, compatibility pins, follows relationships, and both state versions must remain unchanged.
- Validation requires `make os-build` and `make home-build`; neither configuration is activated by this change.
