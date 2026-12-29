# nginx-static-vhost Specification

## Purpose

Serves locally built frontend bundles as static files from system nginx over the local development HTTPS certificate, so a development environment can load a local build from a stable origin.

## Requirements

### Requirement: omx.vm.local serves the local OMS frontend bundle

The system SHALL serve the built OMS frontend bundle from `/home/tung/code/fc-omx/oms_frontend_main/omx-component-sdk/dist` at `https://omx.vm.local`, mapping request paths to files under that directory.

#### Scenario: Existing bundle file is served

- **WHEN** a client requests `https://omx.vm.local/<path>` for a file that exists in the bundle directory
- **THEN** nginx responds with HTTP 200 and the content of that file

#### Scenario: Unknown path is not rewritten

- **WHEN** a client requests `https://omx.vm.local/<path>` for a path that does not exist in the bundle directory
- **THEN** nginx responds with HTTP 404 and does not substitute another file

### Requirement: omx.vm.local resolves on the local machine

The system SHALL resolve `omx.vm.local` to the local machine through the existing local development DNS configuration, without a per-host DNS entry.

#### Scenario: Name resolves locally

- **WHEN** a browser or client on the machine resolves `omx.vm.local`
- **THEN** it resolves to the address served by the local nginx instance

### Requirement: omx.vm.local is served over HTTPS

The system SHALL serve `omx.vm.local` over HTTPS using the shared local development certificate that already covers `*.vm.local`, without a certificate specific to this host.

#### Scenario: TLS handshake succeeds

- **WHEN** a client that trusts the local development certificate authority connects to `https://omx.vm.local`
- **THEN** the TLS handshake succeeds with a certificate valid for `omx.vm.local`

### Requirement: nginx can read the bundle directory

The system SHALL allow the nginx service to traverse the user's home directory and read the bundle directory, so files under it are served instead of being rejected.

#### Scenario: File under the home directory is readable by nginx

- **WHEN** nginx serves a request for a file that exists in the bundle directory under `/home/tung/code`
- **THEN** the response contains the file content rather than a permission error

#### Scenario: nginx home access stays read-only

- **WHEN** the nginx service runs
- **THEN** it can read, but not write, paths under the user's home directory

### Requirement: Cross-origin loads of the bundle are allowed

The host SHALL allow cross-origin requests for its static assets, so a dev OMS environment served from a different origin can load the bundle.

#### Scenario: Cross-origin asset request

- **WHEN** a page on another origin requests a bundle file from `https://omx.vm.local`
- **THEN** the response includes CORS headers that permit the requesting origin to read the response

#### Scenario: Cross-origin module script load

- **WHEN** a dev OMS environment loads a bundle file as a module script from `https://omx.vm.local`
- **THEN** the load succeeds instead of being blocked by the browser's cross-origin policy

### Requirement: Existing local development hosts are unaffected

The change SHALL NOT change the behavior of the other `vm.local` virtual hosts, their certificates, or their DNS resolution.

#### Scenario: Other hosts keep serving

- **WHEN** nginx is reloaded after the new host is added
- **THEN** the existing `vm.local` hosts continue to serve their current content over HTTPS
