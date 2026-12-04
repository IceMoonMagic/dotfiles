{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./disko.nix
  ];

  networking.hostName = "t54";
  system.autoUpgrade = {
    allowReboot = true;
    viaGit.updateInputs = [
      "nixpkgs"
      "nixpkgs-unstable"
      "home-manager"
      "disko"
    ];
  };

  users.users.roboticat = {
    isNormalUser = true;
    uid = 1000;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };
  home-manager.users.roboticat = {
    imports = builtins.map (p: ../../../home + p) [
      /base.nix
      /accounts/icemoon.git.nix
      /accounts/roboticat.home.nix
    ];
  };
  nix.settings.trusted-users = [ "roboticat" ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  services.sshd.enable = true;

  virtualisation.quadlets = {
    abiotic-factor = {
      enable = false;
      openFirewall = true;
      gameDirectory = "/opt/Games/AbioticFactor";
      launchArgs.serverPassword = "AK47";
      launchArgs.worldSaveName = "Side7";
    };
    discord-bot.enable = true;
    home-assistant.enable = true;
    minecraft.enable = false;
  };
}
