# One-off contacts migration: Radicale (to be decommissioned) -> OpenCloud
# (currently empty). Both sides are CardDAV storages paired directly, no
# local filesystem copy involved. Passwords are never written to the Nix
# store: vdirsyncer prompts for them interactively at sync time.
#
# Usage once enabled and switched:
#   vdirsyncer discover contacts
#   vdirsyncer sync contacts
# Disable this module and drop the package once the migration is done.
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
{
  options.my.vdirsyncer.enable = lib.mkEnableOption "vdirsyncer, to migrate contacts from Radicale to OpenCloud";

  config = lib.mkIf config.my.vdirsyncer.enable {
    home.packages = [ pkgs.vdirsyncer ];

    xdg.configFile."vdirsyncer/config".text = ''
      [general]
      status_path = "${config.xdg.dataHome}/vdirsyncer/status"

      [pair contacts]
      a = "radicale"
      b = "opencloud"
      collections = ["from a", "from b"]

      [storage radicale]
      type = "carddav"
      url = "https://cal.foobarbaz.fr/thomas/fe50fe60-8df3-dbee-b921-b653a23dfb78/"
      username = "thomas"
      password.fetch = ["prompt", "Radicale password for thomas"]

      [storage opencloud]
      type = "carddav"
      url = "https://cloud.tomlab.fr/"
      username = "thomas"
      password.fetch = ["prompt", "OpenCloud password for thomas"]
    '';

    # Keeps sync status across reboots so an interrupted migration can
    # resume instead of re-discovering everything from scratch.
    home.persistence.${osConfig.my.impermanence.persistPath}.directories = [
      ".local/share/vdirsyncer"
    ];
  };
}
