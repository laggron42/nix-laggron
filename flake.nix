{
  description = "Laggron's personal nix configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, ... } @ inputs: let
    systems = [
      "aarch64-linux"
      "x86_64-linux"
      "aarch64-darwin"
      "x86_64-darwin"
    ];
    forAllSystems = nixpkgs.lib.genAttrs systems;
  in {
    packages = forAllSystems (system: import ./pkgs nixpkgs.legacyPackages.${system});

    # The shared home-manager configuration, for other flakes to build on
    homeModules.default = ./home;

    lib = {
      # One home-manager configuration per machine. `modules` adds machine-specific
      # modules on top of homeModules.default.
      mkHome = { system, username, stateVersion, modules ? [], extraSpecialArgs ? {} }: let
        pkgs = nixpkgs.legacyPackages.${system};
      in home-manager.lib.homeManagerConfiguration {
        inherit pkgs extraSpecialArgs;
        modules = [
          self.homeModules.default
          {
            home = {
              inherit username stateVersion;
              homeDirectory =
                if pkgs.stdenv.isDarwin
                then "/Users/${username}"
                else "/home/${username}";
            };
          }
        ] ++ modules;
      };
    };

    # `home-manager switch --flake .` picks "$USER@$(hostname)", then "$USER"
    homeConfigurations = {
      "laggron" = self.lib.mkHome {
        system = "aarch64-darwin";
        username = "laggron";
        stateVersion = "24.11";
      };
    };
  };
}
