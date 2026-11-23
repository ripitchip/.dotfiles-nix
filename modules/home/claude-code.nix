# Claude Code config, managed here instead of through /plugin install so
# plugins are pinned, reproducible, and shared by every host instead of
# living only in the mutable ~/.claude state that modules/home/impermanence.nix
# persists per-machine.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.my.claude-code.enable = lib.mkEnableOption "Claude Code, Anthropic's CLI";

  config = lib.mkIf config.my.claude-code.enable {
    programs.claude-code = {
      enable = true;

      # mutableSettings: let Claude Code itself still write to settings.json
      # and known_marketplaces.json (e.g. marketplace auto-update timestamps,
      # `/plugin enable` toggles) instead of those being read-only symlinks
      # into the Nix store.
      mutableSettings = true;

      # obra/superpowers: skills for brainstorming, planning, TDD, debugging, etc.
      # Pinned directly (rather than only registering the marketplace) so it's
      # installed on every machine without an interactive `/plugin install`.
      # To update: bump `rev` to a newer commit from
      # https://github.com/obra/superpowers/commits/main, then refresh `sha256`
      # with `nix-prefetch-url --unpack https://github.com/obra/superpowers/archive/<rev>.tar.gz`.
      plugins = {
        superpowers = pkgs.fetchFromGitHub {
          owner = "obra";
          repo = "superpowers";
          rev = "22f0b463e7a5e579904dd6211a520321035526f7"; # v7.0.2
          sha256 = "0hl2a2k2bf6280q7rylmpdnbbfljmrv8zibg95cdygdf46rmizmc";
        };

        # Terraform/OpenTofu skill (modules, tests, CI, state ops). Normally
        # installed from the antonbabenko/agent-plugins marketplace, but
        # pinned here directly from the plugin's own repo instead, same as
        # the other entries in this attrset.
        terraform = pkgs.fetchFromGitHub {
          owner = "antonbabenko";
          repo = "terraform-skill";
          rev = "9c1e92d962a5407c227e5566416e962a2f057240"; # v1.17.2
          sha256 = "1nqlva55i40plnwh49bc3a2b6gy2mz0ghqdxhhj4z9f9w873h8af";
        };

        # OpenBao secrets workflows (ephemeral AWS creds via the AWS secrets
        # engine, AppRole). Lives in a subdirectory of a larger plugin
        # monorepo, so only that subdirectory is linked; the rest of the
        # repo (which also ships hook-executing plugins) is left out.
        openbao =
          "${
            pkgs.fetchFromGitHub {
              owner = "dryvist";
              repo = "claude-code-plugins";
              rev = "389e20791f3f336bfc8149736fdd152c21fc71af";
              sha256 = "03r1qpq4bzv89daj1san8yicvyzp1yf00nwpxjdap1yva59faihj";
            }
          }/openbao";
      };

      # Registers the marketplace (without installing everything in it) so
      # other obra/superpowers-marketplace plugins can be browsed and added
      # with `/plugin install <name>@superpowers-marketplace`.
      marketplaces.superpowers-marketplace = pkgs.fetchFromGitHub {
        owner = "obra";
        repo = "superpowers-marketplace";
        rev = "5c9072877417873fee42be1805aa776a453ec394";
        sha256 = "0ywj9sc9na4zyjdzw716lsj97mh2smnrnrcvsck8cz0r0502gh64";
      };

      # Context7: fetches up-to-date, version-specific library docs on demand
      # instead of letting Claude guess from (possibly stale) training data.
      # No API key configured: that would land in the world-readable Nix
      # store, so it runs at the free/unauthenticated rate limit. Add a key
      # by hand (`claude mcp add` or sops-nix) if that limit becomes a problem.
      mcpServers.context7 = {
        type = "http";
        url = "https://mcp.context7.com/mcp";
      };
    };
  };
}
