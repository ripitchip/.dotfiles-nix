# The home-manager profile itself: which XDG directories exist, and the
# stateVersion. Imported explicitly by each home/<user>.nix.
{
  config,
  lib,
  ...
}:
{
  programs.home-manager.enable = true;

  xdg = {
    enable = true;
    # Match the lowercase directories persisted in modules/nixos/impermanence.nix
    userDirs = {
      enable = true;
      createDirectories = true;
      desktop = "${config.home.homeDirectory}/desktop";
      documents = "${config.home.homeDirectory}/documents";
      download = "${config.home.homeDirectory}/downloads";
      music = "${config.home.homeDirectory}/music";
      pictures = "${config.home.homeDirectory}/pictures";
      videos = "${config.home.homeDirectory}/videos";
      templates = null;
      publicShare = null;
    };
  };

  # Nicely reload system units when changing configs
  systemd.user.startServices = "sd-switch";

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  home.stateVersion = "26.05";
}
