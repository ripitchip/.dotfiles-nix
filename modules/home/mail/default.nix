{
  config,
  lib,
  osConfig,
  ...
}:
{
  imports = [
    ../aerc.nix
    ../protonmail.nix
  ];

  # Keep mail accounts (accounts.email) and the clients that read them
  # (aerc, Proton Mail bridge) in one place.
  #
  # aerc: accounts.conf is generated from accounts.email.accounts.*.aerc and
  # lands in the Nix store. Safe: passwords come from passwordCommand, not
  # the file.
  config = lib.mkIf config.my.aerc.enable {
    programs.aerc = {
      enable = true;
      extraConfig.general.unsafe-accounts-conf = true;
      # Show mail bodies inside aerc. Without a filter, aerc asks what to do and
      # `:open` hands the part to xdg-open, which picks VS Code for text/plain.
      # colorize ships with aerc (no extra package).
      extraConfig.filters = {
        "text/plain" = "colorize";
        "message/delivery-status" = "colorize";
      };
    };

    # Password in the oo7 keyring, unlocked at login:
    #   oo7-cli store 'SFR mail' service=mail account=sfr
    accounts.email.accounts.sfr = {
      primary = true;
      address = "thomasderudder@sfr.fr";
      userName = "thomasderudder@sfr.fr";
      realName = osConfig.my.user.fullName;
      imap = {
        host = "imap.sfr.fr";
        port = 993;
      };
      smtp = {
        host = "smtp.sfr.fr";
        port = 465;
      };
      passwordCommand = [
        "oo7-cli"
        "lookup"
        "--secret-only"
        "service=mail"
        "account=sfr"
      ];
      aerc.enable = true;
    };
  };
}
