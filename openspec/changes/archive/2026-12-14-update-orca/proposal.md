# Proposal

## Why

`pkgs/orca.nix` pins the Orca IDE AppImage at 1.4.279, which is about 30 desktop releases behind upstream. Latest is v1.4.309. Releases in between bring Linux-relevant improvements: native Linux desktop integration (system tray, unread badge, window buttons following the desktop layout, v1.4.307/308), faster cold starts on Linux (v1.4.295), and the native Rust file watcher on by default (v1.4.285), plus a long run of fixes. The AppImage asset name (`orca-linux.AppImage`) and the `serve` CLI surface used by the headless server unit are unchanged across this range.

## What Changes

- Bump `version` in `pkgs/orca.nix` from `"1.4.279"` to `"1.4.309"` and replace the `hash` with the prefetched hash of the v1.4.309 AppImage.
- No changes to `home-manager/ai.nix` (including the `orca-server` systemd unit), `pkgs/default.nix`, or `flake.lock` — orca is not a flake input, and the unit's `orca-ide serve --supervise --no-pairing --port 6768` command line stays valid.
- Explicitly out of scope: switching the headless server to upstream's new dedicated `orca-server-linux-x64.tar.gz` asset. The unit keeps running the AppImage CLI; a server-package switch is a separate change if ever wanted.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `orca-app`: the "app uses a pinned official Linux release" requirement changes the pinned release from 1.4.279 to v1.4.309 with its verified hash. All other requirements (Home Manager installation, desktop grid entry, `orca-ide` CLI on PATH, screen-reader non-collision, headless server behavior) are unchanged.

## Impact

- **Code**: `pkgs/orca.nix` only (version and hash lines).
- **Dependencies**: Orca 1.4.279 → 1.4.309, fetched from the same upstream release URL pattern.
- **Systems**: home-manager configuration `tung@nixos-vmware`; the packaged app and the user systemd `orca-server` unit both consume `pkgs.orca-app`. Verified with `make home-build`; the user runs `make home` to apply, after which home-manager restarts `orca-server` because its `ExecStart` store path changes.
- **Behavior**: desktop app and headless server run the new version after the next `make home`.
