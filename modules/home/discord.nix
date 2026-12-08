{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  # Electron doesn't know niri and falls back to keeping the database key in
  # plain text (or prompting) instead of finding the Secret Service (oo7, see
  # modules/nixos/desktop.nix; "gnome-libsecret" is just libsecret's name).
  # Same fix as modules/home/signal.nix and modules/home/element.nix.
  # Discord additionally needs its bundled krisp noise-cancellation libs to
  # find their shared objects after wrapping.
  discord = pkgs.symlinkJoin {
    name = "discord";
    paths = [ pkgs.discord ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/discord --add-flags --password-store=gnome-libsecret
    '';
  };
in
{
  options.my.discord.enable = lib.mkEnableOption "Discord, a chat client for communities and voice";

  config = lib.mkIf config.my.discord.enable {
    home.packages = [ discord ];

    home.persistence.${osConfig.my.impermanence.persistPath}.directories = [
      ".config/discord" # session, settings, local cache
    ];
  };
}
