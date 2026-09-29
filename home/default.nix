{ config, pkgs, ... }:

{
  programs.home-manager = {
    enable = true;
    #path = "$HOME/nix-laggron";
  };

  news.display = "silent";
  systemd.user.startServices = "legacy";

  imports = [
    ./gnupg.nix
    ./git.nix
    ./vim.nix
    ./zsh.nix
    ./neovim.nix
    ./claude.nix
  ];
}
