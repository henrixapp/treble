{ pkgs ? import <nixpkgs> {} }:

pkgs.buildNpmPackage {
  pname = "treble-web";
  version = "0.1.0";
  src = ./.;

  npmDepsHash = "sha256-RLhiBLVQf/ZimixvObv45iC7TtqxEPS5loT6ZgeSc74=";

  # Explicitly add nodejs to your nativeBuildInputs so our wrapper can find it
  nativeBuildInputs = [ pkgs.protobuf pkgs.nodejs ];

  postPatch = ''
    cp ${../service/service.proto} service.proto
  '';

preBuild = ''
    # 1. Resolve exactly what file the npm symlink points to
    REAL_PLUGIN_PATH=$(readlink -f ./node_modules/.bin/protoc-gen-ts)
    
    # 2. Remove the faulty symlink/file
    rm -f ./node_modules/.bin/protoc-gen-ts
    
    # 3. Create a fresh wrapper script pointing to Nix's bash and Node
    # FIX: $REAL_PLUGIN_PATH is NOT escaped so it evaluates immediately during the build phase
    cat <<EOF > ./node_modules/.bin/protoc-gen-ts
    #!${pkgs.stdenv.shell}
    exec ${pkgs.nodejs}/bin/node "$REAL_PLUGIN_PATH" "\$@"
    EOF
    
    # 4. Guarantee it is executable for protoc
    chmod +x ./node_modules/.bin/protoc-gen-ts
  '';

  postBuild = ''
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