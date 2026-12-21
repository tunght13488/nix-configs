# Design

## Context

Local dev stack lives in flat `nixos/*.nix` files imported by `nixos/configuration.nix` (see `mysql.nix`, `postgres.nix`). Pinned nixpkgs 26.11 ships `redis` 8.10.5 and the `services.redis` NixOS module.

## Goals / Non-Goals

**Goals:**
- One Redis instance for local projects, reachable the way Laravel/PHP apps expect (`REDIS_HOST=127.0.0.1`, port 6379).

**Non-Goals:**
- No nginx vhost or `vm.local` DNS entry (Redis is not HTTP).
- No auth/password, no TLS, no replication, no extra instances, no `requirepass` tuning.
- No home-manager changes (client config lives in each project's `.env`).

## Decisions

- **`services.redis`, not valkey or a container.** The pinned nixpkgs has the `services.redis` module and no `services.valkey`; a container adds daemon work for no benefit.
- **Unnamed instance `services.redis.servers.""` with module defaults kept.** Verified from the module source: defaults are `bind = "127.0.0.1"`, `port = 6379`, unix socket `/run/redis/redis.sock`, RDB save schedule (900/1, 300/10, 60/10000). Explicitly setting what the module already defaults to would be noise.
- **No password.** Same loopback-only posture as the rest of the dev stack (postgres trusts loopback); the VM is single-user.
- **`environment.systemPackages = [ pkgs.redis ]`** for `redis-cli`; the module only installs the server unit.

## Risks / Trade-offs

- [Redis 8.x license (AGPLv3/RSAL in upstream releases)] → `allowUnfree` is already on and nixpkgs ships it; acceptable for a local VM.
- [RDB-only persistence can lose the last seconds of writes] → fine for a dev cache/queue store; not tuning AOF.
