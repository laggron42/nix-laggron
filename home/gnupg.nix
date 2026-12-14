{ config, lib, pkgs, ... }:

let
  cfg = config.laggron.gpg;
in {
  # Turn off where SSH must go through another agent (e.g. a forwarded one)
  options.laggron.gpg.sshAgent = lib.mkEnableOption "gpg-agent as the SSH agent" // {
    default = true;
  };

  config.home.packages = with pkgs; [
    yubikey-personalization
    yubikey-manager
  ];

  config.home.sessionVariablesExtra = lib.mkIf cfg.sshAgent ''
    unset SSH_AUTH_SOCK
  '';

  config.programs = {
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
      ];
    };
  };

  config.services = {
    gpg-agent = {
      enable = true;
      verbose = true;
      enableSshSupport = cfg.sshAgent;
      enableExtraSocket = true;
      defaultCacheTtl = 36000;
      defaultCacheTtlSsh = 36000;
      maxCacheTtl = 1526400;
      maxCacheTtlSsh = 1526400;
      pinentry.package = lib.mkIf pkgs.stdenv.isDarwin pkgs.pinentry_mac;
    };
  };
}
