# OpenAI Codex CLI (pkgs.codex), next to pi.nix and claude-code.nix.
# Codex keeps everything under $CODEX_HOME (default ~/.codex): config.toml,
# auth.json, sessions/ and its own plugins. Nothing is declared here beyond
# the package and the persistence, so `codex login` and edits to config.toml
# keep working normally; / is a tmpfs, hence the explicit persistence.
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
{
  options.my.codex = {
    enable = lib.mkEnableOption "Codex, OpenAI's terminal coding agent";
    desktop.enable = lib.mkEnableOption "the official Codex desktop app (ChatGPT)";
  };

  config = lib.mkIf (config.my.codex.enable || config.my.codex.desktop.enable) {
    home.packages =
      lib.optional config.my.codex.enable pkgs.codex
      ++ lib.optional config.my.codex.desktop.enable pkgs.chatgpt;

    # Pin the agent directory the same way pi.nix does for PI_CODING_AGENT_DIR,
    # so the state below is the one Codex actually reads whatever the shell
    # environment says.
    home.sessionVariables.CODEX_HOME = "${config.home.homeDirectory}/.codex";

    home.persistence.${osConfig.my.impermanence.persistPath}.directories = [
      ".codex" # config.toml, auth.json, sessions, installed plugins
    ] ++ lib.optional config.my.codex.desktop.enable ".config/Codex";
  };
}
