# Tasks

## 1. Refresh the flake lockfile

- [ ] 1.1 Run `make update`, then inspect `git diff -- flake.nix flake.lock` and verify that all direct inputs refreshed only within their existing URL constraints, transitive changes come from the update, `flake.nix` is unchanged, and Home Manager still follows root `nixpkgs`.
- [ ] 1.2 Verify with `rg -n '(system|home)\.stateVersion|nixpkgs-2511|mysql80-packages|nixpkgs.follows' flake.nix nixos home-manager overlays` that both state versions remain `25.11`, the MySQL compatibility input remains on `nixos-25.11`, and the overlay and follows wiring are unchanged.

## 2. Validate the refreshed configurations

- [ ] 2.1 Run `nix flake show --no-write-lock-file` and `make os-build`; repair only observed NixOS, package, or overlay incompatibilities in their owning files and repeat both commands until they succeed.
- [ ] 2.2 Run `make home-build`; repair only observed Home Manager or Nixvim incompatibilities in their owning files, repeat until the build succeeds, and rerun `make os-build` after any compatibility edit to confirm both outputs still build.

## 3. Review the completed update

- [ ] 3.1 Run `make format` if any Nix files changed, then run `git diff --check` and `openspec validate update-flake --strict`; rerun `make os-build` and `make home-build` after any final formatting or compatibility edit and confirm both still pass.
- [ ] 3.2 Review the final diff and verify it contains only the lockfile refresh and required compatibility fixes, with no input URL, follows, state-version, generated-file, activation, or unrelated configuration changes; report that runtime smoke testing remains for the user after activation.
