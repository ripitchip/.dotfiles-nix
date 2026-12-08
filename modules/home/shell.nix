{ config, lib, ... }:
{
  options.my.shell.enable = lib.mkEnableOption "zsh with fzf";

  config = lib.mkIf config.my.shell.enable {
    programs.zsh = {
      enable = true;
      # Keep ~ clean: .zshrc & co. live in ~/.config/zsh
      dotDir = "${config.xdg.configHome}/zsh";
      enableCompletion = true;
      autosuggestion.enable = true;
      # Vi mode: Esc switches to command mode (Starship shows ❮)
      defaultKeymap = "viins";
      # No terminal bell on failed completion, bad history search, ...
      # interactivecomments: allow '#' comments in the interactive shell
      setOptions = [
        "NO_BEEP"
        "INTERACTIVE_COMMENTS"
      ];

      # Ctrl+X Ctrl+E: edit the command line in $EDITOR (nvim), `:wq` to return
      initContent = ''
        # Alt+Backspace sends Esc then Backspace: delete a word instead of
        # entering command mode. Plain Backspace may also delete text typed
        # before the last Esc (vi-backward-delete-char stops there).
        bindkey -M viins '^[^?' backward-kill-word '^[^H' backward-kill-word
        bindkey -M viins '^?' backward-delete-char '^H' backward-delete-char

        # Usual emacs keys in insert mode (vi's viins leaves them unbound)
        bindkey -M viins '^A' beginning-of-line '^E' end-of-line
        bindkey -M viins '^K' kill-line '^U' backward-kill-line '^W' backward-kill-word
        bindkey -M viins '^[b' backward-word '^[f' forward-word

        # Ctrl+Left/Right (kitty/xterm send ESC [ 1 ; 5 D/C): without these,
        # the leading Esc switches viins -> vicmd ("vim mode") and the rest
        # of the sequence gets replayed as vi commands, deleting text.
        bindkey -M viins '^[[1;5C' forward-word '^[[1;5D' backward-word
        bindkey -M vicmd '^[[1;5C' forward-word '^[[1;5D' backward-word

        # Up/Down: filter history by what's already typed (like bash),
        # instead of zsh's default of just stepping through every entry.
        bindkey -M viins '^[[A' history-beginning-search-backward '^[[B' history-beginning-search-forward
        bindkey -M vicmd '^[[A' history-beginning-search-backward '^[[B' history-beginning-search-forward

        autoload -Uz edit-command-line
        zle -N edit-command-line
        bindkey '^X^E' edit-command-line
      '';

      history = {
        # In ~/.local/share, which is persisted. Bind-mounting a single history
        # file breaks because zsh rewrites it by renaming a new file over it.
        path = "${config.xdg.dataHome}/zsh/history";
        size = 50000;
        save = 50000;
        ignoreAllDups = true;
        ignoreSpace = true;
        share = true;
      };
    };

    # Each of these hooks into zsh automatically
    programs.fzf.enable = true;

    # Default Starship prompt, minus the openstack module (shows OS_CLOUD,
    # set in modules/home/openstack.nix for the `openstack` CLI default,
    # as noise)
    programs.starship.enable = true;
    programs.starship.settings.openstack.disabled = true;
  };
}
