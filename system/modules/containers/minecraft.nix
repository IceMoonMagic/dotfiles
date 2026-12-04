{
  config,
  lib,
  ...
}:

let
  cfg = config.virtualisation.quadlets.minecraft;
in
with lib;
{
  options.virtualisation.quadlets.minecraft = {
    enable = mkEnableOption "Minecraft Quadlet";
    dataDir = mkOption {
      description = "The data directory";
      type = types.str;
      default = "/var/lib/minecraft";
    };
    port = mkOption {
      description = "The game port to use";
      type = types.int;
      default = 25565;
    };
    openFirewall = mkOption {
      description = "Whether to open the firewall for the specified frontend port";
      type = types.bool;
      default = true;
    };
  };
  config = {
    environment.etc = optionalAttrs cfg.enable {
      "containers/systemd/minecraft.container".text = ''
        [Unit]
        Description=a Minecraft server for friends
        Requires=network-online.target
        After=network-online.target

        [Container]
        ContainerName=minecraft
        Image=itzg/minecraft-server:latest
        Pull=newer
        PodmanArgs=--attach stdin --tty
        Environment=EULA=TRUE
        Environment=TYPE=FORGE
        Environment=VERSION=1.19.4
        Environment=FORGE_VERSION=45.4.0
        Environment=CF_SERVER_MOD=modpack.zip
        Environment=USE_MODPACK_START_SCRIPT=false
        Environment=INIT_MEMORY=4G
        Environment=MAX_MEMORY=12G
        Network=host
        PublishPort=${builtins.toString cfg.port}:25565
        Volume=${cfg.dataDir}:/data
        Volume=/etc/localtime:/etc/localtime:ro
        Volume=/run/dbus:/run/dbus:ro

        [Service]
        Slice=quadlets.slice
        Restart=always

        [Install]
        WantedBy=quadlets.target
      '';
    };
    networking.firewall.allowedTCPPorts = lib.optional (cfg.enable && cfg.openFirewall) cfg.port;
  };
}
