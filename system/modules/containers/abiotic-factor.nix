{
  config,
  options,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.virtualisation.quadlets.abiotic-factor;
in
{
  options.virtualisation.quadlets.abiotic-factor = with lib; {
    enable = mkEnableOption "Abiotic Factor Quadlet";
    gameDirectory = mkOption {
      description = "Top level path to put game files";
      type = types.str;
      example = "/opt/games/AbioticFactor";
    };
    winePrefix = mkOption {
      description = "Location of wine prefix to use";
      type = types.str;
      default = cfg.gameDirectory + "/pfx";
      example = "/opt/games/AbioticFactor/pfx";
    };
    autoUpdate = mkEnableOption "checking steam for updates before starting";
    # See https://github.com/NixOS/nixpkgs/blob/nixos-unstable/nixos/modules/services/networking/ssh/sshd.nix
    openFirewall = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Whether to automatically open the specified ports in the firewall.
      '';
    };
    # See https://github.com/DFJacob/AbioticFactorDedicatedServer/wiki/Technical-%E2%80%90-Launch-Parameters
    launchArgs =
      let
        ifElseEmpty = cond: value: if cond then value else "";
        ifNotNull = nullable: value: ifElseEmpty (!isNull nullable) value;
      in
      {
        # consoleWindow = mkOption {
        #   description = "Open server with visible console window";
        #   type = types.bool;
        #   default = false;
        #   example = true;
        #   apply = b: ifElseEmpty b "-log -newconsole";
        # };
        lanOnly = mkOption {
          description = "Run the server as LAN Only";
          type = types.bool;
          default = false;
          example = true;
          apply = b: ifElseEmpty b "-LANOnly";
        };
        platformLimited = mkOption {
          description = "Disable crossplay and only allow <service> users to access the server";
          type =
            with types;
            nullOr (enum [
              "PC"
              "Playstation"
              "Xbox"
            ]);
          default = null;
          example = "PC";
          apply = s: ifNotNull s "-PlatformLimited=\"${s}\"";
        };
        bindIp = mkOption {
          description = "Make the server bind/listen to a specific IP address";
          type = with types; nullOr str;
          default = null;
          apply = s: ifNotNull s "-MultiHome=\"${s}\"";
        };
        useLocalIps = mkOption {
          description = "Make the server bind to local IPs";
          type = types.bool;
          default = false;
          example = true;
          apply = b: ifElseEmpty b "-UseLocalIPs";
        };
        usePerfThreads = mkOption {
          description = "Whether to enable forcing the server to use performance threads on the CPU";
          type = types.bool;
          default = true;
          example = false;
          apply = b: ifElseEmpty b "-usepefthreads";
        };
        noAsyncLoadingThread = mkOption {
          description = "Force the server to pause to load new assets/level sectors";
          type = types.bool;
          default = false;
          example = true;
          apply = b: ifElseEmpty b "-NoAsyncLoadingThread";
        };
        port = mkOption {
          description = "The game port to use";
          type = types.int;
          default = 7777;
          apply = i: "-PORT=${toString i}";
        };
        queryPort = mkOption {
          description = "The port used for advertising the server on steam";
          type = with types; nullOr int;
          default = null;
          example = 27015;
          apply = i: ifNotNull i "-QUERYPORT=${toString i}";
        };
        serverPassword = mkOption {
          description = "The password for users to join the server";
          type = with types; nullOr str;
          default = null;
          apply = s: ifNotNull s "-ServerPassword=\"${s}\"";
        };
        adminPassword = mkOption {
          description = "Enables users to become a whitelisted admin in-game by typing in the password";
          type = with types; nullOr str;
          default = null;
          apply = s: ifNotNull s "-AdminPassword=\"${s}\"";
        };
        steamServerName = mkOption {
          description = "The name of the server that will appear in the server browser";
          type = with types; nullOr str;
          default = null;
          apply = s: ifNotNull s "-SteamServerName=\"${s}\"";
        };
        maxServerPlayers = mkOption {
          description = "Max amount of players in the server, 1-24";
          type = types.int;
          default = 6;
          apply = i: "-MaxServerPlayers=${toString i}";
        };
        worldSaveName = mkOption {
          description = "The world save folder to use";
          type = types.str;
          default = "Cascade";
          apply = s: "-WorldSaveName=\"${s}\"";
        };
        sandboxIniPath = mkOption {
          description = "Override path for the SandboxSettings.ini config";
          type = with types; nullOr str;
          default = null;
          apply = s: ifNotNull s "-SandboxIniPath=\"${s}\"";
        };
        adminIniPath = mkOption {
          description = "Override path for the Admin.ini config";
          type = with types; nullOr str;
          default = null;
          apply = s: ifNotNull s "-AdminIniPath=\"${s}\"";
        };
      };
    # No Docs?
    adminConfig = { };
    # See https://github.com/DFJacob/AbioticFactorDedicatedServer/wiki/Technical-%E2%80%90-Sandbox-Options
    sandboxConfig = { };
  };
  config = {
    networking.firewall.allowedUDPPorts =
      let
        opt = options.virtualisation.quadlets.abiotic-factor;
      in
      lib.optionals (cfg.enable && cfg.openFirewall) (opt.launchArgs.port.definitions)
      ++ (lib.optionals (
        cfg.openFirewall && !isNull (lib.elemAt opt.launchArgs.queryPort.definitions 0)
      ) (opt.launchArgs.queryPort.definitions));
    environment.etc = lib.optionalAttrs cfg.enable {
      "containers/systemd/abiotic-factor.container".text =
        let
          appImage = pkgs.dockerTools.buildImage {
            name = "abiotic-factor";
            copyToRoot = pkgs.buildEnv {
              name = "image-root";
              # pathsToLink = ["/bin"];
              paths = with pkgs; [
                steamcmd
                wine64
                script
              ];
            };
            config = {
              Env = [
                "WINEPREFIX=/abiotic-factor-pfx"
                "WINEDEBUG=-all"
                "GAME_DIR=/abiotic-factor"
                "AUTO_UPDATE = ${if cfg.autoUpdate then "" else "true"}"
              ];
              Cmd = [
                (lib.getExe script)
              ];
            };
            # inherit (cfg) uid gid;
            compressor = "zstd";
          };
          script = pkgs.writers.writeBashBin "entrypoint.sh" { } ''
            # Install / update if configured to OR folder doesn't exist
            if [ $AUTO_UPDATE -o ! -d "$GAME_DIR" ]; then
              steamcmd \
              +@sSteamCmdForcePlatformType windows \
              +force_install_dir "$GAME_DIR" \
              +login anonymous \
              +app_update 2857200 +quit
            fi

            exec wine64 "$GAME_DIR/AbioticFactor/Binaries/Win64/AbioticFactorServer-Win64-Shipping.exe" \
            ${lib.concatStringsSep " " (lib.attrValues cfg.launchArgs)}
          '';
        in
        ''
          [Unit]
          Description=Abiotic Factor server
          Wants=network-online.target
          After=network-online.target

          [Container]
          ContainerName=abiotic-factor
          Image=docker-archive:${appImage}
          Pull=newer
          Network=host
          Volume=${cfg.gameDirectory}:/abiotic-factor
          Volume=${cfg.winePrefix}:/abiotic-factor-pfx
          Volume=/etc/localtime:/etc/localtime:ro
          Volume=/run/dbus:/run/dbus:ro

          [Service]
          Slice=quadlets.slice
          Restart=always
          TimeoutStopSec = 10
          KillMode = mixed
          SuccessExitStatus = 153

          [Install]
          WantedBy=quadlets.target
        '';
    };
  };
}
