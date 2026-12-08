{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
{
  options.my.inkscape.enable = lib.mkEnableOption "Inkscape, a vector graphics editor";

  config = lib.mkIf config.my.inkscape.enable {
    home.packages = [ pkgs.inkscape ];

    home.persistence.${osConfig.my.impermanence.persistPath}.directories = [
      ".config/inkscape" # preferences, templates, palettes, recent files
    ];
  };
}
