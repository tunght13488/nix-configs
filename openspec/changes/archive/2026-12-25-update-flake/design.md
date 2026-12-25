# Design

## Context

See proposal.md for motivation. `flake.nix` declares nine direct inputs, with Home Manager following the root `nixpkgs` input. The root package set feeds NixOS, standalone Home Manager, overlays, packages, and development shells. `flake.lock` fixes the exact revisions, while `make update` runs `nix flake update` for the whole flake.

The primary NixOS, Home Manager, and Nixvim inputs use matching 26.11 branches. The independent `nixpkgs-2511` input supplies MySQL 8.0 through the `mysql80-packages` overlay and must remain on `nixos-25.11`. Both NixOS and Home Manager currently use state version `25.11`.

## Goals / Non-Goals

**Goals:**

- Refresh all direct inputs within their existing URL constraints and accept the resulting transitive lock changes.
- Keep the lockfile diff reviewable and preserve the existing input graph, compatibility overlays, and state versions.
- Prove that the NixOS and standalone Home Manager outputs evaluate and build from the refreshed lockfile.
- Limit any compatibility edits to failures actually reported by evaluation or builds.

**Non-Goals:**

- Changing release branches, tags, input URLs, follows relationships, or state versions.
- Selectively holding back direct inputs, counter-pinning ordinary package drift, or adding compatibility shims for hypothetical upstream changes.
- Restructuring the flake, overlays, packages, modules, or development shells.
- Activating either configuration or performing runtime smoke tests as the agent.

## Decisions

### D1: Use the repository's full-update workflow

Run `make update`, which invokes `nix flake update`, rather than updating selected inputs one by one. This change is a routine refresh of the whole lockfile, so selective updates would leave part of the requested work undone. The existing URLs continue to constrain each input: stable inputs remain on their declared release branches, `nixpkgs-unstable` remains on `nixos-unstable`, and Herdr remains on `v0.9.5`.

A release upgrade is rejected because it would require editing `flake.nix` and coordinating a different set of module migrations. No `flake.nix` edit is expected.

### D2: Review compatibility boundaries in the lockfile diff

Inspect `git diff -- flake.nix flake.lock` immediately after the refresh. Confirm that `flake.nix` is unchanged, Home Manager still follows root `nixpkgs`, and all direct inputs retain their declared branches or tags. Revisions may advance within those constraints, including `nixpkgs-2511` within `nixos-25.11`; the MySQL compatibility input is not required to keep its old revision.

Verify that `system.stateVersion` and `home.stateVersion` remain `25.11`, and that `mysql80-packages` still sources `mysql80` from `inputs.nixpkgs-2511`. Transitive lock-node churn is acceptable when it results from the full update; manual lockfile edits are not.

### D3: Use evaluation and both builds as compatibility gates

Run `nix flake show --no-write-lock-file`, then `make os-build` and `make home-build`. These checks cover the flake outputs, NixOS modules and MySQL side-pin, and standalone Home Manager with Nixvim.

If a check fails, make the smallest fix in the module, package, or overlay that owns the reported incompatibility. Prefer the upstream replacement for a removed option or package over a new workaround, and do not bypass hash or evaluation failures. Rerun both build targets after any compatibility edit so a fix in one output cannot silently break the other. Run `make format` only if Nix files are edited.

### D4: Stop at build validation and preserve rollback

Do not run `make os`, `make os-boot`, `make os-test`, or `make home`. Review the final diff for unintended input, state-version, generated-file, or unrelated configuration changes. Because nothing is activated, reverting the lockfile and any associated compatibility edits restores the previous definitions without a state migration; the currently installed generations remain untouched.

## Risks / Trade-offs

- [A full refresh introduces unrelated upstream regressions] → Review every direct-input movement and use both configuration builds to expose failures; keep only fixes required by the refreshed inputs.
- [Custom overlays or package overrides no longer match upstream sources] → Repair only the failing owner-local expression and preserve fixed-output verification rather than disabling it.
- [The MySQL compatibility input advances within 25.11] → Confirm it still supplies MySQL 8.0 through `mysql80-packages` and that no datadir or state-version migration is introduced.
- [Build success does not prove runtime behavior for the desktop, services, or every development shell] → Report that limitation and leave activation and focused runtime smoke tests to the user.
- [The refreshed result is unsuitable] → Revert `flake.lock` together with any compatibility edits before activation; no deployed-state rollback is needed.

## Migration Plan

1. Refresh the lockfile with `make update` and review the complete flake diff against the existing URL, follows, and state-version boundaries.
2. Evaluate the flake and build NixOS and Home Manager. Apply only observed compatibility fixes and repeat both builds until they pass.
3. Format any edited Nix files, check the final diff, and stop without activation.
4. If the update is abandoned before activation, revert the lockfile and compatibility edits together. The running system and Home Manager generation require no rollback action.

## Open Questions

None.
