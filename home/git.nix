{ config, pkgs, ... }:

{
  programs.diff-so-fancy = {
    enable = true;
    enableGitIntegration = true;
  };

  programs.gh = {
    enable = true;
    extensions = with pkgs; [
      gh-stack
    ];
  };

  programs.git = {
    enable = true;
    package = pkgs.gitFull;

    settings = {
      user = {
        name = "Auguste \"laggron42\" Charpentier";
        email = "laggron42@gmail.com";
        signingKey = "0x03BE32E52B95C97F";
      };

      commit.verbose = true;
      rebase = {
        autoSquash = true;
        autoStash = true;
      };
      push = {
        default = "simple";
        autoSetupRemote = true;
        followTags = true;
      };
      branch.autoSetupRebase = "always";
      rerere.enabled = true;
      core.sshCommand = "${config.programs.ssh.package}/bin/ssh";
      core.fsmonitor = true;
      core.untrackedcache = true;

      aliases = {
        advlog = "log --graph --abbrev-commit --decorate --format=format:'%C(bold blue)%h%C(reset) - %C(bold green)(%ar)%C(reset) %C(white)%s%C(reset) %C(dim white)- %an%C(reset)%C(auto)%d%C(reset)' --all";
        atag = "tag --annotate -m \"\"";
      };
    };

    signing = {
      format = "openpgp";
      signByDefault = true;
    };

    ignores = [
      ".DS_Store"
      "*~"
      "*.swp"
    ];

    lfs.enable = true;

    includes = [
      {
        condition = "hasconfig:remote.*.url:*gitlab.com:prologin/**";
        contents.user = {
          email = "auguste.charpentier@prologin.org";
          name = "Auguste Charpentier";
          signingKey = "0x03BE32E52B95C97F";
        };
      }
      {
        condition = "hasconfig:remote.*.url:*github.com:DataDog/**";
        contents.user = {
          email = "auguste.charpentier@datadoghq.com";
          name = "auguste.charpentier";
          signingKey = "0x70DDC3225A46792A";
        };
      }
    ];
  };
}
