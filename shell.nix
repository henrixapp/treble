{ pkgs ? import <nixpkgs> {} }:

let
  treble = pkgs.callPackage ./default.nix {};
in
pkgs.mkShell {
  inputsFrom = [ treble ];

  packages = with pkgs; [
    python3Packages.grpcio-tools
    python3Packages.protobuf
    protobuf
  ];

  shellHook = ''
    echo "Treble dev environment ready!"
    python -m grpc_tools.protoc -I. --python_out=. --grpc_python_out=. service/service.proto
  '';
}
