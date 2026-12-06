{
  description = "Treble Computer Vision Dartboard Scoring Server for Raspberry Pi";

  nixConfig = {
    extra-substituters = [
      "https://nixos-raspberrypi.cachix.org"
    ];
    extra-trusted-public-keys = [
      "nixos-raspberrypi.cachix.org-1:4iMO9LXa8BqhU+Rpg6LQKiGa2lsNh/j2oiYLNOQ5sPI="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    nixos-raspberrypi.url = "github:nvmd/nixos-raspberrypi/main";
  };

  outputs = { self, nixpkgs, flake-utils, nixos-raspberrypi, ... }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };
        treble = pkgs.callPackage ./default.nix {};
        treble-web = pkgs.callPackage ./web/default.nix {};
        treble-mock-board = pkgs.callPackage ./mock_board/default.nix {};
        install-ssh-key = pkgs.writeShellApplication {
          name = "install-ssh-key";
          runtimeInputs = [ pkgs.openssh pkgs.sshpass ];
          text = ''
            exec ${./scripts/install-ssh-key.sh} "$@"
          '';
        };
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
          treble-mock-board = treble-mock-board;
        } // pkgs.lib.optionalAttrs (system == "aarch64-linux") {
          rpi4-image = self.nixosConfigurations.rpi4.config.system.build.sdImage;
          rpi5-image = self.nixosConfigurations.rpi5.config.system.build.sdImage;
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
          treble-mock-board = flake-utils.lib.mkApp {
            drv = treble-mock-board;
            name = "treble-mock-board";
          };
          install-ssh-key = flake-utils.lib.mkApp {
            drv = install-ssh-key;
            name = "install-ssh-key";
          };
        };

        devShells.default = import ./shell.nix { inherit pkgs; };
      }
    ) // (
      let
        mkRpiSystem = boardModules:
          nixos-raspberrypi.lib.nixosSystem {
            modules = boardModules ++ [
              nixos-raspberrypi.nixosModules.sd-image
              self.nixosModules.default
              ./rpi-common.nix
            ];
          };
      in {
        nixosModules = {
          default = { ... }: {
            imports = [ ./nixos-module.nix ];
            nixpkgs.overlays = [
              (final: prev: {
                treble = final.callPackage ./default.nix { };
                treble-web = final.callPackage ./web/default.nix { };
              })
            ];
          };
          treble = self.nixosModules.default;
        };

        nixosConfigurations = {
          rpi4 = mkRpiSystem [
            nixos-raspberrypi.nixosModules.raspberry-pi-4.base
          ];
          rpi5 = mkRpiSystem [
            nixos-raspberrypi.nixosModules.raspberry-pi-5.base
            nixos-raspberrypi.nixosModules.raspberry-pi-5.page-size-16k
          ];
        };
      }
    );
}
