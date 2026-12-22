# Proposal

## Why

The `openssl` command-line tool is not installed on this VM: `command -v openssl` fails in an interactive shell, so certificate inspection, key generation, and `openssl s_client` debugging from the terminal all fail with "command not found". `pkgs.openssl` is already referenced by the system configuration (`nixos/nix-ld.nix` libraries and the scoped `systemd.services.litellm.path`), so the library and one service-scoped binary exist, but nothing puts `openssl` on the system PATH.

## What Changes

- Add `openssl` to `environment.systemPackages` in `nixos/configuration.nix` so the `openssl` binary is on the system PATH for every user and non-interactive context.
- Leave the existing `pkgs.openssl` references in `nixos/nix-ld.nix` and `nixos/litellm.nix` unchanged.
- Do not add openssl to home-manager, do not add an overlay or custom package, do not add a devShell entry, and do not change any NixOS service definition.

Assumption (minor, recorded rather than asked): "install openssl" is read as machine-level installation, so the package goes into NixOS `environment.systemPackages` rather than `home.packages`. The alternative — user-scoped installation in `home-manager/home.nix`, matching the `dns-tools` capability — is a one-line swap in a different file and a different rebuild target; if that was intended, this proposal's scope changes to home-manager only.

## Capabilities

### New Capabilities

- `openssl-cli`: The `openssl` command-line tool is available on the system PATH of the VM, installed declaratively from nixpkgs without overlays or custom derivations.

### Modified Capabilities

<!-- No existing capability's requirements change: no spec under openspec/specs/ mentions openssl, TLS, or certificates. -->

## Impact

- `nixos/configuration.nix`: one entry added to the existing `environment.systemPackages = with pkgs; [ ... ]` block.
- The NixOS system closure gains the `openssl` binary and its runtime dependencies (already present in the closure through `nix-ld` and the litellm service).
- Verification uses the agent-safe `make os-build`; applying the change (`make os` or `make os-boot`) remains a human step.
- No flake inputs, overlays, home-manager modules, or service definitions are touched.
