{ pkgs ? import <nixpkgs> {} }:

let
  python = pkgs.python3;
in
python.pkgs.buildPythonApplication {
  pname = "treble";
  version = "0.1.0";
  format = "pyproject";

  src = pkgs.lib.cleanSourceWith {
    src = ./.;
    filter = path: type:
      let
        base = baseNameOf path;
      in
        base != "rasp" && base != "debug" && base != "result" && base != "node_modules";
  };

  nativeBuildInputs = with python.pkgs; [
    setuptools
    grpcio-tools
    protobuf
  ];

  pythonRemoveDeps = [
    "opencv-python"
  ];

  propagatedBuildInputs = with python.pkgs; [

    grpcio
    protobuf
    numpy
    opencv4
    scikit-learn
    scipy
    threadpoolctl
    joblib
    ifaddr
    zeroconf
  ];

  preBuild = ''
    python -m grpc_tools.protoc -I. --python_out=. --grpc_python_out=. service/service.proto
  '';

  pythonImportsCheck = [
    "service"
    "service.line_finder"
    "service.service_pb2"
    "service.service_pb2_grpc"
  ];

  meta = with pkgs.lib; {
    description = "Computer vision dartboard scoring gRPC server for Raspberry Pi";
    homepage = "https://github.com/henrix/treble";
    license = licenses.mit;
    maintainers = [ ];
    platforms = platforms.linux;
  };
}
