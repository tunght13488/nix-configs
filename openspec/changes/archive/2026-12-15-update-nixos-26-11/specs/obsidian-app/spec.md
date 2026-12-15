# Spec Delta

## MODIFIED Requirements

### Requirement: Obsidian is sourced from the official upstream AppImage

The configuration SHALL provide Obsidian through a custom package that wraps the official Obsidian AppImage from the `obsidianmd/obsidian-releases` GitHub releases, using `appimageTools.wrapType2` from the primary stable nixpkgs input. The change SHALL NOT use the nixpkgs `obsidian` package (which builds from a source tarball and lags upstream) and SHALL NOT source Obsidian from `pkgs.unstable`.

#### Scenario: Package source is the official AppImage

- **WHEN** the `obsidian` package is evaluated
- **THEN** its `src` is a fixed-output fetch of `Obsidian-<version>.AppImage` from the official Obsidian GitHub releases
- **AND** no nixpkgs `obsidian` attribute is referenced anywhere in the configuration
