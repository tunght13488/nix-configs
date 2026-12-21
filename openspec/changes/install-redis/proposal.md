# Proposal

## Why

The local dev stack (nginx, php-fpm, MySQL, PostgreSQL) has no Redis service. Local projects commonly need Redis for cache, sessions, and queues, and there is no supported way to run them on this VM today.

## What Changes

- Add `nixos/redis.nix` enabling the NixOS `services.redis` module: one unnamed server instance (service `redis`, default port 6379) with the module's defaults kept — loopback-only bind, unix socket at `/run/redis/redis.sock`, RDB snapshot persistence.
- Import the new file from `nixos/configuration.nix`.
- Add `pkgs.redis` to `environment.systemPackages` so `redis-cli` is on PATH.
- No nginx vhost, DNS entry, or firewall change: the module binds `127.0.0.1` by default and `openFirewall` stays off.

## Capabilities

### New Capabilities

- `redis`: A local Redis server for the dev VM, reachable only over loopback (TCP 6379 and `/run/redis/redis.sock`), with the `redis-cli` client available on PATH.

### Modified Capabilities

None.

## Impact

- New file `nixos/redis.nix` and one import line in `nixos/configuration.nix`.
- New system service `redis` and system user/group `redis`; data dir `/var/lib/redis` created on activation.
- Validation: `make os-build` (agent-safe), then human `make os`/reboot to activate; `redis-cli ping` after activation.
- No flake input changes (`redis` is already in pinned nixpkgs 26.11, currently 8.10.5).
