{
  description = "plastic beach NixOS configuration (Hyprland + beach-shell)";

  inputs = {
    # Stable release. A few desktop pieces that move fast (Noctalia shell and
    # its greeter) come from nixos-unstable, see the overlay in outputs.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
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

    # The zoomable fractal wallpaper of beach-shell
    fractal-desktop = {
      url = "github:plasbeach/fractal-desktop/main";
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
      # Packages taken from nixos-unstable on top of the stable base: Noctalia
      # and noctalia-greeter (the config uses features newer than the
      # versions in 26.11). Hyprland is the same 0.57 on both.
      unstableOverlay = final: prev: {
        inherit
          (import inputs.nixpkgs-unstable {
            inherit (prev.stdenv.hostPlatform) system;
            config.allowUnfree = true;
          })
          noctalia
          noctalia-greeter
          ;
      };
      # host: folder in hosts/ and nixosConfigurations name
      # profile: "plasbeach" (personal apps and accounts) or "generic"
      mkSystem =
        {
          host,
          user,
          profile,
        }:
        nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs user profile host; };
          modules = [
            { nixpkgs.overlays = [ unstableOverlay ]; }
            ./hosts/${host}
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "hm-backup";
                extraSpecialArgs = { inherit inputs user profile host; };
                users.${user} = import ./home;
              };
            }
          ];
        };

      # user name, host name, time zone of the generic host (from the installer)
      genericSettings = import ./hosts/generic/settings.nix;
    in
    {
      # plasbeach's laptop: user plastic, personal apps, Nextcloud, school stuff
      nixosConfigurations.beach = mkSystem {
        host = "beach";
        user = "plastic";
        profile = "plasbeach";
      };

      # Same desktop for anyone else: your own user name, everyday apps only
      nixosConfigurations.generic = mkSystem {
        host = "generic";
        inherit (genericSettings) user;
        profile = "generic";
      };

      # Bootable USB installer: `nix build .#iso`, then flash result/iso/*.iso
      nixosConfigurations.installer = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit self inputs; };
        modules = [ ./installer/iso.nix ];
      };
      packages.x86_64-linux.iso = self.nixosConfigurations.installer.config.system.build.isoImage;
      # from any NixOS live USB: sudo nix run github:plasbeach/nixos#install-beach
      packages.x86_64-linux.install-beach = import ./installer/package.nix {
        inherit self inputs;
        pkgs = nixpkgs.legacyPackages.x86_64-linux;
      };
      # .vsix and .jar of the editor themes, to install by hand
      packages.x86_64-linux.editor-themes =
        nixpkgs.legacyPackages.x86_64-linux.callPackage ./assets/editor-themes
          { };

      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-rfc-style;
    };
}
