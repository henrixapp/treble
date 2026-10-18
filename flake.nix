{
  description = "Treble Computer Vision Dartboard Scoring Server for Raspberry Pi";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };
        treble = pkgs.callPackage ./default.nix {};
        treble-web = pkgs.callPackage ./web/default.nix {};
        treble-game-server = pkgs.callPackage ./game_server/default.nix {};
  # 2. The Nginx Configuration
  nginxConf = pkgs.writeText "nginx.conf" ''
    error_log stderr info;
    pid /tmp/nginx_treble.pid;
    daemon off;

    events {
      worker_connections 1024;
    }

    http {
      include ${pkgs.nginx}/conf/mime.types;
      default_type application/octet-stream;
      access_log /tmp/nginx_treble_access.log;

      client_body_temp_path /tmp/nginx_treble_client_body;
      proxy_temp_path /tmp/nginx_treble_proxy;
      fastcgi_temp_path /tmp/nginx_treble_fastcgi;
      uwsgi_temp_path /tmp/nginx_treble_uwsgi;
      scgi_temp_path /tmp/nginx_treble_scgi;

      server {
        listen 8080;
        server_name localhost;

        location / {
          root ${treble-web}/share/treble-web;
          index index.html;
          try_files $uri $uri/ /index.html;
        }

        location /app.henrix.treble.server.TrebleService/ {
          proxy_pass http://127.0.0.1:8081;
          proxy_http_version 1.1;
          proxy_set_header Connection "";
          proxy_read_timeout 86400;
          proxy_send_timeout 86400;
          proxy_buffering off;
        }
      }
    }
  '';

  # 3. The Wrapper Script that ties them together
  treble-full = pkgs.writeShellScriptBin "treble-full" ''
    cleanup() {
      echo "Stopping Nginx and gRPC-Web proxy..."
      if [ -n "$PROXY_PID" ]; then kill "$PROXY_PID" 2>/dev/null || true; fi
      if [ -n "$NGINX_PID" ]; then kill "$NGINX_PID" 2>/dev/null || true; fi
      if [ -n "$PROXY_PID" ]; then wait "$PROXY_PID" 2>/dev/null || true; fi
      if [ -n "$NGINX_PID" ]; then wait "$NGINX_PID" 2>/dev/null || true; fi
    }
    trap cleanup EXIT INT TERM

    echo "Starting Python gRPC-Web proxy on port 8081..."
    ${treble}/bin/treble-grpc-web-proxy --bind 127.0.0.1 --port 8081 --grpc-target 127.0.0.1:50051 &
    PROXY_PID=$!

    echo "Starting Nginx proxy on port 8080..."
    ${pkgs.nginx}/bin/nginx -c ${nginxConf} &
    NGINX_PID=$!

    echo "Starting main application..."
    # Run main application in foreground
    ${treble}/bin/treble "$@"
  '';
      in {
        packages = {
          default = treble-full;
          treble-full = treble-full;
          treble = treble;
          treble-web = treble-web;
          treble-game-server = treble-game-server;
        };


        apps = {
          default = flake-utils.lib.mkApp {
            drv = treble-full;
            name = "treble-full";
          };
          full = flake-utils.lib.mkApp {
            drv = treble-full;
            name = "treble-full";
          };
          treble = flake-utils.lib.mkApp {
            drv = treble;
            name = "treble";
          };
          treble-client = flake-utils.lib.mkApp {
            drv = treble;
            name = "treble-client";
          };
          treble-game-server = flake-utils.lib.mkApp {
            drv = treble-game-server;
            name = "treble-game-server";
          };
        };

        devShells.default = import ./shell.nix { inherit pkgs; };
      }
    ) // {
      nixosModules = {
        default = { ... }: {
          imports = [ ./nixos-module.nix ];
          nixpkgs.overlays = [
            (final: prev: {
              treble = final.callPackage ./default.nix { };
              treble-web = final.callPackage ./web/default.nix { };
              treble-game-server = final.callPackage ./game_server/default.nix { };
            })
          ];
        };
        treble = self.nixosModules.default;
      };

      nixosConfigurations.rpi = nixpkgs.lib.nixosSystem {
        system = "aarch64-linux";
        modules = [
          self.nixosModules.default
          ({ pkgs, ... }: {
            nixpkgs.hostPlatform = "aarch64-linux";
            system.stateVersion = "24.05";
            boot.loader.grub.enable = false;
            fileSystems."/" = {
              device = "/dev/disk/by-label/NIXOS_SD";
              fsType = "ext4";
            };

            # Enable OpenSSH daemon for remote inspection & management
            services.openssh = {
              enable = true;
              settings = {
                PermitRootLogin = "prohibit-password";
                PasswordAuthentication = false;
              };
            };

            # Authorize SSH public key for remote root inspection
            users.users.root.openssh.authorizedKeys.keys = [
              "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIN5ws/lahZTvlaW1dC38LgRBcYU6ozav5Tx7qSlrRS4 henrik@HenrixRack"
            ];

            # Regular user henrik with sudo access
            users.users.henrik = {
              isNormalUser = true;
              extraGroups = [ "wheel" "video" ];
              openssh.authorizedKeys.keys = [
                "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIN5ws/lahZTvlaW1dC38LgRBcYU6ozav5Tx7qSlrRS4 henrik@HenrixRack"
              ];
            };

            # Passwordless sudo for deployment & administrative tasks
            security.sudo.wheelNeedsPassword = false;

            # Enable Treble service
            services.treble = {
              enable = true;
              cameras = [ 0 2 4 6 ];
              openFirewall = true;
              webClient = {
                enable = true;
                port = 8080;
              };
            };
          })
        ];
      };
    };
}
