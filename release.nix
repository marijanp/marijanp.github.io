let

  flakeLock = builtins.fromJSON (builtins.readFile ./flake.lock);
  getSource = inputName: fetchTarball
    (
      let input = flakeLock.nodes.${inputName}.locked;
      in
      {
        url = input.url
          or "https://github.com/${input.owner}/${input.repo}/archive/${input.rev}.tar.gz";
        sha256 = input.narHash;
      }
    );
  pkgs = import (getSource "nixpkgs") {
    overlays = [
      (final: prev: {
        # npmlock2nix's legacy name refers to the current slim Node LTS, not Node 16.
        nodejs-16_x = final.nodejs-slim;
        npmlock2nix = pkgs.callPackage (getSource "npmlock2nix") { };
      })
      (import ./overlay.nix)
    ];
  };
in
{
  inherit (pkgs) dist;
  devShell = pkgs.mkShell {
    inputsFrom = [ pkgs.dist ];
    packages = with pkgs; [
      simple-http-server
      nodejs-slim
      nodejs-slim.npm
      nixpkgs-fmt
      gh-deploy
      srht-deploy
    ];
  };
}
