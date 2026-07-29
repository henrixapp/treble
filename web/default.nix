{ pkgs ? import <nixpkgs> {} }:

pkgs.buildNpmPackage {
  pname = "treble-web";
  version = "0.1.0";

  src = ./.;

  # Hash generated via prefetch-npm-deps / buildNpmPackage
  npmDepsHash = "sha256-bNblbcIbBqLfty7NBPBMOzxscDoH9FOnPOPi6EsjdMI=";


  installPhase = ''
    mkdir -p $out/share/treble-web
    cp -r dist/* $out/share/treble-web/
  '';

  meta = with pkgs.lib; {
    description = "React / TypeScript Admin Dashboard for Treble CV Dartboard Server";
    homepage = "https://github.com/henrixapp/treble";
    license = licenses.mit;
    platforms = platforms.all;
  };
}
