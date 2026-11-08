{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
{
  options.my.jan.enable = lib.mkEnableOption "Jan, a desktop app to run LLMs locally";

  config = lib.mkIf config.my.jan.enable {
    home.packages = [ pkgs.jan ];

    home.persistence.${osConfig.my.impermanence.persistPath}.directories = [
      ".config/Jan" # settings, window state
      ".local/share/Jan" # downloaded models and chat data
    ];
  };
}
