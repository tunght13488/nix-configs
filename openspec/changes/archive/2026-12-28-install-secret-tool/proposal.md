# Proposal

## Why

The `secret-tool` command is not currently on `tung`'s PATH, so Secret Service keyring operations cannot be performed from the terminal. The existing `libsecret` reference in `nixos/nix-ld.nix` supplies libraries for dynamically linked binaries, but does not install the CLI in a user profile.

## What Changes

- Install `libsecret`, whose `meta.mainProgram` is `secret-tool`, through the existing `home.packages` list in `home-manager/home.nix`.
- Make `secret-tool` available in `tung`'s shell after Home Manager activation.
- Leave the Nix-LD library configuration unchanged.
- Do not configure a Secret Service daemon or keyring, migrate secrets, or grant `secret-tool` access inside `pi-box` sandboxes.

Assumption (minor, recorded rather than asked): "install secret-tool" means a user-scoped interactive CLI for `tung`, matching the existing Home Manager package setup. System-wide installation and Secret Service backend behavior are outside this change.

## Capabilities

### New Capabilities

- `secret-tool-cli`: Availability of the `secret-tool` command in `tung`'s Home Manager environment for Secret Service keyring operations.

### Modified Capabilities

<!-- None: no existing capability defines secret-tool or Secret Service CLI requirements. -->

## Impact

- `home-manager/home.nix`: one `libsecret` entry in the existing `home.packages` list.
- The Home Manager profile gains the `libsecret` package and its `secret-tool` executable; no overlay or custom derivation is needed.
- Verification uses the agent-safe `make home-build`; activation with `make home` remains a human step.
- No flake inputs, NixOS packages, Nix-LD libraries, services, keyrings, or sandbox profiles change.
