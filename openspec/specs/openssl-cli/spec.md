# openssl-cli Specification

## Purpose

Provides the `openssl` command-line tool on the VM's system PATH so certificate inspection, key generation, and TLS debugging work from any shell, including non-interactive contexts.

## Requirements

### Requirement: openssl is available on the system PATH
The system SHALL provide the `openssl` executable on the system PATH for every user of the VM, not only for a single user's home-manager profile.

#### Scenario: Command resolves in an interactive shell
- **WHEN** a user opens a shell on the VM and runs `command -v openssl`
- **THEN** the command prints a path under the system profile and exits successfully

#### Scenario: openssl runs and reports a version
- **WHEN** a user runs `openssl version`
- **THEN** the command prints an OpenSSL version string and exits with status 0

#### Scenario: Command resolves for a non-interactive context
- **WHEN** `openssl` is invoked with a PATH that contains only the system profile's binary directories
- **THEN** the command still resolves and runs

### Requirement: Existing openssl consumers are unaffected
The system SHALL keep the existing openssl usage of the nix-ld library set and the litellm service unchanged: the nix-ld libraries SHALL still include openssl and the litellm service SHALL still have openssl on its own service PATH.

#### Scenario: litellm service PATH still contains openssl
- **WHEN** the litellm systemd unit definition is inspected after the change
- **THEN** its service PATH still includes the openssl binary package

#### Scenario: nix-ld libraries still include openssl
- **WHEN** the nix-ld library list is inspected after the change
- **THEN** openssl is still one of the provided libraries
