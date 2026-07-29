{
  description = "Treble Computer Vision Dartboard Scoring Server for Raspberry Pi";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };
        treble = pkgs.callPackage ./default.nix {};
      in {
        packages = {
          default = treble;
          treble = treble;
        };

        apps = {
          default = flake-utils.lib.mkApp {
            drv = treble;
            name = "treble";
          };
          treble-client = flake-utils.lib.mkApp {
            drv = treble;
            name = "treble-client";
          };
        };

        devShells.default = import ./shell.nix { inherit pkgs; };
      }
    ) // {
      nixosModules = {
        default = import ./nixos-module.nix;
        treble = import ./nixos-module.nix;
      };
    };
}
