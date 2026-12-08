{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  # SoloMD (https://github.com/zhitongblog/solomd) is not in nixpkgs. Upstream
  # only ships prebuilt Linux binaries: a .deb, an .rpm, an AppImage and a
  # flatpak. We repackage the .deb (smallest of the lot, a plain Tauri ELF).
  #
  # To bump: `nix-prefetch-url` (or `nix hash file`) the new
  #   https://github.com/zhitongblog/solomd/releases/download/vX.Y.Z/SoloMD_X.Y.Z_amd64.deb
  # and update version + hash below.
  version = "5.5.2";

  solomd = pkgs.stdenv.mkDerivation {
    pname = "solomd";
    inherit version;

    src = pkgs.fetchurl {
      url = "https://github.com/zhitongblog/solomd/releases/download/v${version}/SoloMD_${version}_amd64.deb";
      hash = "sha256-bUwnj7mCu0ouJd9xx/UgHzx+SidrSfZiXKcOV1KN+Xs=";
    };

    nativeBuildInputs = [
      pkgs.dpkg
      pkgs.autoPatchelfHook
      pkgs.makeWrapper
      pkgs.copyDesktopItems
    ];

    # The .deb bundles two dynamically linked Tauri/WebKit executables.
    # autoPatchelfHook fixes the interpreter and adds these to their rpath.
    buildInputs = [
      pkgs.webkitgtk_4_1 # libwebkit2gtk-4.1.so.0, libjavascriptcoregtk-4.1.so.0
      pkgs.libsoup_3
      pkgs.gtk3 # libgtk-3.so.0, libgdk-3.so.0
      pkgs.gdk-pixbuf
      pkgs.cairo
      pkgs.glib
      pkgs.dbus
      pkgs.librsvg
      pkgs.libayatana-appindicator
      pkgs.openssl
    ];

    desktopItems = [ "usr/share/applications/SoloMD.desktop" ];

    unpackPhase = ''
      runHook preUnpack
      dpkg-deb -x "$src" .
      runHook postUnpack
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p $out/bin $out/lib
      cp -r usr/lib/SoloMD $out/lib/SoloMD
      install -Dm755 usr/bin/SoloMD $out/bin/SoloMD
      install -Dm755 usr/bin/solomd-mcp $out/bin/solomd-mcp

      # The Tauri binary locates its bundled resources (dicts, icons) at
      # ../lib/SoloMD relative to the executable, so keep that layout.
      for size in 32x32 128x128 256x256@2; do
        install -Dm644 "usr/share/icons/hicolor/$size/apps/SoloMD.png" \
          "$out/share/icons/hicolor/$size/apps/SoloMD.png"
      done

      # xdg-open: SoloMD shells out to it for "open in browser" / file links.
      wrapProgram $out/bin/SoloMD \
        --prefix PATH : ${lib.makeBinPath [ pkgs.xdg-utils ]}

      runHook postInstall
    '';

    # Upstream ships a prebuilt release, nothing to strip/debug.
    dontStrip = true;
  };
in
{
  options.my.solomd.enable = lib.mkEnableOption "SoloMD, a local-first Markdown editor (with its bundled MCP server)";

  config = lib.mkIf config.my.solomd.enable {
    home.packages = [ solomd ];

    home.persistence.${osConfig.my.impermanence.persistPath} = {
      directories = [
        ".config/app.solomd" # settings, MCP profiles (Tauri identifier app.solomd)
        ".local/share/app.solomd" # workspace index, AutoGit history, agent traces
      ];

      files = [
        # Stable, machine-scoped identity used by GitHub sync / device pairing,
        # and the UI language. SoloMD drops these directly in $HOME.
        ".solomd-device-id"
        ".solomd-language"
      ];
    };
  };
}
