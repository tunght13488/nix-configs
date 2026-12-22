# This is your system's configuration file.
# Use this to configure your system environment (it replaces /etc/nixos/configuration.nix)
{ inputs
, lib
, config
, pkgs
, ...
}:
let
  php = config.phpConfig._lib;
  v82 = php.versions.php82;
  v83 = php.versions.php83;
in
{
  # You can import other NixOS modules here
  imports = [
    # If you want to use modules your own flake exports (from modules/nixos):
    inputs.self.nixosModules.php-config

    # Import your generated (nixos-generate-config) hardware configuration
    ./hardware-configuration.nix

    ./vmware.nix
    ./php-fpm.nix
    ./nginx.nix
    ./local-dev.nix
    ./mysql.nix
    ./nix-ld.nix
    ./agenix.nix
    ./postgres.nix
    ./redis.nix
    ./litellm.nix
    ./tailscale.nix
  ];

  nixpkgs = {
    # You can add overlays here
    overlays = [
      # Add overlays your own flake exports (from overlays and pkgs dir):
      inputs.self.overlays.additions
      inputs.self.overlays.modifications
      inputs.self.overlays.unstable-packages
      inputs.self.overlays.phps
      inputs.self.overlays.mysql80-packages

      # You can also add overlays exported from other flakes:
      # neovim-nightly-overlay.overlays.default

      # Or define it inline, for example:
      # (final: prev: {
      #   hi = final.hello.overrideAttrs (oldAttrs: {
      #     patches = [ ./change-hello-to-hi.patch ];
      #   });
      # })
    ];
    # Configure your nixpkgs instance
    config = {
      # Disable if you don't want unfree packages
      allowUnfree = true;
    };
  };

  nix =
    let
      flakeInputs = lib.filterAttrs (_: lib.isType "flake") inputs;
    in
    {
      settings = {
        # Enable flakes and new 'nix' command
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        # Opinionated: disable global registry
        flake-registry = "";
        # Workaround for https://github.com/NixOS/nix/issues/9574
        nix-path = config.nix.nixPath;
        # Cache configuration
        substituters = [
          "https://nix-community.cachix.org" # Community packages
        ];
        trusted-public-keys = [
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        ];
        http-connections = 120;
        max-substitution-jobs = 120;
        max-jobs = "auto";
      };
      # Opinionated: disable channels
      channel.enable = false;

      # Opinionated: make flake registry and nix path match flake inputs
      registry = lib.mapAttrs (_: flake: { inherit flake; }) flakeInputs;
      nixPath = lib.mapAttrsToList (n: _: "${n}=flake:${n}") flakeInputs;
    };

  networking = {
    hostName = "nixos-vmware";
    networkmanager.enable = true;
  };

  time.timeZone = "Asia/Singapore";

  users.users = {
    tung = {
      initialHashedPassword = "$y$j9T$/dk6Un7glSRNrZAI.PaJI/$qReZjapopysGOwT.YKGT9slxIXbFeCklCW5W6LXw112";
      isNormalUser = true;
      # 711: owner has full access; others can traverse (execute) but not list.
      # This lets the nginx user follow the path into ~/php-sites/ without
      # exposing the rest of the home directory.
      homeMode = "711";
      openssh.authorizedKeys.keys = [ ];
      extraGroups = [
        "wheel"
        "networkmanager"
      ];
      shell = pkgs.zsh;
      # Keep the user manager running without a login so the Orca headless
      # server starts at boot and survives logout (declarative equivalent of
      # `loginctl enable-linger`; see
      # openspec/changes/run-orca-server-as-service).
      linger = true;
    };
  };

  # # This setups a SSH server. Very important if you're setting up a headless system.
  # # Feel free to remove if you don't need it.
  # services.openssh = {
  #   enable = true;
  #   settings = {
  #     # Opinionated: forbid root login through SSH.
  #     PermitRootLogin = "no";
  #     # Opinionated: use keys only.
  #     # Remove if you want to SSH using passwords
  #     PasswordAuthentication = false;
  #   };
  # };

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  system.stateVersion = "25.11";

  # VMWare Guest
  services.xserver.enable = true;
  virtualisation.docker = {
    enable = true;
    rootless = {
      enable = true;
      setSocketVariable = true;
      daemon.settings = {
        dns = [
          "1.1.1.1"
          "8.8.8.8"
        ];
        registry-mirrors = [ "https://mirror.gcr.io" ];
      };
    };
  };
  # 6768 is Orca's fixed server port; it is allowed on the tailnet only, so the
  # range is split around it (see
  # openspec/changes/run-orca-server-as-service).
  networking.firewall.allowedTCPPortRanges = [
    {
      from = 1024;
      to = 6767;
    }
    {
      from = 6769;
      to = 49151;
    }
  ];
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 6768 ];

  # GNOME
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;
  services.displayManager.defaultSession = "gnome";
  # services.gnome.core-apps.enable = false;
  # services.gnome.core-developer-tools.enable = false;
  services.gnome.games.enable = false;
  services.gnome.tinysparql.enable = false;
  services.gnome.localsearch.enable = false;
  environment.gnome.excludePackages = with pkgs; [
    gnome-tour
    gnome-user-docs
  ];

  # Hyprland — experimental optional session for testing (do not change the
  # GNOME default; see openspec/changes/add-hyprland-session)
  programs.hyprland = {
    enable = true;
    withUWSM = true;
  };

  programs.vim.enable = true;
  programs.zsh.enable = true;
  programs.git.enable = true;

  programs._1password = {
    enable = true;
    package = pkgs.unstable._1password-cli;
  };
  programs._1password-gui = {
    enable = true;
    package = pkgs.unstable._1password-gui;
    # Certain features, including CLI integration and system authentication support,
    # require enabling PolKit integration on some desktop environments (e.g. Plasma).
    polkitPolicyOwners = [ "tung" ];
  };

  programs.nh = {
    enable = true;
    flake = "/home/tung/code/nix-configs";
    clean.enable = true;
  };

  programs.appimage.enable = true;
  programs.appimage.binfmt = true;

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = with pkgs; [
    comma
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    # wget
    git
    unstable.vscode.fhs
    # firefox
    brave
    google-chrome
    nixfmt
    nixpkgs-fmt
    stow
    tree
    openssl
    home-manager
    v82.versionedPkg
    v82.composerVersionedPkg
    v83.versionedPkg
    v83.composerVersionedPkg
  ];
}
