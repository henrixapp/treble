{ pkgs ? import <nixpkgs> {} }:

let
  python = pkgs.python3;
in
python.pkgs.buildPythonApplication {
  pname = "treble-mock-board";
  version = "0.1.0";
  format = "pyproject";

  src = pkgs.lib.cleanSourceWith {
    src = ../.;
    filter = path: type:
      let
        rel = pkgs.lib.removePrefix (toString ../. + "/") (toString path);
      in
        rel == "mock_board"
        || pkgs.lib.hasPrefix "mock_board/" rel
        || rel == "service"
        || rel == "service/service.proto";
  };

  nativeBuildInputs = with python.pkgs; [
    setuptools
    grpcio-tools
    protobuf
  ];

  propagatedBuildInputs = with python.pkgs; [
    grpcio
    pillow
    protobuf
    zeroconf
  ];

  nativeCheckInputs = with python.pkgs; [
    pytestCheckHook
  ];

  preBuild = ''
    cp mock_board/pyproject.toml pyproject.toml
    mkdir -p service
    touch service/__init__.py
    python -m grpc_tools.protoc -I. --python_out=. service/service.proto
  '';

  pythonImportsCheck = [
    "mock_board"
    "mock_board.main"
    "service.service_pb2"
  ];

  meta = with pkgs.lib; {
    description = "Standalone Mock Board gRPC & Web simulator for TrebleService";
    license = licenses.mit;
  };
}
