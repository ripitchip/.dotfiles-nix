{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
{
  options.my.gimp.enable = lib.mkEnableOption "GIMP, a raster graphics editor";

  config = lib.mkIf config.my.gimp.enable {
    home.packages = [ pkgs.gimp ];

    home.persistence.${osConfig.my.impermanence.persistPath}.directories = [
      ".config/GIMP" # preferences, brushes, plugins config (covers every 3.x minor version)
    ];
  };
}
