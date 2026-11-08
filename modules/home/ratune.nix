{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  # Not in nixpkgs: github.com/acmagn/ratune. Ratatui-based TUI music player
  # for Subsonic-compatible servers like Navidrome.
  # Bump: update version/hash together for a new release tag.
  ratune = pkgs.rustPlatform.buildRustPackage rec {
    pname = "ratune";
    version = "0.17.0";

    src = pkgs.fetchFromGitHub {
      owner = "acmagn";
      repo = "ratune";
      rev = "v${version}";
      hash = "sha256-D/dK7c8FlABYbg7Y+PzzH68pb2epO+wxdPFaguOK+fs=";
    };

    cargoLock = {
      lockFile = "${src}/Cargo.lock";
    };

    nativeBuildInputs = [ pkgs.pkg-config ];
    buildInputs = [
      pkgs.alsa-lib
      pkgs.dbus
      pkgs.openssl
    ];

    doCheck = false;

    meta = with lib; {
      description = "Highly-customizable terminal music player for Subsonic-compatible servers like Navidrome";
      homepage = "https://github.com/acmagn/ratune";
      license = licenses.mit;
      mainProgram = "ratune";
    };
  };
in
{
  options.my.ratune.enable = lib.mkEnableOption "ratune, a terminal music player for Navidrome/Subsonic servers";

  config = lib.mkIf config.my.ratune.enable {
    home.packages = [ ratune ];

    # config.toml (server + login) and state.json (UI state). Kept out of
    # the Nix store: config.toml can hold the password in plain text.
    home.persistence.${osConfig.my.impermanence.persistPath}.directories = [ ".config/ratune" ];
  };
}
