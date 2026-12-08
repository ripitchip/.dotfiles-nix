{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  # Not in nixpkgs: github.com/amosblomqvist/learnharness. Electron app shipped
  # upstream only as a raw AppImage (no .deb for x86_64-linux is required, but
  # nixpkgs has no package either), wrapped here.
  # Bump: update version/hash together for a new release tag.
  version = "0.8.0";
  src = pkgs.fetchurl {
    url = "https://github.com/amosblomqvist/learnharness/releases/download/v${version}/LearnHarness-${version}-x86_64.AppImage";
    hash = "sha256-r3ibkQGXV3fXKaoE120msGuNsU86vNiuoVhVfGFPoLo=";
  };

  # Rebuild the .desktop file and icon shipped inside the AppImage.
  contents = pkgs.appimageTools.extract {
    pname = "learnharness";
    inherit version src;
  };

  learnharness = pkgs.appimageTools.wrapType2 {
    pname = "learnharness";
    inherit version src;
    # Tray menu (libappindicator) and native notifications.
    extraPkgs = p: [
      p.libnotify
      p.libappindicator-gtk3
    ];
    extraInstallCommands = ''
      install -Dm444 ${contents}/learnharness.desktop \
        $out/share/applications/learnharness.desktop
      # The upstream .desktop launches `AppRun` (the AppImage entrypoint), which
      # is not in PATH once wrapped; point it at the wrapped `learnharness` bin
      # so launchers (fuzzel, gtk-launch) can start it.
      substituteInPlace $out/share/applications/learnharness.desktop \
        --replace-fail "Exec=AppRun" "Exec=learnharness"
      install -Dm444 ${contents}/usr/share/icons/hicolor/512x512/apps/learnharness.png \
        $out/share/icons/hicolor/512x512/apps/learnharness.png
    '';
    meta = with lib; {
      description = "An agent harness for learning: adaptive teaching, practice, and a persistent knowledge graph";
      homepage = "https://github.com/amosblomqvist/learnharness";
      license = licenses.unfree;
      platforms = [ "x86_64-linux" ];
      mainProgram = "learnharness";
    };
  };
in
{
  options.my.learnharness.enable = lib.mkEnableOption "LearnHarness, an agent harness for learning";

  config = lib.mkIf config.my.learnharness.enable {
    home.packages = [ learnharness ];

    home.persistence.${osConfig.my.impermanence.persistPath}.directories = [
      # Settings, auth.json (LLM provider credentials) and the knowledge-graph data.
      ".config/LearnHarness"
    ];
  };
}
