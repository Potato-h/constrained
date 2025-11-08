{
  description = "constrained";

  inputs = {
    nixpkgs = { 
      url = "github:nixos/nixpkgs?rev=b6f6c613838dd776620c34e8f15fe4d8a9cdf9c0";
    };
    flake-parts.url = "github:hercules-ci/flake-parts";
    haskell-flake.url = "github:srid/haskell-flake";
  };

  outputs = inputs @ {
    self,
    flake-parts,
    nixpkgs,
    ...
  }:
    flake-parts.lib.mkFlake {inherit inputs;} {
      systems = nixpkgs.lib.systems.flakeExposed;
      imports = [
        inputs.haskell-flake.flakeModule
      ];
      perSystem = {self', config, pkgs, ...}: {
        haskellProjects.default = {
          autoWire = [ "packages" "checks" ];
        };
        devShells.default = pkgs.mkShell {
          name = "constrained package devshell";
          buildInputs = [ pkgs.bashInteractive ];
          inputsFrom = [
            config.haskellProjects.default.outputs.devShell
          ];
        };
      };
    };
}