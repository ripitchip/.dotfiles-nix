{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
{
  options.my.libreoffice.enable = lib.mkEnableOption "LibreOffice";

  config = lib.mkIf config.my.libreoffice.enable {
    home.packages = [ pkgs.libreoffice-fresh ];

    home.persistence.${osConfig.my.impermanence.persistPath}.directories = [
      ".config/libreoffice" # settings, recent documents, autocorrect/autotext
    ];
  };
}
