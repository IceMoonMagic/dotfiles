{ pkgs, ... }:
{
  # List packages installed in system profile.
  environment.systemPackages = with pkgs; [
    bat
    bottom
    cloc
    compsize
    fastfetch
    fd
    tree
    rmlint
    nixfmt
    p7zip
    unrar
    #     unrar-free
  ];
  fonts.packages = with pkgs; [ nerd-fonts.noto-lite ];
  programs.nano.nanorc = builtins.readFile ../../../home/shells/nanorc;
}
