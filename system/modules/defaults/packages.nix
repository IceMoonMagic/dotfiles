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
    nerd-fonts.noto-lite
  ];
  programs.nano.nanorc = builtins.readFile ../../../home/shells/nanorc;
}
