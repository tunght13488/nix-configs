# Spec Delta

## MODIFIED Requirements

### Requirement: The app uses a pinned official Linux release

The configuration SHALL provide the official Orca desktop IDE for the configured x86_64 Linux system from the upstream `stablyai/orca` GitHub release v1.4.309, with a fixed version and verified content hash.

#### Scenario: The package is reproducibly sourced

- **WHEN** the Orca package is evaluated
- **THEN** its source is the official `stablyai/orca` v1.4.309 release AppImage for Linux x86_64
- **AND** the artifact is checked against a fixed SHA-256 hash
