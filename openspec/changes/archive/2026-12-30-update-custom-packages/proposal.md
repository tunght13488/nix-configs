# Proposal

## Why

Seven custom-installed packages have newer stable upstream releases, leaving the user profile and pi-box runtime behind upstream. Refresh their explicit pins while preserving the repository's intentional compatibility pins and avoiding an unrelated flake-input update.

## What Changes

- Repin Herdr Core from 0.1.21 to 0.1.23, including its source revision/hash and Ghostty Zig dependency hash.
- Repin Herdr App from 0.1.16 to 0.1.21, including both Linux archive hashes and the agent-guide hash.
- Repin GitHub Copilot from 1.5.0 to 1.8.0, Nono from 0.82.0 to 0.84.0, and Obsidian from 1.14.4 to 1.16.2 with verified artifact hashes.
- Repin JetBrains Toolbox from 3.9.0.88839 to 3.10.2.90612 and Postman from 12.20.4 to 12.42.3 in the existing custom package/overlay definitions, with a Postman fixup guard that limits patchelf to ELF files.
- Build and smoke-test the updated packages, then validate the Home Manager configuration and pi-box compatibility.
- Leave Orca 1.4.326 and legacy Herdr 0.9.5 unchanged because they are already current. Leave Maven 3.6.3 and Prisma 5.17.0 unchanged because existing toolchains require those exact versions.
- Keep `flake.lock` unchanged; these updates use the existing fixed-output package sources.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `herdr-core`: Advance the required upstream source pin from v0.1.21 to v0.1.23.
- `jetbrains-toolbox`: Advance the required upstream build to 3.10.2.90612 and keep the unrelated-package guarantee scoped to packages not intentionally repinned by this change.
- `postman-app`: Advance the required upstream pin to 12.42.3 and scope the file/consumer scenarios so they describe the Postman pin without prohibiting the concurrent Toolbox update.

Other updated packages already have version-agnostic requirements or no dedicated capability, so their requirements do not change.

## Impact

- Package definitions: `pkgs/herdr-core.nix`, `pkgs/herdr-app.nix`, `pkgs/github-copilot-app.nix`, `pkgs/nono.nix`, `pkgs/obsidian.nix`, and `pkgs/jetbrains-toolbox.nix`.
- Overlay: `overlays/default.nix` for the Postman version/source hash, stale version comments, and ELF-only patchelf guard.
- Consumers: Herdr desktop/CLI and generated agent guide, GitHub Copilot desktop, pi-box/Nono, Obsidian, JetBrains Toolbox, Postman, and the Orca service only insofar as the full Home Manager build must remain healthy.
- Specifications: `herdr-core`, `jetbrains-toolbox`, and `postman-app` delta specs.
- Validation: individual package builds/version checks, `make home-build`, and focused Nono/pi-box smoke tests. No system or Home Manager activation is included.
