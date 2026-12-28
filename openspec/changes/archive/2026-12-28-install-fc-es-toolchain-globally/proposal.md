# Proposal

## Why

The Fluent Commerce OMS backend (`fc-es-starter-pack`, Java 8) gets its toolchain only from the `devShells.fc-es-starter-pack` entry in `flake.nix`, activated per directory by direnv (`/home/tung/code/fc-es-starter-pack/.envrc` runs `use flake /home/tung/code/nix-configs/nix_main#fc-es-starter-pack`). Outside that direnv-loaded directory — other worktrees, editor terminals, scripts, ad-hoc shells — `java`, `mvn`, `node` and `jq` are not guaranteed, and every entry into the directory pays a direnv/nix-shell activation.

The four tools are in fact already installed globally by home-manager and resolve on this host today: `home.packages` in `home-manager/home.nix` lists `(pkgs.lib.hiPrio jdk8)`, `maven363` and `nodejs`, `home.sessionVariables` sets `JAVA_HOME` to `pkgs.jdk8`, and `home-manager/terminal.nix` enables `programs.jq`. Observed: `java -version` reports 1.8.0_514, `mvn -v` reports Apache Maven 3.6.3 on that JDK, `node --version` reports v24.22.3, `jq` resolves under `~/.nix-profile/bin`. The devShell therefore duplicates what the user profile already provides; the global install should be the single source and the shell should go.

## What Changes

- Remove the `fc-es-starter-pack` devShell (and its explanatory comment) from `devShells` in `flake.nix`.
- Remove the `fc-es-starter-pack` row from the dev-shell table in `AGENTS.md`, along with two other rows that are already stale — `middleware` and `v3` are commented out in `flake.nix` and not exposed — so the table lists only the shells the flake actually exposes (`prbot`, `fc-omx`). Trim the section's "PHP/Java/Node" phrase to "PHP/Node" for the same reason.
- Treat the existing home-manager install as the toolchain's source of truth: `jdk8` (hiPrio), `maven363`, `nodejs` in `home.packages`, `JAVA_HOME` in `home.sessionVariables`, `jq` via `programs.jq.enable`. No duplicate `jq` entry in `home.packages`, no new module, no overlay, no new package.
- **BREAKING** for the project directory: `/home/tung/code/fc-es-starter-pack/.envrc` points at the removed shell and will fail to load once it is gone. That file is outside this repository, so it is not edited here; removing or repointing it is a human step.
- Not changed: `pkgs/maven363.nix` (the 3.6.3 pin), the `prbot` and `fc-omx` devShells, overlays, flake inputs, and any NixOS-level configuration.

Assumption recorded rather than asked: "instead of nix shell" is read as removing the `fc-es-starter-pack` devShell rather than keeping it as a fallback. Because the four tools are already global, keeping the shell would make this change a no-op.

## Capabilities

### New Capabilities

- `fc-es-toolchain`: JDK 8, Maven 3.6.3, Node.js and jq are on `tung`'s PATH from the home-manager profile in every shell, with `JAVA_HOME` pointing at the JDK 8, and building or testing the OMS backend requires no project devShell or direnv activation.

### Modified Capabilities

- `pi-box-templates`: the `java8` template requirement no longer relies on a project devShell for the Java 8 JDK and Maven 3.6.3; it relies on the host's globally installed toolchain while still granting `~/.m2`.

## Impact

- `flake.nix`: `devShells` loses one entry; `nix flake show --no-write-lock-file` no longer lists `fc-es-starter-pack`.
- `AGENTS.md`: three table rows removed from the dev-shell list (`fc-es-starter-pack`, plus stale `middleware` and `v3`) and the section intro trimmed to the shells that remain.
- `home-manager/home.nix` and `home-manager/terminal.nix`: unchanged; this change verifies them rather than editing them.
- `openspec/specs/pi-box-templates/spec.md`: one requirement reworded through this change's delta spec.
- Outside this repository: `/home/tung/code/fc-es-starter-pack/.envrc` must be removed or repointed by the user, otherwise direnv errors in that directory.
- `openwiki/architecture/flake-and-entrypoints.md` mentions the shell; OpenWiki pages are generated, so they are regenerated rather than hand-edited.
- Verification uses the agent-safe targets (`nix flake show --no-write-lock-file`, `make home-build`); applying with `make home` remains a human step.
