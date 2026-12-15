{
  description = "Tung's nix config";

  inputs = {
    # Nixpkgs
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    # You can access packages and modules from different nixpkgs revs
    # at the same time. Here's a working example:
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    # MySQL 8.0 (upstream EOL Apr 2026) was dropped from newer nixpkgs;
    # pin to nixos-25.11 so the local dev stack keeps mysql80 (see the
    # mysql80-packages overlay in overlays/default.nix).
    nixpkgs-2511.url = "github:NixOS/nixpkgs/nixos-25.11";
    # Also see the 'unstable-packages' overlay at 'overlays/default.nix'.

    # Home manager
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # Nixvim
    nixvim.url = "github:nix-community/nixvim/nixos-26.11";

    # Additional PHP versions
    phps.url = "github:fossar/nix-phps";
    phps.inputs.nixpkgs.follows = "nixpkgs";

    # nix-jetbrains-plugins.url = "github:nix-community/nix-jetbrains-plugins";

    agenix.url = "github:ryantm/agenix";

    nix-index-database.url = "github:nix-community/nix-index-database";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";

    # Legacy Herdr TUI; herdr-app is the Core-backed desktop app.
    herdr.url = "github:herdrdev/herdr/v0.9.5";

  };

  outputs =
    { self
    , nixpkgs
    , home-manager
    , agenix
    , nix-index-database
    , ...
    }@inputs:
    let
      # Supported systems for your flake packages, shell, etc.
      systems = [
        "aarch64-linux"
        "x86_64-linux"
        "aarch64-darwin"
        "x86_64-darwin"
      ];
      # This is a function that generates an attribute by calling a function you
      # pass to it, with each system as an argument
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      # Your custom packages
      # Accessible through 'nix build', 'nix shell', etc
      # phpLib is excluded — it requires the phps overlay and is not a standalone package.
      packages = forAllSystems (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            overlays = [
              self.overlays.additions
              self.overlays.modifications
              self.overlays.unstable-packages
              self.overlays.phps
            ];
          };
        in
        removeAttrs (import ./pkgs pkgs system) [ "phpLib" ]
      );

      # Formatter for your nix files, available through 'nix fmt'
      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixpkgs-fmt);

      # Your custom packages and modifications, exported as overlays
      overlays = import ./overlays { inherit inputs; };

      # Reusable nixos modules you might want to export
      # These are usually stuff you would upstream into nixpkgs
      nixosModules = import ./modules/nixos;

      # Reusable home-manager modules you might want to export
      # These are usually stuff you would upstream into home-manager
      homeManagerModules = import ./modules/home-manager;

      # NixOS configuration entrypoint
      # Available through 'nixos-rebuild --flake .#nixos-vmware'
      nixosConfigurations = {
        nixos-vmware = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs;
          };
          modules = [
            ./nixos/configuration.nix
            nix-index-database.nixosModules.default
            agenix.nixosModules.default
          ];
        };
      };

      # Dev shells for local projects.
      #
      # To add a new project:
      #   1. Add a shell here, e.g.:
      #        my-project = pkgs.mkShell {
      #          buildInputs = [ pkgs.php83 pkgs.php83.packages.composer ];
      #        };
      #      For EOL PHP versions (< 8.2) use pkgs.phpXY from the phps overlay —
      #      they are already available via the overlays. Wrap with pkgs.lib.hiPrio to
      #      ensure the right `php` binary wins on PATH.
      #   2. In the project root, create/update .envrc:
      #        use flake /home/tung/code/nix-configs#my-project
      #   3. Run: direnv allow
      devShells = forAllSystems (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
            overlays = [
              self.overlays.additions
              self.overlays.modifications
              self.overlays.unstable-packages
              self.overlays.phps
            ];
          };

          mkSystemPhpShell = version: pkgs.mkShell {
            shellHook = ''
              php_bin_dir="$PWD/.direnv/php-bin"
              mkdir -p "$php_bin_dir"

              printf '%s\n' '#!/bin/sh' 'exec /run/current-system/sw/bin/php${version} "$@"' > "$php_bin_dir/php"
              printf '%s\n' '#!/bin/sh' 'exec /run/current-system/sw/bin/composer${version} "$@"' > "$php_bin_dir/composer"

              chmod +x "$php_bin_dir/php" "$php_bin_dir/composer"
              export PATH="$php_bin_dir:$PATH"
            '';
          };
        in
        {
          # netsuite-middleware — PHP 8.3
          # middleware = mkSystemPhpShell "83";
          # prbot — PHP 8.2 (via phps overlay)
          prbot = mkSystemPhpShell "82";
          # admin_ci3 (v3) — PHP 8.3
          # v3 = mkSystemPhpShell "83";
          # fc-es-starter-pack — Java 8, Maven 3.6.3 (nixpkgs only ships latest Maven;
          # override version/hash to pin 3.6.3)
          fc-es-starter-pack = pkgs.mkShell {
            buildInputs = [
              pkgs.jdk8
              pkgs.maven363
              pkgs.nodejs
              pkgs.jq
            ];
            JAVA_HOME = "${pkgs.jdk8}";
          };
          # fc-omx — Node 22 and Yarn, matching package.json engines.node = 22.*
          fc-omx = pkgs.mkShell {
            buildInputs = [
              pkgs.nodejs_22
              pkgs.yarn
            ];
          };
        }
      );

      # Standalone home-manager configuration entrypoint
      # Available through 'home-manager --flake .#tung@nixos-vmware'
      homeConfigurations = {
        "tung@nixos-vmware" = home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs {
            system = "x86_64-linux";
            config.allowUnfree = true;
            overlays = [
              self.overlays.additions
              self.overlays.modifications
              self.overlays.unstable-packages
              self.overlays.phps
              inputs.herdr.overlays.default
            ];
          };
          extraSpecialArgs = {
            inherit inputs;
          };
          modules = [
            nix-index-database.homeModules.default
            ./home-manager/home.nix
            agenix.homeManagerModules.default
          ];
        };
      };
    };
}
