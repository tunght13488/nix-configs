# Tasks

## 1. Virtual host definition

- [x] 1.1 Create `nixos/vhosts/omx.vm.local.nix` with `serverName = "omx.vm.local"`, `root = "/home/tung/code/fc-omx/oms_frontend_main/omx-component-sdk/dist"`, server-level `add_header Access-Control-Allow-Origin "*" always;`, and `locations."/"` containing `try_files $uri $uri/ =404;`; verify `nix-instantiate --eval --strict --expr '(import ./nixos/vhosts/omx.vm.local.nix) { }'` prints an attrset with those `serverName` and `root` values, and that the file contains no `fastcgi_pass` or `proxyPass`
- [x] 1.2 Add `./vhosts/omx.vm.local.nix` to the `vhostFiles` list in `nixos/nginx.nix`; verify `rg -n 'vhosts/omx\.vm\.local\.nix' nixos/nginx.nix` matches the new entry
- [x] 1.3 Stage the new file with `git add nixos/vhosts/omx.vm.local.nix` so the flake can import it; verify `git status --short` lists it as added

## 2. Evaluation

- [x] 2.1 Run `make format`; verify it exits 0 and `git status --short` shows only `nixos/nginx.nix` and `nixos/vhosts/omx.vm.local.nix`
- [x] 2.2 Run `make os-build`; verify the build succeeds and `nix eval --no-write-lock-file --impure --expr '(builtins.getFlake (toString ./.)).nixosConfigurations.nixos-vmware.config.services.nginx.virtualHosts."omx.vm.local"' --json` reports the bundle `root`, `addSSL = true`, and `sslCertificate = "/var/lib/local-certs/vm.local.pem"`

## 3. Documentation

- [x] 3.1 Update the local test sites line in `AGENTS.md` to list `https://omx.vm.local` and its bundle root; verify `rg -n 'omx\.vm\.local' AGENTS.md` matches the new entry

## Workflow follow-up

- A human activates the configuration with `make os`, or `make os-boot` plus a reboot during a major upgrade; the agent must not run these targets.
- After activation, verify runtime behavior: `curl -kI https://omx.vm.local/<existing bundle file>` returns 200 with an `access-control-allow-origin` header, `curl -kI https://omx.vm.local/does-not-exist` returns 404, `sudo -u nginx test -r <existing bundle file>` succeeds, and `curl -kI https://php83.vm.local/` responds as it did before.
- Archive the change once the project's review requirements are satisfied.
