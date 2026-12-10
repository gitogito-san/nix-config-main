# flake.nix
{
  description = "NixOS configuration flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-2511.url = "github:nixos/nixpkgs/nixos-25.11";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager-stable = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    flake-parts.url = "github:hercules-ci/flake-parts";
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix.url = "github:danth/stylix";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    playit = {
      url = "github:pedorich-n/playit-nixos-module";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } (
      { self, ... }:
      {
        imports = [
          inputs.treefmt-nix.flakeModule
        ];

        systems = [ "x86_64-linux" ];

        perSystem =
          {
            pkgs,
            system,
            ...
          }:
          {
            treefmt.config = {
              projectRootFile = "flake.nix";
              programs.nixfmt.enable = true;
              settings.formatter.nixfmt.excludes = [
                "*.age"
                "*.jpg"
                "*.png"
                "flake.lock"
              ];
            };
            devShells.default = pkgs.mkShell {
              packages = [
                inputs.agenix.packages.${system}.default
                inputs.deploy-rs.packages.${system}.deploy-rs
                pkgs.statix
                pkgs.deadnix
                pkgs.nixfmt
              ];
            };
          };

        flake = {
          nixosConfigurations = {
            # ---------- Lifebook Configuration (unstable) ----------
            lifebook = inputs.nixpkgs.lib.nixosSystem {
              specialArgs = { inherit inputs; };
              modules = [
                { nixpkgs.hostPlatform = "x86_64-linux"; }
                ./hosts/lifebook
                inputs.home-manager.nixosModules.default
                inputs.agenix.nixosModules.default
                inputs.stylix.nixosModules.stylix
                inputs.nix-index-database.nixosModules.nix-index
                {
                  home-manager = {
                    useGlobalPkgs = true;
                    useUserPackages = true;
                    extraSpecialArgs = { inherit inputs; };
                    users.ya = ./home/ya/lifebook.nix;
                  };
                }
              ];
            };

            # ---------- Trigkey Configuration (stable 26.11) ----------
            trigkey = inputs.nixpkgs-stable.lib.nixosSystem {
              specialArgs = { inherit inputs; };
              modules = [
                { nixpkgs.hostPlatform = "x86_64-linux"; }
                ./hosts/trigkey
                inputs.home-manager-stable.nixosModules.default
                inputs.agenix.nixosModules.default
                inputs.playit.nixosModules.default
                inputs.nix-index-database.nixosModules.nix-index
                {
                  home-manager = {
                    useGlobalPkgs = true;
                    useUserPackages = true;
                    extraSpecialArgs = { inherit inputs; };
                    users.ya = ./home/ya/trigkey.nix;
                  };
                }
              ];
            };
          };

          deploy.nodes.trigkey = {
            hostname = "ya";
            fastConnection = true;
            profiles.system = {
              sshUser = "ya";
              user = "root";
              remoteBuild = true;
              path = inputs.deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.trigkey;
            };
          };
        };
      }
    );
}
