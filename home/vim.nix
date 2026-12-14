{ config, lib, pkgs, ... }:

{
  # coc.nvim needs node. Turn this off where node is installed by other means
  # and a nix one would shadow it on PATH.
  options.laggron.nodejs.enable = lib.mkEnableOption "nodejs from nixpkgs" // {
    default = true;
  };

  config.home.packages = lib.optionals config.laggron.nodejs.enable [
    pkgs.nodejs
  ];

  config.programs.vim = {
    enable = true;
    defaultEditor = true;
    plugins = with pkgs.vimPlugins; [
      # themes
      vim-code-dark
      vim-airline

      # LSP
      coc-nvim
      coc-sh
      coc-clangd
      coc-yaml
      coc-json
      coc-vimlsp
      coc-pyright
    ];
    extraConfig = builtins.readFile(dotfiles/vimrc);
  };
}
