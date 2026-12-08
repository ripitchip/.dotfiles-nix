{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
{
  options.my.drawio.enable = lib.mkEnableOption "draw.io, a diagramming editor";

  config = lib.mkIf config.my.drawio.enable {
    home.packages = [ pkgs.drawio ];

    home.persistence.${osConfig.my.impermanence.persistPath}.directories = [
      ".config/draw.io" # preferences, recent files
    ];
  };
}
