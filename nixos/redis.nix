# nixos/redis.nix — local Redis server for dev projects (cache, sessions, queues)
#
# One unnamed server instance with module defaults kept: loopback bind
# (127.0.0.1), port 6379, unix socket at /run/redis/redis.sock, RDB snapshots
# in /var/lib/redis. No password, no firewall opening: reachable on loopback
# only, matching the rest of the local dev stack.
#
# Consumers: local nginx/php-fpm projects configured via their own `.env`
# (REDIS_HOST=127.0.0.1). `redis-cli` comes from the system package below.
{ pkgs, ... }:
{
  services.redis.servers."" = {
    enable = true;
  };

  environment.systemPackages = [ pkgs.redis ];
}
