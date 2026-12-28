# Tasks

## 1. Install and verify secret-tool

- [ ] 1.1 Add `libsecret` to the existing `home.packages = with pkgs; [ ... ]` list in `home-manager/home.nix`; verify `rg -n 'libsecret' home-manager/home.nix` shows exactly one entry inside that list.
- [ ] 1.2 Run `make format`; verify `git diff -- home-manager/home.nix` contains only the added `libsecret` package entry.
- [ ] 1.3 Run `make home-build`, then `nix build '.#homeConfigurations."tung@nixos-vmware".config.home.path'`; verify both builds succeed and `./result/bin/secret-tool --help` prints usage information and exits 0 without accessing a keyring.
- [ ] 1.4 Verify the implementation scope with `git diff --exit-code -- nixos/nix-ld.nix` and `git diff --name-only -- home-manager nixos`; the first command must produce no diff and the second must list only `home-manager/home.nix`.

## Workflow follow-up

- The user runs `make home`, opens a new shell, and verifies `command -v secret-tool` prints a `/nix/store` path and `secret-tool --help` exits 0.
- Archive the change after activation and the user smoke test succeed.
