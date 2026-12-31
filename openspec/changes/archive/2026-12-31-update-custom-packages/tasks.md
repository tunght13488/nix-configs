# Tasks

## 1. Update the pinned Orca release

- [x] 1.1 Run `nix store prefetch-file --json https://github.com/stablyai/orca/releases/download/v1.4.328/orca-linux.AppImage`; verify the download succeeds and the JSON contains an SRI `hash`.
- [x] 1.2 In `pkgs/orca.nix`, change `version` from `"1.4.326"` to `"1.4.328"` and replace `hash` with the value from 1.1; verify `git diff -- pkgs/orca.nix` changes only those two values and retains the existing release URL pattern.
- [x] 1.3 Run `make format` and `git diff --check`; verify `pkgs/orca.nix` remains limited to the version/hash change and no unrelated Nix files were reformatted.

## 2. Verify the package and Home Manager integration

- [x] 2.1 Run `nix build .#orca-app`; verify the build succeeds, `nix eval --raw .#orca-app.version` prints `1.4.328`, and `./result/bin/orca-ide` exists.
- [x] 2.2 Run `timeout 15 ./result/bin/orca-ide serve --help`; verify the output accepts or lists `--supervise`, `--no-pairing`, and `--port`, with no unknown-flag error (if the CLI ignores `--help`, stop it and report the verification limitation).
- [x] 2.3 Run `make home-build`; verify the `tung@nixos-vmware` Home Manager configuration builds successfully with the updated package.
- [x] 2.4 Run `git diff --exit-code -- flake.nix flake.lock home-manager/ai.nix pkgs/default.nix pkgs/github-copilot-app.nix pkgs/herdr-app.nix pkgs/herdr-core.nix pkgs/jetbrains-toolbox.nix pkgs/maven363.nix pkgs/nono.nix pkgs/obsidian.nix pkgs/prisma-engines_5.nix pkgs/prisma_5.nix`; verify all inputs, consumers, current packages, and compatibility pins remain unchanged.

## Workflow follow-up

- Tell the user the build is verified and ask them to run `make home` to apply it; agents must not run that target.
- Archive the change after the project's review requirements are satisfied.
