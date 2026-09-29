{ config, lib, pkgs, ... }:

{
  home.packages = with pkgs; [
    yubikey-personalization
    yubikey-manager
  ];

  home.sessionVariablesExtra = ''
    unset SSH_AUTH_SOCK
  '';

  programs = {
    ssh = {
      enable = true;
      package = pkgs.opensshWithKerberos;
      enableDefaultConfig = false;
      matchBlocks = {
        "*" = {
          forwardAgent = true;
          addKeysToAgent = "no";
        };
      };
      includes = [
        "~/.ssh/workspaces/*"
      ];
    };

    gpg = {
      enable = true;
      publicKeys = [
        {
          text = builtins.readFile(builtins.fetchurl {
            url = "https://keys.openpgp.org/vks/v1/by-fingerprint/550B75F1FFB8CB5D047F52DA03BE32E52B95C97F";
            sha256 = "06345r8nc3l2pxbzhr1jq6l17zzxh8h85296ymp3zmyfvhzqfkgw";
          });
          trust = 5;
        }
        {
          text = builtins.readFile(builtins.fetchurl {
            url = "https://keys.openpgp.org/vks/v1/by-fingerprint/F8E11B02FD5BECFA4C025A1070DDC3225A46792A";
            sha256 = "1ylha7icd910l35hx3kf8faashzl4njag3pryaza6d50mj3y28mk";
          });
          trust = 5;
        }
      ];
    };
  };

  services = {
    gpg-agent = {
      enable = true;
      verbose = true;
      enableSshSupport = true;
      enableExtraSocket = true;
      defaultCacheTtl = 36000;
      defaultCacheTtlSsh = 36000;
      maxCacheTtl = 1526400;
      maxCacheTtlSsh = 1526400;
      pinentry.package = lib.mkIf pkgs.stdenv.isDarwin pkgs.pinentry_mac;
    };
  };
}
