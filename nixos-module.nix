{ config, lib, pkgs, ... }:

with lib;

let
  cfg = config.services.treble;
in {
  options.services.treble = {
    enable = mkEnableOption "Treble CV Dartboard Scoring Server";

    package = mkOption {
      type = types.package;
      defaultText = literalExpression "pkgs.treble";
      description = "The treble package to use.";
    };

    cameras = mkOption {
      type = types.listOf types.int;
      default = [ 0 2 ];
      description = "List of camera device IDs (e.g. /dev/video0, /dev/video2 -> [0 2])";
    };

    user = mkOption {
      type = types.str;
      default = "treble";
      description = "User account under which treble runs.";
    };

    group = mkOption {
      type = types.str;
      default = "video";
      description = "Group under which treble runs (needs access to /dev/video* devices).";
    };

    configDir = mkOption {
      type = types.str;
      default = "/var/lib/treble/config";
      description = "Directory for camera matrices, rvecs/tvecs and configuration files.";
    };

    debugDir = mkOption {
      type = types.str;
      default = "/var/lib/treble/debug";
      description = "Directory for debug images and logs.";
    };

    openFirewall = mkOption {
      type = types.bool;
      default = true;
      description = "Whether to open port 50051 (gRPC) and port 5353 (mDNS UDP) in the firewall.";
    };
  };

  config = mkIf cfg.enable {
    # Ensure firewall ports are open if requested
    networking.firewall = mkIf cfg.openFirewall {
      allowedTCPPorts = [ 50051 ];
      allowedUDPPorts = [ 5353 ];
    };

    # Create system user if default 'treble' is used
    users.users = mkIf (cfg.user == "treble") {
      treble = {
        isSystemUser = true;
        group = cfg.group;
        extraGroups = [ "video" ];
        description = "Treble daemon user";
        home = "/var/lib/treble";
        createHome = true;
      };
    };

    systemd.services.treble = {
      description = "Treble CV Dartboard Scoring Server";
      after = [ "network.target" ];
      wantedBy = [ "multi-user.target" ];

      environment = {
        TREBLE_CONFIG_DIR = cfg.configDir;
        TREBLE_DEBUG_DIR = cfg.debugDir;
      };

      serviceConfig = {
        ExecStart = "${cfg.package}/bin/treble ${concatStringsSep " " (map toString cfg.cameras)}";
        Restart = "always";
        RestartSec = "5s";
        User = cfg.user;
        Group = cfg.group;
        SupplementaryGroups = [ "video" ];
        StateDirectory = "treble";
        WorkingDirectory = "/var/lib/treble";
        
        # Hardware access for V4L2 camera capture
        DeviceAllow = [ "/dev/video* rwb" "char-video4linux rwb" ];
        ProtectSystem = "full";
        PrivateTmp = true;
      };
    };
  };
}
