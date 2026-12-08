{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
{
  options.my.okular.enable = lib.mkEnableOption "Okular, a feature-rich PDF/document viewer";

  config = lib.mkIf config.my.okular.enable {
    home.packages = [ pkgs.kdePackages.okular ];

    # Default PDF viewer. LibreOffice's "draw.desktop" otherwise wins the
    # fallback and opens PDFs in Draw instead of Okular.
    xdg.mimeApps.defaultApplications."application/pdf" = "org.kde.okular.desktop";

    home.persistence.${osConfig.my.impermanence.persistPath} = {
      directories = [
        ".local/share/okular" # bookmarks, annotations, per-document metadata
      ];
      files = [
        ".config/okularrc" # settings, recent documents
        ".config/okularpartrc"
      ];
    };
  };
}
