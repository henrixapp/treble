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
# 2. The Nginx Configuration
  nginxConf = pkgs.writeText "nginx.conf" ''
    events { worker_connections 1024; }
    
    # Run in background (daemonized)
    daemon on; 
    # Store logs in /tmp or stdout to avoid permission errors
    error_log stderr;
    pid /tmp/nginx_proxy.pid;

    http {
    include ${pkgs.nginx}/conf/mime.types;
      # Redirect temp paths to /tmp to avoid needing root/var permissions
      client_body_temp_path /tmp/nginx_client_body;
      proxy_temp_path       /tmp/nginx_proxy;
      fastcgi_temp_path     /tmp/nginx_fastcgi;
      uwsgi_temp_path       /tmp/nginx_uwsgi;
      scgi_temp_path        /tmp/nginx_scgi;
      
      access_log off;
    server {
        listen 8080;
        listen [::]:8080;
        # Enable http2 for NGINX 1.25.1+
    http2 on;
        # Proxy gRPC requests to treble gRPC backend
        location /app.henrix.treble.server.TrebleService/ {
          grpc_pass grpc://127.0.0.1:50051;
          grpc_read_timeout 86400;
          grpc_send_timeout 86400;
        }

        # 3. THIS IS THE WIRING: Point the root to your Nix store path
        location / {
          root ${treble-web}/share/treble-web;
          index index.html;
          
          # Required for React/SPA client-side routing to work
          try_files $uri $uri/ /index.html;
        }
      }
    }
  '';

  # 3. The Wrapper Script that ties them together
  treble-full = pkgs.writeShellScriptBin "treble-full" ''
    # Setup a trap to catch when the script exits (Ctrl+C or crash)
    # This ensures Nginx doesn't get left running as an orphan process.
    cleanup() {
      echo "Stopping Nginx..."
      ${pkgs.nginx}/bin/nginx -c ${nginxConf} -p /tmp -s quit
    }
    trap cleanup EXIT

    echo "Starting Nginx proxy on port 8080..."
    # Start Nginx. Because 'daemon on;' is set, it forks to the background automatically.
    ${pkgs.nginx}/bin/nginx -c ${nginxConf} -p /tmp

    echo "Starting main application..."
    # Run your main application in the foreground
    ${treble}/bin/treble $@
  '';
      in {
        packages = {
          default = treble-full;
          treble-full = treble-full;
          treble = treble;
          treble-web = treble-web;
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
