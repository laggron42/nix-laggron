# nix-laggron

This repository holds my personal [Nix](https://nixos.org) configuration files.

The end goal is to have a portable config that will work on

- Full NixOS systems (unused yet, will be porting servers)
- Apple M1 computers through [nix-darwin](https://github.com/LnL7/nix-darwin)
- EPITA's PIE environment (distributed NixOS without root permissions)
- Any system (Linux/macOS/WSL) with [the nix package manager](https://nixos.org) installed

[Home manager](https://github.com/nix-community/home-manager) is used and works on all the above
for sharing user-specific settings.

## How to use

### Home manager

1. Install [nix](https://nixos.org) with flakes enabled
2. Clone this repository to `~/nix-laggron`
3. First install: `nix run home-manager/release-26.05 -- switch --flake ~/nix-laggron`
4. Afterwards: `home-manager switch --flake ~/nix-laggron`

home-manager picks the configuration named `$USER@$(hostname)`, falling back to `$USER`.
Optionally, `ln -s ~/nix-laggron ~/.config/home-manager` lets a bare `home-manager switch` work.

### Adding a machine

Add an entry to `homeConfigurations` in `flake.nix`:

```nix
"username" = self.lib.mkHome {
  system = "x86_64-linux";
  username = "username";
  stateVersion = "26.05";  # the home-manager release first installed, never bump it
};
```

Use a `"username@hostname"` key when the same username needs different settings on several
machines.

### Using it from another flake

The flake exports `homeModules.default` (everything under `home/`) and `lib.mkHome`, so a
private flake can add its own modules on top:

```nix
{
  inputs = {
    laggron.url = "github:laggron42/nix-laggron";
    nixpkgs.follows = "laggron/nixpkgs";
  };

  outputs = { laggron, ... }: {
    homeConfigurations."username" = laggron.lib.mkHome {
      system = "aarch64-darwin";
      username = "username";
      stateVersion = "26.05";
      modules = [ ./private.nix ];
    };
  };
}
```

`laggron.nodejs.enable = false;` skips installing nodejs, for machines where node comes from
elsewhere.
