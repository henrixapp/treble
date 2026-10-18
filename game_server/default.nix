{ pkgs ? import <nixpkgs> {} }:

pkgs.buildGoModule {
  pname = "treble-game-server";
  version = "0.1.0";
  src = ./.;

  vendorHash = "sha256-DE2ApITNgd6pHtiurEF6DFW+Y3cq0vqzF60htLEj6Cw=";

  subPackages = [ "cmd/server" ];

  postInstall = ''
    if [ -f $out/bin/server ]; then
      mv $out/bin/server $out/bin/treble-game-server
    fi
  '';

  meta = with pkgs.lib; {
    description = "Authoritative Go Game Server and WebRTC Coordinator for Treble";
    homepage = "https://github.com/henrixapp/treble";
    license = licenses.mit;
    platforms = platforms.all;
  };
}
