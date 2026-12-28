# Design

## Context

See proposal.md - Why. Current state that shapes the approach:

- `flake.nix` `devShells` (per system) exposes `prbot`, `fc-es-starter-pack` and `fc-omx`. The `fc-es-starter-pack` shell is `pkgs.mkShell` with `buildInputs = [ pkgs.jdk8 pkgs.maven363 pkgs.nodejs pkgs.jq ]` and `JAVA_HOME = "${pkgs.jdk8}"`.
- `home-manager/home.nix` already provides the same set from the user profile: `home.packages` lists `(pkgs.lib.hiPrio jdk8)`, `maven363` and `nodejs`, and `home.sessionVariables` sets `JAVA_HOME = "${pkgs.jdk8}"`. `home-manager/terminal.nix` enables `programs.jq`.
- Both sides use the same nixpkgs input, the same four overlays and `allowUnfree = true`, so the profile and the shell resolve the same derivations.
- `pkgs/maven363.nix` (exposed by the `additions` overlay) is the 3.6.3 pin: `pkgs.maven` overridden with `jdk_headless = pkgs.jdk8_headless` and a 3.6.3 source. It stays.
- `AGENTS.md` lists the shell in the dev-shell table; `openwiki/architecture/flake-and-entrypoints.md` mentions it too, but OpenWiki pages are generated.
- The only consumer outside this repository is `/home/tung/code/fc-es-starter-pack/.envrc` (`use flake /home/tung/code/nix-configs/nix_main#fc-es-starter-pack`).
- pi-box rebuilds the sandboxed PATH from host PATH entries resolved to `/nix/store` (`launcher_path` in `home-manager/pi-box.sh`) and the base profile grants `/nix` read-only, so profile-installed tools resolve inside a sandbox; the `java8` template adds `~/.m2`.
- Repo policy: agent-safe targets are `make format`, `make home-build`, `nix flake show --no-write-lock-file`; `make home` is human-only; edits outside this repository are not made.

## Goals / Non-Goals

**Goals:**

- One source of the OMS toolchain: the user profile, with no duplicate devShell.
- A delete-only diff in code, plus the doc and spec updates that keep the repository truthful.
- No change to what the tools resolve to today.

**Non-Goals:**

- Changing `pkgs/maven363.nix`, pinning a Node.js major, or adding packages.
- Editing `/home/tung/code/fc-es-starter-pack/.envrc` (outside this repository).
- Hand-editing OpenWiki pages.
- Touching the other devShells, overlays, flake inputs, home-manager modules or NixOS configuration.

## Decisions

1. **Delete the devShell instead of keeping it as a fallback.** Alternative: keep it for a reproducible per-project pin — rejected, because the profile already resolves the identical derivations and a second copy only invites drift. Flip condition: if a project-scoped pin is wanted again, re-add a shell in its own change.
2. **Add nothing to the profile.** `jq` already comes from `programs.jq.enable`; adding `jq` to `home.packages` would duplicate it. Verified on this host: `java -version` 1.8.0_514, `mvn -v` Apache Maven 3.6.3 on that JDK, `node --version` v24.22.3, `jq` under `~/.nix-profile/bin`, `JAVA_HOME` set.
3. **Keep Node.js at the default `pkgs.nodejs`.** The removed shell used the same default attribute, so parity holds and no version pin is introduced.
4. **Docs: make the `AGENTS.md` table match the flake.** Remove the `fc-es-starter-pack` row and the two rows already stale before this change (`middleware` and `v3` are commented out in `flake.nix`, so `nix flake show` lists only `prbot` and `fc-omx`), and trim the intro phrase to "PHP/Node". No new prose section about a global toolchain; the `java8` pi-box row stays accurate because the template still grants `~/.m2`.
5. **pi-box: no profile or template change.** The base already grants `/nix` and rebuilds PATH from store-resolved host entries, so the global `java`, `mvn`, `node` and `jq` resolve inside a `java8` sandbox. Only the spec wording changes, via `specs/pi-box-templates/spec.md`.
6. **The project `.envrc` is a human step.** Editing files outside this repository is out of scope; tasks state explicitly that the user must delete or repoint it, because direnv in that directory fails once the shell attribute is gone.

## Risks / Trade-offs

- [direnv in the OMS project directory errors once the shell attribute is removed] → the human deletes or repoints `/home/tung/code/fc-es-starter-pack/.envrc` as part of applying; tasks call it out and it is not silently deferred.
- [Toolchain drifts from the project's expectations] → none introduced: same derivations as the removed shell, `pkgs/maven363.nix` untouched.
- [A sandbox loses the toolchain if PATH resolution changes] → sandbox behaviour is unchanged by this diff; verification of `mvn -v` inside a `java8` sandbox stays a human check.
- [Another consumer of the shell appears later] → in-repo references are only `flake.nix` and `AGENTS.md` (plus generated OpenWiki); a grep task confirms it before the removal.

## Migration Plan

1. Delete the `fc-es-starter-pack` attribute and its comment from `devShells` in `flake.nix`; delete the `fc-es-starter-pack`, `middleware` and `v3` rows from the dev-shell table in `AGENTS.md` and trim the section intro to "PHP/Node".
2. `make format` (only `flake.nix` is a Nix file).
3. `nix flake show --no-write-lock-file` — no `fc-es-starter-pack` devShell, no evaluation errors.
4. `make home-build` — the home configuration still evaluates and builds, unchanged.
5. Human: `make home`, delete or repoint the project `.envrc`, then verify `java -version`, `mvn -v`, `node --version` and `jq --version` in a plain shell and inside the OMS project directory.
6. Rollback: restore the devShell attribute and the `AGENTS.md` rows; nothing else was changed.

## Open Questions

None. The removal-versus-keep decision is recorded as an assumption in the proposal; if the shell should stay, this change collapses to a verification no-op.
