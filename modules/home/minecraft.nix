{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
{
  options.my.minecraft.enable = lib.mkEnableOption "Minecraft, via Prism Launcher";

  config = lib.mkIf config.my.minecraft.enable {
    home.packages = [ pkgs.prismlauncher ];

    # Instances, accounts and settings all live under the single Prism data
    # dir; nothing else to persist.
    home.persistence.${osConfig.my.impermanence.persistPath}.directories = [
      ".local/share/PrismLauncher"
    ];
  };
}
