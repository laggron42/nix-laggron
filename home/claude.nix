{ config, pkgs, ... }:

{
  # Only the statusline script is managed here: programs.claude-code would turn
  # settings.json into a read-only file, but Claude Code writes to it (model,
  # plugins, permissions...). settings.json points statusLine at this script.
  home.packages = with pkgs; [
    jq
  ];

  home.file.".claude/statusline-command.sh".source = ./data/statusline-command.sh;
}
