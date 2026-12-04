{ config, lib, pkgs, ... }:

with lib;

let
  cfg = config.services.treble;
in {
  options.services.treble = {
    enable = mkEnableOption "Treble CV Dartboard Scoring Server";

    package = mkOption {
      type = types.package;
      default = pkgs.treble;
      defaultText = literalExpression "pkgs.treble";
      description = "The treble package to use.";
    };

    cameras = mkOption {
      type = types.listOf types.int;
      default = [ 0 2 4 6];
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

    boardName = mkOption {
      type = types.nullOr types.str;
      default = null;
      description = "Human-friendly Board Server name advertised via mDNS (defaults to TrebleServer (<hostname>)).";
    };

    webClient = {
      enable = mkOption {
        type = types.bool;
        default = true;
        description = "Whether to serve the Treble Web Admin UI via Nginx.";
      };

      package = mkOption {
        type = types.package;
        default = pkgs.treble-web;
        defaultText = literalExpression "pkgs.treble-web";
        description = "The treble-web static package to serve.";
      };

      port = mkOption {
        type = types.port;
        default = 8080;
        description = "HTTP port to serve the Web Admin interface on.";
      };
    };
  };

  config = mkIf cfg.enable {
    # Ensure firewall ports are open if requested
    networking.firewall = mkIf cfg.openFirewall {
      allowedTCPPorts = [ 50051 ] ++ (optional cfg.webClient.enable cfg.webClient.port);
      allowedUDPPorts = [ 5353 ];
    };

    # Nginx Web Client Service configuration
    services.nginx = mkIf cfg.webClient.enable {
      enable = true;
      virtualHosts."treble-web" = {
        listen = [ { addr = "0.0.0.0"; port = cfg.webClient.port; } ];
        locations."/" = {
          root = "${cfg.webClient.package}/share/treble-web";
          index = "index.html";
          tryFiles = "$uri $uri/ /index.html";
        };
        # Proxy gRPC-Web requests to Python gRPC-Web proxy backend
        locations."/app.henrix.treble.server.TrebleService/" = {
          proxyPass = "http://127.0.0.1:8081";
          extraConfig = ''
            proxy_http_version 1.1;
            proxy_set_header Connection "";
            proxy_read_timeout 86400;
            proxy_send_timeout 86400;
            proxy_buffering off;
          '';
        };
      };
    };

    systemd.services.treble-grpc-web-proxy = mkIf cfg.webClient.enable {
      description = "Treble gRPC-Web to gRPC Proxy";
      after = [ "network.target" ];
      wantedBy = [ "multi-user.target" ];

      serviceConfig = {
        ExecStart = "${cfg.package}/bin/treble-grpc-web-proxy --bind 127.0.0.1 --port 8081 --grpc-target 127.0.0.1:50051";
        Restart = "always";
        RestartSec = "5s";
        User = cfg.user;
        Group = cfg.group;
      };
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
      } // optionalAttrs (cfg.boardName != null) {
        TREBLE_BOARD_NAME = cfg.boardName;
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
