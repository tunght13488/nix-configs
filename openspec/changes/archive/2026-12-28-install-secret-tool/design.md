# Design

## Context

See proposal.md - Why. `home-manager/home.nix` already has a `home.packages = with pkgs; [ ... ]` list for user-level tools. The pinned nixpkgs package `libsecret` declares `secret-tool` as its main program. `nixos/nix-ld.nix` also references `libsecret`, but only as a runtime library for unpackaged binaries.

The agent-safe verification target is `make home-build`; `make home` activates the configuration and is reserved for the user.

## Goals / Non-Goals

**Goals:**

- Install the CLI with one package-list entry and no new module or package definition.
- Verify the built Home Manager path contains a runnable `secret-tool` without accessing a keyring.

**Non-Goals:**

- Providing Secret Service storage, unlocking keyrings, or testing real secret reads and writes.
- Making the CLI available to other users or changing `pi-box` filesystem and D-Bus access.

## Decisions

1. **Use Home Manager `home.packages`, not NixOS `environment.systemPackages`.** The request is for `tung`'s interactive user environment, so the existing user package list is sufficient and avoids widening availability. The system-wide alternative would require a different specification and NixOS build verification.
2. **Use pinned `pkgs.libsecret`.** It already provides `secret-tool`; no unstable package, overlay, or custom derivation is needed. The Nix-LD reference remains independent and unchanged.
3. **Test only backend-independent CLI behavior.** `secret-tool --help` proves the executable runs without assuming a Secret Service daemon is configured. Actual keyring operations depend on the user's desktop session and are not acceptance criteria for package installation.

## Risks / Trade-offs

- [The CLI is installed but keyring commands fail without a backend] → Limit verification to resolution and `--help`; treat backend setup as a separate change if needed.
- [The change is inert until Home Manager activation] → Stop automated tasks at build verification and leave `make home` plus a new-shell smoke test to the user.
- [User scope does not satisfy a future all-users requirement] → Revisit the specification before moving the package to `environment.systemPackages`; do not silently broaden this change.

## Migration Plan

1. Add `libsecret` to `home.packages` in `home-manager/home.nix`.
2. Format and run `make home-build`, then smoke-test `secret-tool --help` from the built Home Manager path.
3. The user activates with `make home` and verifies `command -v secret-tool` in a new shell.
4. Roll back by removing the package entry and activating Home Manager again; no stored data is changed by this package-list edit.
