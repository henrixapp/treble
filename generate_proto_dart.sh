#!/usr/bin/env bash
set -euo pipefail

# Ensure protoc-gen-dart from pub-cache is in PATH
export PATH="$PATH:$HOME/.pub-cache/bin"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

OUTPUT_DIR="flutter/lib/generated"
mkdir -p "$OUTPUT_DIR"

echo "Compiling service/service.proto for Flutter (Dart)..."
protoc -Iservice --dart_out=grpc:"$OUTPUT_DIR" service/service.proto

echo "Compiling proto/remote_game.proto for Flutter (Dart)..."
protoc -Iproto --dart_out=grpc:"$OUTPUT_DIR" proto/remote_game.proto

echo "Successfully generated Dart protobuf files in $OUTPUT_DIR"
