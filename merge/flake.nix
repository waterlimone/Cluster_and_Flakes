{
  description = "nixMerge";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  };

  outputs =
    { self, nixpkgs, ... }:
    let
      sys = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${sys};

      merge = pkgs.stdenv.mkDerivation {
        name = "mergeDerivation";
        src = self;

        installPhase = "
          mkdir -p $out/bin/
          cp -r remove_non_general.py $out/bin/
        ";
      };
    in
    {
      packages.${sys} = {

        default = merge;

        dockerImage = pkgs.dockerTools.buildLayeredImage {
          name = "merge";
          tag = "v1.00";

          contents = [
            merge
            (pkgs.python314.withPackages (
              ps: with ps; [
                polars
              ]
            ))
            pkgs.bash
          ];

          config = {
            Env = [ "PATH=/bin:$PATH" ];
            Cmd = [ "bash" ];

          };
        };
      };

      devShells.${sys}.default = pkgs.mkShell {
        packages = [
          merge
          (pkgs.python314.withPackages (
            ps: with ps; [
              polars
            ]
          ))
        ];
      };
    };
}
