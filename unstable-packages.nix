nixpkgs: nixpkgs-unstable: _: prev:
let
  system = prev.stdenv.system;
  pkgs = nixpkgs.legacyPackages.${system};
  pkgs-unstable = nixpkgs-unstable.legacyPackages.${system};
in
{
  inherit (pkgs-unstable)
    ;
  nerd-fonts.noto-lite = pkgs.nerd-fonts.noto.overrideAttrs {
    preInstall = "find -not -name 'NotoSansMNerdFontMono*' -delete";
  };
}
