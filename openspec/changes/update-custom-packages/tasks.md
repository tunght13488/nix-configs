# Tasks

## 1. Herdr packages

- [x] 1.1 Repin `pkgs/herdr-core.nix` to v0.1.23 at revision `d21484342a1431b018f41e753b328ad049983649`, refresh the source and Ghostty Zig dependency hashes, and verify `nix build .#herdr-core` succeeds and `result/bin/hc --version` reports 0.1.23.
- [x] 1.2 Repin `pkgs/herdr-app.nix` to 0.1.21, refresh the x86_64/aarch64 archive and agent-guide hashes, and verify `nix build .#herdr-app` succeeds and `nix eval --raw '.#packages.x86_64-linux.herdr-app.version'` prints 0.1.21.

## 2. Standalone binary packages

- [x] 2.1 Repin `pkgs/github-copilot-app.nix` to 1.8.0 with its new AppImage hash, and verify `NIXPKGS_ALLOW_UNFREE=1 nix build .#github-copilot-app --impure` succeeds and the built package version is 1.8.0.
- [x] 2.2 Repin `pkgs/nono.nix` to 0.84.0 with its new release-archive hash, and verify `nix build .#nono` succeeds and `result/bin/nono --version` reports 0.84.0.
- [x] 2.3 Repin `pkgs/obsidian.nix` to 1.16.2 with its new AppImage hash, and verify `NIXPKGS_ALLOW_UNFREE=1 nix build .#obsidian --impure` succeeds and the built package version is 1.16.2.

## 3. Unstable overlay packages

- [x] 3.1 Repin `pkgs/jetbrains-toolbox.nix` to 3.10.2.90612, refresh its unpacked-source hash and stale nixpkgs comments, and verify the package builds and `jetbrains-toolbox --version` prints 3.10.2.90612.
- [x] 3.2 Repin `unstable.postman` in `overlays/default.nix` to 12.42.3, refresh its source hash and stale nixpkgs comments, add the ELF-only patchelf fixup guard for the bundled shell helper, and verify `nix eval --raw '.#nixosConfigurations.nixos-vmware.pkgs.unstable.postman.version'` prints 12.42.3 and the x86_64 package builds.

## 4. Integration validation

- [x] 4.1 Run `make format` and `git diff --check`; verify formatting completes without introducing unrelated package changes or whitespace errors.
- [x] 4.2 Run `make home-build`, then verify the built generation reports Nono 0.84.0 and `result/home-path/bin/pi-box --version` completes successfully through the new sandbox runtime.
- [x] 4.3 Run `git diff --exit-code -- flake.nix flake.lock home-manager/home.nix pkgs/orca.nix pkgs/maven363.nix pkgs/prisma-engines_5.nix pkgs/prisma_5.nix` and confirm all intentionally unchanged inputs, package entries, and compatibility pins have no diff.
