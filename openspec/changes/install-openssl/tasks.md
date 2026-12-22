# Tasks

## 1. Install openssl on the system PATH

- [x] 1.1 Add `openssl` to the existing `environment.systemPackages = with pkgs; [ ... ]` block in `nixos/configuration.nix`; verify `rg -n 'openssl' nixos/configuration.nix` shows exactly one entry and that it sits inside that block.
- [x] 1.2 Run `make format`; verify `git diff --stat` shows the only change is the added `openssl` line in `nixos/configuration.nix`.

## 2. Verification

- [x] 2.1 Run `make os-build` and verify it finishes without evaluation or build errors.
- [x] 2.2 Verify the built system provides the tool on the system profile PATH by running `result/sw/bin/openssl version`; it must print an OpenSSL version string and exit 0.
- [x] 2.3 Verify the existing consumers are untouched: `git diff --name-only` lists only `nixos/configuration.nix`, and `rg -n 'openssl' nixos/nix-ld.nix nixos/litellm.nix` still shows the nix-ld library entry and the litellm service `path` entry.

## Workflow follow-up

- Human applies the configuration with `make os` (or `make os-boot` plus a reboot during a major upgrade), then verifies `command -v openssl` and `openssl version` in a shell.
- Archive the change once that verification passes.
