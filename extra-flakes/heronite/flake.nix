{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };
  outputs =
    { self, nixpkgs }:
    let
      lib = nixpkgs.lib;
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forEachSystem = lib.genAttrs supportedSystems;
      getPkgs = system: nixpkgs.legacyPackages.${system};
    in
    {
      packages = forEachSystem (system: {
        default = self.packages.${system}.heronite;
        heronite = (getPkgs system).callPackage ./heronite.nix { };
      });
    };
}
