{ pkgs, ... }:
{
  services.kmscon = {
    enable = true;
    fonts = [
      {
        name = "NotoSansM Nerd Font";
        package = pkgs.nerd-fonts.noto-lite;
      }
    ];
  };
}
