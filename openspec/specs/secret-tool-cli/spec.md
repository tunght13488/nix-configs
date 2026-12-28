# secret-tool-cli Specification

## Purpose

Provides the `secret-tool` command in `tung`'s user environment so Secret Service keyring operations can be performed from the terminal when a backend is available.

## Requirements

### Requirement: secret-tool is available in the user environment
The Home Manager configuration SHALL provide the `secret-tool` executable on `PATH` for the `tung` user after activation.

#### Scenario: Command resolves in a new shell
- **WHEN** `tung` starts a new shell after Home Manager activation and runs `command -v secret-tool`
- **THEN** the command prints a path under `/nix/store` and exits successfully

#### Scenario: Command runs without accessing a keyring
- **WHEN** `tung` runs `secret-tool --help`
- **THEN** the command prints usage information and exits with status 2 without requiring a Secret Service backend
