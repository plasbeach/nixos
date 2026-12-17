{
  description = "plastic beach NixOS configuration (Hyprland + Noctalia, ported from CachyOS)";

  inputs = {
    # Rolling like CachyOS. Hyprland's Lua config, noctalia and noctalia-greeter
    # all need nixos-unstable right now.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      user = "plastic";
    in
    {
      nixosConfigurations.beach = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs user; };
        modules = [
          ./hosts/beach
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "hm-backup";
              extraSpecialArgs = { inherit inputs user; };
              users.${user} = import ./home;
            };
          }
        ];
      };

      # Bootable USB installer: `nix build .#iso`, then flash result/iso/*.iso
      nixosConfigurations.installer = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit self inputs; };
        modules = [ ./installer/iso.nix ];
      };
      packages.x86_64-linux.iso = self.nixosConfigurations.installer.config.system.build.isoImage;

      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-rfc-style;
    };
}
