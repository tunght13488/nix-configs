# Tasks

## 1. Update the release inputs

- [x] 1.1 In `flake.nix`, change `nixpkgs` to `nixos-26.11`, `home-manager` to `release-26.11`, and `nixvim` to `nixos-26.11`; verify with `rg -n '26\.05|26\.11|nixpkgs.follows' flake.nix` that only the intended branches changed and Home Manager still follows root nixpkgs.
- [x] 1.2 Run `nix flake lock --update-input nixpkgs --update-input home-manager --update-input nixvim`; inspect `git diff -- flake.nix flake.lock` and verify that unrelated direct input revisions, especially `nixpkgs-2511` and `nixpkgs-unstable`, are unchanged apart from transitive resolution required by the three selected inputs.
- [x] 1.3 Update the current-release convention and Home Manager module-source URL in `AGENTS.md` from 26.05 to 26.11; verify the edited statements name 26.11 while retaining the `nixpkgs-2511` exception and without editing archived changes or generated OpenWiki files.

## 2. Migrate the NixOS configuration

- [x] 2.1 Run `nix flake show --no-write-lock-file` and `make os-build`, repair only observed 26.11 evaluation, module, package, or overlay failures in their owning files, and repeat until both commands succeed.
- [x] 2.2 Review the NixOS diff and verify `nixpkgs-2511` still supplies `pkgs.mysql80` through `mysql80-packages`, overlay ordering is preserved, `nixos/mysql.nix` needs no datadir change, and `system.stateVersion` remains `25.11`.

## 3. Migrate the Home Manager configuration

- [x] 3.1 Run `make home-build`, repair only observed Home Manager or Nixvim 26.11 failures in their owning modules, and repeat until the build succeeds with `home.stateVersion` still set to `25.11`.
- [x] 3.2 Verify the Obsidian AppImage package against the modified requirement by confirming `pkgs/obsidian.nix` still wraps the official pinned AppImage without using nixpkgs' `obsidian` or `pkgs.unstable`, then build the flake output with `NIXPKGS_ALLOW_UNFREE=1 nix build .#obsidian --impure`.

## 4. Validate and hand off

- [x] 4.1 Run `make format`, `git diff --check`, and `openspec validate update-nixos-26-11 --strict`; rerun `make os-build` and `make home-build` after any final compatibility or formatting edits and confirm both still pass.
- [x] 4.2 Review the final diff for unintended input, state-version, overlay, or generated-file changes, then provide the user with the boot-first handoff: `make os-boot`, reboot and verify GDM/GNOME, `make home`, and the Nixvim, Obsidian, PHP-site, and MySQL 8.0 smoke tests from design.md; do not run activation commands as the agent.
