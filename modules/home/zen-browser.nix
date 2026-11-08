{
  config,
  lib,
  inputs,
  osConfig,
  ...
}:
let
  # Installed from addons.mozilla.org and kept up to date by the browser
  extension = slug: {
    install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
    installation_mode = "force_installed";
  };
in
{
  # Stable releases; the module is home-manager's Firefox one, so `policies`
  # works as in firefox.nix
  imports = [ inputs.zen-browser.homeModules.beta ];

  options.my.zen-browser.enable = lib.mkEnableOption "Zen, a Firefox-based browser";

  config = lib.mkIf config.my.zen-browser.enable {
    programs.zen-browser = {
      enable = true;
      setAsDefaultBrowser = true;

      policies = {
        # Extension IDs: see "guid" at https://addons.mozilla.org/api/v5/addons/addon/<slug>/
        ExtensionSettings = {
          "addon@darkreader.org" = extension "darkreader";
        };

        Preferences = {
          # 0 = dark, 1 = light, 2 = automatic (follow system)
          "zen.view.window.scheme" = {
            Value = 0;
            Status = "default";
          };

          # Website appearance (General settings): 0 = dark, 1 = light, 2 = system.
          # Only affects sites that implement their own prefers-color-scheme dark
          # mode; Dark Reader (above) handles the rest.
          "layout.css.prefers-color-scheme.content-override" = {
            Value = 0;
            Status = "default";
          };
        };
      };
    };

    home.persistence.${osConfig.my.impermanence.persistPath}.directories = [
      ".config/zen" # profile: settings, bookmarks, extensions, sessions
    ];
  };
}
