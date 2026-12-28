# Design

## Context

See proposal.md — Why.

Current state that shapes the approach:

- `nixos/nginx.nix` builds `services.nginx.virtualHosts` from a `vhostFiles` list. Each file returns an attrset with `serverName` plus virtual host options; `loadVhost` strips `serverName` and merges `localDevTls` (`addSSL` with `/var/lib/local-certs/vm.local.pem` and its key).
- `nixos/local-dev.nix` generates that certificate with mkcert for `vm.local`, `*.vm.local`, `localhost`, `127.0.0.1`, `::1`, so `omx.vm.local` is already covered.
- The same file runs dnsmasq with `address = [ "/vm.local/127.0.0.1" ]`, so every `*.vm.local` name already resolves locally.
- `nixos/nginx.nix` already sets `systemd.services.nginx.serviceConfig.ProtectHome = "read-only"`, and `users.users.tung.homeMode = "711"` in `nixos/configuration.nix` lets other users traverse `/home/tung` without listing it.
- The bundle root is under `/home/tung/code`, not `~/php-sites`. Every directory from `/home/tung/code` down to `dist` was observed as mode 755; the contents of `dist` were not inspected.
- Every existing virtual host is a PHP or proxy host. This one is the first pure static host.

## Goals / Non-Goals

**Goals:**

- One new vhost file plus one line in `vhostFiles`, matching the convention documented in `nixos/nginx.nix`.
- HTTPS, name resolution, and ports from the existing local development setup, with no new services or certificate material.
- nginx can read the bundle path without widening its access beyond read-only home traversal.

**Non-Goals:**

- Building or refreshing `dist`; the host serves whatever is on disk.
- Single-page-application fallback routing, cache-control headers, authentication, or per-host log files.
- Exposing the host beyond this machine (no ngrok or Tailscale wiring).
- Changing any existing virtual host.

## Decisions

**New file `nixos/vhosts/omx.vm.local.nix`, registered in `vhostFiles`.** The file returns `{ serverName, root, extraConfig, locations }` and takes `{ ... }` arguments, like `litellm.vm.local.nix`. Alternative: define the host inline in `nginx.nix` — rejected, it breaks the one-file-per-vhost convention that the file's own header documents.

**Static serving with `try_files $uri $uri/ =404;` in `locations."/"`.** Unknown paths return 404 and no file is substituted, which is what the spec requires. No `index` directive is added, so nginx's default `index.html` applies for directory requests. Alternative: fall back to `/index.html` for client-side routes — rejected, this is a component SDK bundle, and a fallback would mask missing assets during development.

**HTTPS from the shared certificate, without `forceSSL`.** `loadVhost` already merges `localDevTls` into every host, so the new host needs no TLS options of its own, and plain HTTP keeps working exactly as it does for the other hosts. Alternative: force a redirect to HTTPS — rejected for consistency with the existing hosts.

**`add_header Access-Control-Allow-Origin "*" always;` at server level.** A dev OMS environment served from another origin loads this bundle through the browser, and module-script or fetch loads are blocked without CORS headers. The header is declared at server level, and `locations."/"` declares no `add_header` of its own, so it applies to every response including 404s. Alternative: restrict to the dev OMS origin — rejected, that origin is not fixed across dev environments and this host only serves a local build on loopback. If the bundle is only ever loaded same-origin, delete this one line; nothing else depends on it.

**No new permission plumbing.** `ProtectHome = "read-only"` plus `homeMode = "711"` plus the existing 755 directory modes already let the `nginx` user read the path. Alternatives: add `nginx` to a group, set ACLs, or copy `dist` into `/var/lib` — all rejected as unnecessary; if a rebuild produces unreadable files, the fix belongs on the build output, not in the NixOS configuration.

**No per-host log files.** nginx's default access and error logs are enough for a local static host. The newer PHP hosts define their own logs, which this host does not need.

## Risks / Trade-offs

- [The bundle directory or a rebuilt file is not readable by the `nginx` user, for example if the build writes mode 0600 files] → verify with a request after activation; fix the build output's permissions rather than widening nginx's access.
- [A browser serves a stale bundle after a rebuild, because no cache headers are set beyond nginx defaults] → if this shows up, add `Cache-Control: no-cache` in a follow-up change.
- [Wildcard CORS lets any page the browser loads read this bundle] → acceptable for a loopback-only dev asset host; tighten to the dev OMS origin before the host is ever exposed beyond this machine.
- [`dist` does not exist after a clean checkout] → nginx starts normally and answers 404; activation does not fail.
- [A reload affects the other hosts] → `nixos-rebuild switch` restarts nginx once; existing hosts keep their current configuration, which the spec requires and a request to each host verifies.

## Migration Plan

No data or state migration. Apply: add the vhost file, register it, run `make format`, then `make os-build` to evaluate. A human activates with `make os` (or `make os-boot` plus a reboot during a major upgrade). Rollback: remove the `vhostFiles` entry, or `nixos-rebuild switch --rollback`.
