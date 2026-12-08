{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  # VSCodium is the community build of VS Code, without Microsoft telemetry.
  # It is not in nixpkgs as a module, but the package (`pkgs.vscodium`) is.
  #
  # Like vscode.nix, expose only the wrapped launcher plus the desktop entry
  # and icon: VSCodium shares VS Code's on-disk layout (`lib/vscode/...`), so
  # a full `symlinkJoin` would collide with the vscode module in the same
  # home-manager profile.
  #
  # Same as signal.nix: Electron doesn't know niri and would keep its
  # encryption key (GitHub login, ...) in plain text; use the Secret Service
  # (oo7) instead.
  vscodium =
    pkgs.runCommand "vscodium-wrapped"
      {
        nativeBuildInputs = [ pkgs.makeWrapper ];
        meta.mainProgram = "codium";
      }
      ''
        mkdir -p $out/bin $out/share/applications
        makeWrapper ${pkgs.vscodium}/bin/codium $out/bin/codium \
          --add-flags --password-store=gnome-libsecret

        cp ${pkgs.vscodium}/share/applications/*.desktop $out/share/applications/
        install -Dm644 ${pkgs.vscodium}/share/icons/hicolor/1024x1024/apps/vscodium.png \
          $out/share/icons/hicolor/1024x1024/apps/vscodium.png
      '';
in
{
  options.my.vscodium.enable = lib.mkEnableOption "VSCodium, the telemetry-free build of VS Code";

  config = lib.mkIf config.my.vscodium.enable {
    home.packages = [ vscodium ];

    home.persistence.${osConfig.my.impermanence.persistPath} = {
      directories = [
        ".config/VSCodium" # settings, keybindings, login, workspace state
        ".vscode-oss" # extensions
      ];
    };
  };
}
