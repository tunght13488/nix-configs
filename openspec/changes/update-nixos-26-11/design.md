# Design

## Context

See proposal.md for motivation. `flake.nix` currently selects `nixos-26.05`, `home-manager/release-26.05`, and `nixvim/nixos-26.05`; all three corresponding 26.11 branches exist. Home Manager follows the root `nixpkgs` input, while the same root package set also feeds the NixOS configuration, standalone Home Manager configuration, and development shells.

The independent `nixpkgs-2511` input supplies only MySQL 8.0 through `mysql80-packages`. Both NixOS and Home Manager deliberately retain state version `25.11`. The repository already provides build-only targets and a human-run `make os-boot` path for major desktop upgrades.

## Goals / Non-Goals

**Goals:**

- Move the primary NixOS, Home Manager, and Nixvim release branches together with the smallest coherent lockfile change.
- Preserve compatibility pins, overlay ordering, state versions, and existing service behavior unless 26.11 requires a targeted fix.
- Prove that both exposed configurations build before handing activation to the user.
- Retain a previous bootable generation for recovery.

**Non-Goals:**

- Preemptively rewriting modules or overrides for hypothetical upstream changes.
- Counter-pinning ordinary package-version drift or adding more legacy package sets.
- Restructuring the flake, overlays, development shells, or activation tooling.

## Decisions

### D1: Upgrade the three release branches as one unit

Change the root nixpkgs, Home Manager, and Nixvim URLs to their matching 26.11 branches and retain `home-manager.inputs.nixpkgs.follows = "nixpkgs"`.

- Upgrading only nixpkgs would leave Home Manager on a mismatched module line and Nixvim on an older integration line.
- Switching the root input to `nixos-unstable` is rejected because the repository uses stable release branches with a separate, intentional unstable overlay.
- Do not add `follows` relationships that are not already present merely to reduce lock nodes.

### D2: Refresh only the selected inputs

Use a selective lock update for `nixpkgs`, `home-manager`, and `nixvim`, then inspect the diff. Transitive lock changes required by those inputs are acceptable; unrelated direct inputs, especially `nixpkgs-2511` and `nixpkgs-unstable`, must not be refreshed.

A full `make update` is rejected because it advances every input and obscures release-upgrade regressions with unrelated updates.

### D3: Preserve existing compatibility and state boundaries

Leave `nixpkgs-2511` on `nixos-25.11`, keep `mysql80-packages` and its system overlay wiring unchanged, and keep both state-version values at `25.11`. `nixos/mysql.nix` should continue to consume plain `pkgs.mysql80` with no datadir migration.

Do not proactively remove the nono, LiteLLM, PHP, Docker, or other overrides. Evaluate them on 26.11 and change only one that actually fails or whose required behavior changed. Preserve the established `modifications`-before-`phps` overlay order.

### D4: Treat build fallout as local compatibility work

Run flake evaluation and both configuration builds after the branch bump. Fix each reported incompatibility in the module or package expression that owns it, then rerun both builds. Prefer upstream 26.11 option replacements over new compatibility shims; do not broaden the change into package upgrades or cleanup that the build does not require.

The NixOS and Home Manager builds are complementary gates: the former covers system modules and the MySQL side-pin, while the latter covers Home Manager and Nixvim options.

### D5: Make release references durable where behavior is specified

Update `AGENTS.md` to describe the 26.11 convention and its Home Manager module-source branch. In the `obsidian-app` delta, replace the hard-coded 26.05 input name with "the primary stable nixpkgs input"; this preserves the sourcing requirement without coupling it to one release. Leave archived changes, in-flight changes, generated OpenWiki files, and historical rationale comments alone.

## Risks / Trade-offs

- [NixOS, Home Manager, or Nixvim option changes break evaluation] → Use the reported error to make the smallest owner-local migration, then rerun both build targets.
- [Custom overrides fail against newer package sources] → Repair only the failing override; substitutions and fixed-output hashes must fail loudly rather than being bypassed.
- [Selective lock resolution still introduces unexpected churn] → Review `git diff -- flake.nix flake.lock` and verify unrelated direct input revisions before building.
- [Build success does not prove the VMware desktop or services work] → Stage with `make os-boot`, reboot, and perform focused desktop, Nixvim, Obsidian, PHP, and MySQL smoke tests.
- [A display-manager restart during activation can strand the GNOME session] → Do not use plain `make os` for this major upgrade; use the existing boot-first process.
- [MySQL 8.0 remains upstream-EOL on the 25.11 side-pin] → Preserve the existing accepted risk and verify the running version remains 8.0.x; do not silently migrate the datadir.

## Migration Plan

1. Change the three flake input URLs and current-release documentation; keep the Obsidian delta as the only spec-level change.
2. Selectively update the three lock entries and review the complete diff for branch parity, the Home Manager `follows` edge, unrelated input revisions, overlay wiring, and unchanged state versions.
3. Run `nix flake show --no-write-lock-file`, `make os-build`, and `make home-build`. Resolve only observed 26.11 incompatibilities and repeat until both builds pass.
4. Run `make format` and review the final diff. The agent stops at build validation.
5. The user runs `make os-boot`, reboots, and confirms GDM and the GNOME default session start. After a successful boot, the user runs `make home`.
6. Smoke-test Nixvim, Obsidian, `php82.vm.local`, `php83.vm.local`, and MySQL (`systemctl status mysql` and `mysql -e 'SELECT VERSION();'` returning 8.0.x).

If the upgraded system fails to boot or the desktop fails, select the previous generation in GRUB and diagnose from a TTY. If only Home Manager fails after activation, restore its previous generation. Rollback does not require a database migration because this change leaves MySQL on 8.0 and does not alter state versions.

## Open Questions

None.
