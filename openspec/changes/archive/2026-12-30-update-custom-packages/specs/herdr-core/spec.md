# Spec Delta

## MODIFIED Requirements

### Requirement: Herdr-core is pinned to an upstream release

The system SHALL pin the herdr-core source in the package derivation to the `github:herdrdev/herdr-core` revision at tag `v0.1.23`, fetched with its Ghostty vendor submodule.

#### Scenario: Herdr-core source is pinned

- **WHEN** the package derivation is evaluated
- **THEN** the fetched source corresponds to the `github:herdrdev/herdr-core` repository at tag `v0.1.23`
- **THEN** the `vendor/ghostty` submodule contents are present in the build source
