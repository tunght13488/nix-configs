# Tasks

## 1. Service configuration

- [x] 1.1 Create `nixos/redis.nix` enabling `services.redis.servers.""` (module defaults kept: loopback bind, port 6379, unix socket, RDB save) plus `environment.systemPackages = [ pkgs.redis ]` for `redis-cli`; include a header comment stating purpose and consumers, then `git add nixos/redis.nix` so nix evaluation can import it
- [x] 1.2 Add `./redis.nix` to the imports in `nixos/configuration.nix` and verify `make os-build` succeeds

## 2. Activation and verification

- [x] 2.1 Human runs `make os` to activate; verify `redis-cli ping` prints `PONG` and `systemctl status redis` shows the service active with loopback bind (`ss -ltn | rg 6379` shows `127.0.0.1:6379`)
- [x] 2.2 Verify persistence: `redis-cli set openspec-check ok`, `systemctl restart redis`, `redis-cli get openspec-check` returns `ok`, then delete the key

## Workflow follow-up

- Archive the change after verification.
