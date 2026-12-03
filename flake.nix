{
  description = "marijan's website";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/c555305170f8bdcc9d420912c04cdf3d6d61d08c";
    treefmt-nix.url = "github:numtide/treefmt-nix/36bb2486e0426bb2b4bee60f62378aa45f8a74e2";
    treefmt-nix.flake = false;
    npmlock2nix.url = "github:nix-community/npmlock2nix/4d9060afbaa5f57ee0b8ef11c7044ed287a7d302";
    npmlock2nix.flake = false;
  };

  outputs = { self, nixpkgs, npmlock2nix, treefmt-nix, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        overlays = [
          (final: prev: {
            # npmlock2nix's legacy name refers to the current slim Node LTS, not Node 16.
            nodejs-16_x = final.nodejs-slim;
            npmlock2nix = pkgs.callPackage npmlock2nix { };
            treefmt-nix = import treefmt-nix;
          })
          (import ./overlay.nix)
        ];
      };
    in
    {
      overlays.default = import ./overlay.nix;

      apps.${system} = {
        gh-deploy = {
          type = "app";
          program = "${pkgs.lib.getExe pkgs.gh-deploy}";
        };

        srht-deploy = {
          type = "app";
          program = "${pkgs.lib.getExe pkgs.srht-deploy}";
        };
      };

      packages.${system} = {
        inherit (pkgs) dist;
        default = self.packages.${system}.dist;
      };
    };
}
