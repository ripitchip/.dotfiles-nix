{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  # sops-nix default path for secrets/vault/token (modules/nixos/secrets.nix)
  tokenFile = "/run/secrets/vault/token";
in
{
  options.my.vault.enable = lib.mkEnableOption "the HashiCorp Vault CLI";

  config = lib.mkIf config.my.vault.enable {
    home.packages = [ pkgs.vault ];

    # Where the CLI talks to by default; override per shell with VAULT_ADDR.
    home.sessionVariables.VAULT_ADDR = "https://vault.tomlab.fr";

    # Read on demand instead of exported at shell start: the token never sits
    # in the environment of every process, and a `vault login` that rewrites
    # /run/secrets/vault/token is picked up on the next command.
    home.sessionVariables.VAULT_TOKEN = "$(cat ${tokenFile} 2>/dev/null)";

    # VAULT_ADDR and the token helper's cache are written to ~/.vault-token
    # (and ~/.vault.d/); keep them across reboots.
    home.persistence.${osConfig.my.impermanence.persistPath} = {
      directories = [ ".vault.d" ];
      files = [ ".vault-token" ];
    };
  };
}
