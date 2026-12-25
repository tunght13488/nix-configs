# Design

## Context

See proposal.md - Why. Current state that shapes the approach:

- `pkgs.openssl` is already in the system closure: `nixos/nix-ld.nix` lists it in `programs.nix-ld.libraries`, and `nixos/litellm.nix` puts `lib.getBin pkgs.openssl` on the litellm service's scoped `path`. Neither puts `openssl` on the system PATH.
- `nixos/configuration.nix` already has an `environment.systemPackages = with pkgs; [ ... ]` block; `nixos/redis.nix` shows the same idiom for a machine-level CLI (`redis-cli`).
- This repo's agent-safe build target is `make os-build`; `make os` and `make os-boot` are human-only.
- New files must be `git add`ed before Nix evaluation; this change adds no files.

## Goals / Non-Goals

**Goals:**

- `openssl` resolvable on the system PATH, from nixpkgs, with the smallest possible diff.
- No new flake inputs, overlays, packages, modules, or service definitions.

**Non-Goals:**

- User-scoped (home-manager) installation; see Decision 1 for the flip condition.
- Changing `nixos/nix-ld.nix` or `nixos/litellm.nix`.
- openssl configuration files, environment variables, CA trust changes, or a devShell entry.

## Decisions

1. **NixOS `environment.systemPackages`, not `home.packages`.** System-wide covers every user and non-interactive contexts (sudo, systemd units, scripts that do not load the home-manager profile), and matches the existing machine-level CLI precedent (`redis-cli`). Alternative: `home.packages` in `home-manager/home.nix`, matching the `dns-tools` capability — narrower (only `tung`, only after `make home`). If the user wants user scope, this is a one-line change in a different file with a different build target, and the spec's first requirement should be reworded from system PATH to the user's PATH.
2. **Plain `pkgs.openssl` from the pinned `nixos-26.11` nixpkgs.** No `pkgs.unstable.openssl` and no overlay, so the PATH binary is the same derivation the nix-ld libraries and litellm service already use and the closure gains no new openssl build.
3. **One entry in the existing block, no new module.** Repo convention puts system packages in `nixos/configuration.nix`; a dedicated module for one package is not worth the file.

## Risks / Trade-offs

- [The change is inert until a human rebuilds] → tasks stop at `make os-build`; applying (`make os`, or `make os-boot` + reboot) stays a human step.
- [Duplicate openssl in the closure] → none new: the derivation is already referenced by nix-ld and litellm; only the profile symlink is added.
- [Future version drift if openssl is ever overridden] → keep the single `pkgs.openssl` reference; do not add an override in this change.

## Migration Plan

1. Add `openssl` to `environment.systemPackages` in `nixos/configuration.nix`.
2. `make format`, then `make os-build` to prove evaluation and build.
3. Human applies with `make os` (or `make os-boot` + reboot for a major upgrade), then verifies `command -v openssl` and `openssl version`.
4. Rollback: remove the line and rebuild; nothing else depends on it.
