{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  # VS Code and VSCodium are forks with the same on-disk layout: both ship
  # `lib/vscode/chrome_crashpad_handler`, `lib/vscode/icudtl.dat`, ... A plain
  # `symlinkJoin` over the whole tree therefore collides as soon as both are
  # installed in the same profile. Only the launcher needs wrapping, and
  # `bin/code` is self-contained (it hardcodes its own store path), so expose
  # just the wrapped binary plus the desktop entry/icon.
  #
  # Same as signal.nix: Electron doesn't know niri and would keep its
  # encryption key (GitHub login, ...) in plain text; use the Secret Service
  # (oo7) instead.
  vscode =
    pkgs.runCommand "vscode-wrapped"
      {
        nativeBuildInputs = [ pkgs.makeWrapper ];
        meta.mainProgram = "code";
      }
      ''
        mkdir -p $out/bin $out/share/applications
        makeWrapper ${pkgs.vscode}/bin/code $out/bin/code \
          --add-flags --password-store=gnome-libsecret

        cp ${pkgs.vscode}/share/applications/*.desktop $out/share/applications/
        install -Dm644 ${pkgs.vscode}/share/icons/hicolor/1024x1024/apps/vscode.png \
          $out/share/icons/hicolor/1024x1024/apps/vscode.png
      '';
in
{
  options.my.vscode.enable = lib.mkEnableOption "Visual Studio Code";

  config = lib.mkIf config.my.vscode.enable {
    home.packages = [ vscode ];

    home.persistence.${osConfig.my.impermanence.persistPath}.directories = [
      ".config/Code" # settings, keybindings, login, workspace state
      ".vscode" # extensions
    ];
  };
}
