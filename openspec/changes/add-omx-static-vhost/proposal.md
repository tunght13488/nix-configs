# Proposal

## Why

The locally built OMS frontend bundle in `omx-component-sdk/dist` cannot currently be loaded by a dev OMS environment, because it is only reachable as files on disk. Serving it from a stable local HTTPS origin lets that environment load the local build when needed.

## What Changes

- Add a new nginx virtual host `omx.vm.local` that serves `/home/tung/code/fc-omx/oms_frontend_main/omx-component-sdk/dist` as static files, registered in the `vhostFiles` list in `nixos/nginx.nix`.
- Serve the host over HTTPS using the existing local mkcert wildcard certificate (`*.vm.local`), with no new certificate, DNS, or firewall configuration.
- Allow the `nginx` user to read the bundle directory, which lives under `/home/tung/code` rather than `~/php-sites`.
- Assumption: the dev OMS environment loads the bundle from a different origin, so the host sends permissive CORS headers for its static assets. Remove this if the bundle is only ever loaded same-origin.
- No PHP-FPM pool, no build automation, no single-page-application fallback, and no caching policy beyond nginx defaults.

## Capabilities

### New Capabilities

- `nginx-static-vhost`: Serving local build output as static files from system nginx over the local development HTTPS certificate.

### Modified Capabilities

None.

## Impact

- `nixos/nginx.nix` gains one entry in `vhostFiles`; a new `nixos/vhosts/omx.vm.local.nix` provides the virtual host definition.
- nginx reads a directory outside `~/php-sites`, so it depends on `/home/tung` staying traversable (mode 711) and the bundle path staying readable by the `nginx` user.
- No changes to DNS (`*.vm.local` already resolves to `127.0.0.1`), certificates, firewall ports, or the php-fpm pools.
- Existing virtual hosts and their behavior stay unchanged.
