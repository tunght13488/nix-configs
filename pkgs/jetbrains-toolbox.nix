# JetBrains Toolbox, pinned in-repo.
#
# The pinned nixpkgs-unstable input carries 3.10.0.90010 while upstream ships
# 3.10.2.90612, so the version is pinned here until the unstable input catches
# up (then delete this file and its overlay entry).
#
# Wired in overlays/default.nix as `unstable.jetbrains-toolbox`; that is what
# home-manager/home.nix installs, so no consumer changes when this bumps.
#
# Updating: set `version`, then take the hash from nixpkgs (it must be the
# fetchzip tree hash, which differs from the tarball's own .sha256) or compute it:
#   nix store prefetch-file --hash-type sha256 --unpack \
#     https://download.jetbrains.com/toolbox/jetbrains-toolbox-<version>.tar.gz
# No flake input changes are involved.

{ lib
, stdenvNoCC
, buildFHSEnv
, fetchzip
, appimageTools
}:

let
  pname = "jetbrains-toolbox";
  version = "3.10.2.90612";

  src = fetchzip {
    url = "https://download.jetbrains.com/toolbox/${pname}-${version}.tar.gz";
    hash = "sha256-dBfE4k9XuiuNa7+drXvSehuU/svvffYV0qFyhWXNByM=";
  };

  meta = {
    description = "JetBrains Toolbox";
    homepage = "https://www.jetbrains.com/toolbox-app";
    license = lib.licenses.unfree;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [
      ners
      fabiob
    ];
    platforms = [ "x86_64-linux" ];
    mainProgram = pname;
  };
in
assert lib.assertMsg stdenvNoCC.hostPlatform.isx86_64
  "${pname} is pinned for x86_64 only in this repository";
buildFHSEnv {
  inherit pname version meta;

  passthru = { inherit src; };

  multiPkgs =
    pkgs:
      with pkgs;
      [
        icu
        libappindicator-gtk3
      ]
      ++ appimageTools.defaultFhsEnvArgs.multiPkgs pkgs;

  runScript = "${src}/bin/jetbrains-toolbox --update-failed";

  extraInstallCommands = ''
    install -Dm0644 ${src}/bin/jetbrains-toolbox.desktop -t $out/share/applications
    install -Dm0644 ${src}/bin/toolbox-tray-color.png $out/share/icons/hicolor/32x32/apps/jetbrains-toolbox.png
  '';
}
