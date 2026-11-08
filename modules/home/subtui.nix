{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  # Not in nixpkgs: github.com/MattiaPun/SubTUI. Go TUI music player for
  # Subsonic-compatible servers like Navidrome, using mpv for playback.
  # Bump: update version/hash/vendorHash together for a new release tag.
  subtui = pkgs.buildGoModule rec {
    pname = "subtui";
    version = "2.14.3";

    src = pkgs.fetchFromGitHub {
      owner = "MattiaPun";
      repo = "SubTUI";
      rev = "v${version}";
      hash = "sha256-LuiWdTfuUsIPV3RhMup6XegZaATFko8cIPI0Xe/O2Sc=";
    };

    vendorHash = "sha256-XtTO9muHlPJu+BHk2+bt7M4tCNGud52cjAswCFpjv2w=";
    proxyVendor = true;

    nativeBuildInputs = [ pkgs.pkg-config ];
    buildInputs = [ pkgs.mpv ];

    ldflags = [
      "-s"
      "-w"
    ];

    postInstall = ''
      mv $out/bin/SubTUI $out/bin/subtui
    '';

    meta = with lib; {
      description = "Lightweight terminal Subsonic client for servers like Navidrome, with an mpv backend";
      homepage = "https://github.com/MattiaPun/SubTUI";
      license = licenses.mit;
      mainProgram = "subtui";
    };
  };
in
{
  options.my.subtui.enable = lib.mkEnableOption "SubTUI, a terminal music player for Navidrome/Subsonic servers";

  config = lib.mkIf config.my.subtui.enable {
    home.packages = [
      subtui
      pkgs.mpv
    ];

    # config.toml and credentials.toml (server URL + login). Kept out of the
    # Nix store: credentials.toml can hold the password in plain text.
    home.persistence.${osConfig.my.impermanence.persistPath}.directories = [ ".config/subtui" ];
  };
}
