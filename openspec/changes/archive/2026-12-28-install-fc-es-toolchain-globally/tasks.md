# Tasks

## 1. Remove the OMS devShell from the flake

- [x] 1.1 Delete the `fc-es-starter-pack` attribute and its explanatory comment from `devShells` in `flake.nix`; verify `rg -n 'fc-es-starter-pack' flake.nix` prints nothing and `git diff flake.nix` shows only that deletion, with the `prbot` and `fc-omx` shells untouched.
- [x] 1.2 Run `nix flake show --no-write-lock-file`; verify it evaluates without errors and no longer lists `devShells.*.fc-es-starter-pack`, while `prbot` and `fc-omx` are still listed.

## 2. Update the dev-shell documentation

- [x] 2.1 Remove the `fc-es-starter-pack` row and the two already-stale rows (`middleware`, `v3` — commented out in `flake.nix`) from the dev-shell table in `AGENTS.md`, and trim the section intro to "PHP/Node"; verify `rg -n 'fc-es-starter-pack' AGENTS.md` prints nothing and every remaining row names a shell that `nix flake show --no-write-lock-file` lists.

## 3. Verify the global toolchain

- [x] 3.1 Confirm the user profile already provides the toolchain with no devShell: `command -v java mvn node jq` resolves all four under the user profile, `java -version` reports a 1.8 JDK, `mvn -v` reports Apache Maven 3.6.3 on that JDK, `node --version` and `jq --version` print versions, and `JAVA_HOME` is non-empty and points at the same JDK.
- [x] 3.2 Confirm no in-repo consumer of the removed shell remains: `rg -n 'fc-es-starter-pack' --hidden -g '!openwiki' -g '!openspec' .` prints nothing (OpenWiki pages are generated; archived changes are history).
- [x] 3.3 Run `make format` and `make home-build`; verify `git diff --stat` lists only `flake.nix` and `AGENTS.md`, and the home configuration evaluates and builds without errors.

## Workflow follow-up

- Human: delete or repoint `/home/tung/code/fc-es-starter-pack/.envrc` (outside this repository); until then direnv fails in that directory because the shell attribute no longer exists.
- Human: `make home`, then verify `java -version`, `mvn -v`, `node --version` and `jq --version` in a plain shell and inside the OMS project directory.
- Human (optional): in a sandbox scaffolded from the `java8` pi-box template, run `mvn -v` to confirm it still resolves the host toolchain and reuses `~/.m2`.
- Archive the change once that verification passes; OpenWiki pages mentioning the shell are regenerated, not hand-edited.
