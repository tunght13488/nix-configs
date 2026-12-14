# Tasks

## 1. Bump the pinned Orca version

- [x] 1.1 In `pkgs/orca.nix`, change `version` from `"1.4.279"` to `"1.4.309"`; verify `git diff` shows only the `version` and `hash` lines changed
- [x] 1.2 Run `nix store prefetch-file --json https://github.com/stablyai/orca/releases/download/v1.4.309/orca-linux.AppImage` and paste the printed `hash` (SRI form) into `pkgs/orca.nix`; verify the new hash differs from the old one
- [x] 1.3 Run `make format` and verify it reflows `pkgs/orca.nix` only if the hash line changed shape

## 2. Verify

- [x] 2.1 Run `make home-build` and verify the home-manager configuration builds (this realizes `pkgs.orca-app`, confirming the new version and hash resolve)
- [x] 2.2 Run `nix build .#orca-app` and verify `./result/bin/orca-ide --version` reports `1.4.309`; if the CLI does not support `--version`, verify instead with `nix eval --raw .#orca-app.version` printing `1.4.309` and the `orca-ide` symlink existing in `./result/bin`
- [x] 2.3 Run `timeout 15 ./result/bin/orca-ide serve --help` and verify the `--supervise`, `--no-pairing`, and `--port` flags are still accepted (usage listing or clean exit passes; an "unknown flag" error fails; a hang means the CLI ignores `--help` — stop it and report)
- [x] 2.4 Report to the user that the build is verified and ask them to run `make home` to apply (agents must not run `make home` per AGENTS.md); home-manager restarts `orca-server` automatically since its `ExecStart` store path changes

## Workflow follow-up

- Archive the change after the project's review requirements are satisfied.
