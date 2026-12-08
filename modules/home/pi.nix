{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  defaultModel = "or-deepseek-v4.1-flash";
  enabledModels = map (id: "litellm/${id}") [
    defaultModel
    "or-deepseek-v4-pro"
    "gpt-6.2-sol"
    "gpt-6.2-astra"
    "gpt-6-luna"
    "local-gemma"
    "or-gemma-4-31b-free"
    "or-nemotron-3-ultra-free"
    "or-nemotron-3.5-super-vl-free"
  ];
  modelSettings = builtins.toJSON {
    defaultProvider = "litellm";
    inherit defaultModel enabledModels;
    defaultThinkingLevel = "off";
    compaction.enabled = true;
  };

  # The only third-party extension: subagent panes, using zellij as the pane
  # backend via PI_SUBAGENT_MUX below. It is installed by activation.
  extensions = [
    "git:github.com/HazAT/pi-interactive-subagents"
  ];

  # Sources removed from settings.json on every activation. Besides the old
  # fork, these are the hand-installed extensions that are no longer wanted.
  removedExtensions = [
    "git:github.com/accolver/bash-guard"
    "git:github.com/georgebashi/pi-web-fetch"
    "npm:pi-web-access"
    "git:github.com/amosblomqvist/pi-interactive-subagents"
  ];
in
{
  options.my.pi.enable = lib.mkEnableOption "pi, a minimal terminal coding agent";

  config = lib.mkIf config.my.pi.enable {
    # nodejs provides npm, which `pi install` / `pi update --extensions` use
    # for the subagent extension. The pi wrapper itself uses its own bundled
    # node.
    home.packages = [
      pkgs.pi-coding-agent
      pkgs.nodejs
    ];

    # LITELLM_API_KEY is read by modules/home/pi/providers.ts, which registers
    # the "litellm" provider (proxies OpenRouter at llm.tomlab.fr; see
    # modules/nixos/secrets.nix for the sops secret).
    #
    # AZURE_OPENAI_* are optional: providers.ts only registers the extra
    # "azure-deepseek" provider when both are present. They are not declared
    # in this host's secrets, so export them yourself if/when needed.
    home.sessionVariables = {
      PI_CODING_AGENT_DIR = "${config.home.homeDirectory}/.pi/agent";
      LITELLM_API_KEY = "$(cat /run/secrets/pi/litellm-api-key 2>/dev/null)";
      # Backend used by pi-interactive-subagents to open subagent panes.
      PI_SUBAGENT_MUX = "zellij";
    };

    # Pi loads ~/.pi/agent/extensions/*.ts automatically. Linking the source
    # from the store keeps it under version control while the directory
    # itself stays writable for unmanaged extensions.
    home.file.".pi/agent/extensions/providers.ts".source = ./pi/providers.ts;
    home.file.".pi/agent/extensions/plan-mode.ts".source = ./pi/plan-mode.ts;

    # Prompt snippets (alt+s / /snippets): the extension resolves its
    # snippets/ directory relative to index.ts, so the whole directory is
    # linked, snippets included. Read-only at runtime — add or edit a snippet
    # in modules/home/pi/prompt-snippets/snippets/ and switch to publish it.
    home.file.".pi/agent/extensions/prompt-snippets".source = ./pi/prompt-snippets;

    # Global agent overrides for pi-interactive-subagents. The bundled agents
    # point at Anthropic models, which the litellm proxy does not expose; these
    # copies keep the original prompts but attach litellm models and per-agent
    # thinking levels. A global file takes precedence over the packaged one.
    home.file.".pi/agent/agents/scout.md".source = ./pi/agents/scout.md;
    home.file.".pi/agent/agents/worker.md".source = ./pi/agents/worker.md;
    home.file.".pi/agent/agents/planner.md".source = ./pi/agents/planner.md;
    home.file.".pi/agent/agents/reviewer.md".source = ./pi/agents/reviewer.md;
    home.file.".pi/agent/agents/visual-tester.md".source = ./pi/agents/visual-tester.md;

    # Converges the `extensions` list into settings.json and removes stale
    # sources. nodejs/npm and git are only on PATH for `pi install`/`pi remove`.
    home.activation.piExtensions = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      export PATH="${pkgs.pi-coding-agent}/bin:${pkgs.nodejs}/bin:${pkgs.git}/bin:$PATH"
      ${lib.concatMapStringsSep "\n" (
        source: "run pi remove ${lib.escapeShellArg source} || true"
      ) removedExtensions}
      ${lib.concatMapStringsSep "\n" (source: "run pi install ${lib.escapeShellArg source}") extensions}
    '';

    # Model selection, thinking, and auto-compaction. Kept as a merge instead of
    # a read-only home.file symlink because `pi install` also writes settings.json.
    # Runs after piExtensions so the package list is already up to date.
    home.activation.piSettings = lib.hm.dag.entryAfter [ "piExtensions" ] ''
      settings="$HOME/.pi/agent/settings.json"
      mkdir -p "$(dirname "$settings")"
      if [ ! -f "$settings" ]; then
        printf '%s\n' '{"packages":[]}' > "$settings"
      fi
      tmp="$(mktemp)"
      if ${pkgs.jq}/bin/jq --argjson managed ${lib.escapeShellArg modelSettings} '. * $managed' "$settings" > "$tmp"; then
        mv "$tmp" "$settings"
      else
        rm -f "$tmp"
        exit 1
      fi
    '';

    home.persistence.${osConfig.my.impermanence.persistPath}.directories = [
      ".pi" # auth, sessions, installed extension, model catalog
    ];
  };
}
