{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.my.neovim.enable = lib.mkEnableOption "neovim as the default editor";

  config = lib.mkIf config.my.neovim.enable {
    home.packages = [
      pkgs.neovim
      # needed by nvim-treesitter (main branch) to build parsers
      pkgs.tree-sitter
      pkgs.gcc
      # needed by the w3m.vim plugin
      pkgs.w3m
      # needed by the lazyk9s.nvim plugin
      pkgs.k9s
    ];

    home.sessionVariables.EDITOR = "nvim";
    home.shellAliases = {
      vi = "nvim";
      vim = "nvim";
    };

    # config is plain Lua, not Nix: edit modules/home/nvim/ directly.
    xdg.configFile."nvim" = {
      source = ./nvim;
      onChange = "echo 'nvim config changed'";
    };
  };
}
