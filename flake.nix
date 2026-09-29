{
  description = "Laggron's personal nix configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-25.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-25.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, ... } @ inputs: let
    inherit (self) outputs;
    systems = [
      "aarch64-linux"
      "x86_64-linux"
      "aarch64-darwin"
      "x86_64-darwin"
    ];
    forAllSystems = nixpkgs.lib.genAttrs systems;

    # One home-manager configuration per machine
    mkHome = { system, username, stateVersion }: let
      pkgs = nixpkgs.legacyPackages.${system};
    in home-manager.lib.homeManagerConfiguration {
      inherit pkgs;
      modules = [
        ./home
        {
          home = {
            inherit username stateVersion;
            homeDirectory =
              if pkgs.stdenv.isDarwin
              then "/Users/${username}"
              else "/home/${username}";
          };
        }
      ];
    };
  in {
    packages = forAllSystems (system: import ./pkgs nixpkgs.legacyPackages.${system});

    # `home-manager switch --flake .` picks "$USER@$(hostname)", then "$USER"
    homeConfigurations = {
      "laggron" = mkHome {
        system = "aarch64-darwin";
        username = "laggron";
        stateVersion = "24.11";
      };
      "auguste.charpentier" = mkHome {
        system = "aarch64-darwin";
        username = "auguste.charpentier";
        stateVersion = "25.11";
      };
    };
  };
}
