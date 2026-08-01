load("@pypi//:requirements.bzl", "requirement")
load("@rules_proto//proto:defs.bzl", "proto_library")
load("@rules_proto_grpc_python//:defs.bzl", "python_grpc_library")
load("@rules_python//python:py_binary.bzl", "py_binary")

proto_library(
    name = "service_proto",
    srcs = ["service.proto"],
    visibility = ["//visibility:public"],
)

python_grpc_library(
    name = "service_python_grpc",
    protos = [":service_proto"],
    visibility = ["//visibility:public"],
)

py_binary(
    name = "server",
    srcs = [
        "board_camera.py",
        "board_manager.py",
        "line_finder.py",
        "server.py",
        "settings.py",
    ],
    imports = ["."],
    deps = [
        "service_python_grpc",
        requirement("numpy"),
        requirement("scikit-learn"),
        requirement("threadpoolctl"),
        requirement("opencv-python"),
        requirement("zeroconf"),
        requirement("ifaddr"),
        "//service/utils",
    ],
)

py_binary(
    name = "client",
    srcs = ["client.py"],
    deps = [
        "service_python_grpc",
        requirement("numpy"),
    ],
)

py_binary(
    name = "grpc_web_proxy",
    srcs = ["grpc_web_proxy.py"],
    deps = [
        requirement("grpcio"),
    ],
)
