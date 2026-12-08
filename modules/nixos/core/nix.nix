{
  nixpkgs.config.allowUnfree = true;

  nixpkgs.overlays = [
    (
      final: prev:
      let
        # Same extraction nixpkgs' own jan package.nix does, to rebuild the
        # .desktop file and icons below
        janContents = prev.appimageTools.extract {
          pname = "jan";
          version = prev.jan.version;
          src = prev.jan.src;
        };
      in
      {
        # nixpkgs' jan (modules/home/jan.nix) is an AppImage wrapped in an FHS
        # env; its default library set is missing libgpg-error, so
        # Jan-Desktop fails at startup with "error while loading shared
        # libraries: libgpg-error.so.0". extraPkgs isn't exposed through
        # `jan.override`, so the wrap is redone here instead.
        jan = prev.appimageTools.wrapType2 {
          pname = "jan";
          version = prev.jan.version;
          src = prev.jan.src;
          executableName = "Jan-Desktop";
          extraPkgs = pkgs: [ pkgs.libgpg-error ];
          extraInstallCommands = ''
            install -Dm444 ${janContents}/Jan.desktop -t $out/share/applications
            cp -r ${janContents}/usr/share/icons $out/share
          '';
          meta = prev.jan.meta;
        };
      }
    )
  ];

  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      # Let wheel users use extra substituters / build without sudo
      trusted-users = [ "@wheel" ];
    };

    # Flakes only: the registry and NIX_PATH already point at the flake's nixpkgs
    channel.enable = false;

    # Hard-link identical files in the store, weekly
    optimise.automatic = true;

    # Delete old generations and unused store paths, weekly
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
  };
}
