{
  description = "nixDeduplicate";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  };

  outputs =
    { self, nixpkgs, ... }:
    let
      sys = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${sys};

      merge = pkgs.stdenv.mkDerivation {
        name = "deduplicateDerivation";
        src = self;

        installPhase = "
          mkdir -p $out/bin/
          cp -r deduplicate.py $out/bin/
        ";
      };
    in
    {
      packages.${sys} = {

        default = merge;

        dockerImage = pkgs.dockerTools.buildLayeredImage {
          name = "deduplicate";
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
