#!/usr/bin/env bash

if ! command -v cmake >/dev/null 2>&1; then
  echo "error: no cmake found"
  exit 1
fi
if ! command -v emcmake >/dev/null 2>&1; then
  echo "error: no emcmake found. download emscripten at https://emscripten.org/docs/getting_started/downloads.html"
  exit 1
fi
if ! command -v spider-cli >/dev/null 2>&1; then
  echo "error: no spider-cli found. download spider at https://github.com/SovereignSatellite/spider"
  exit 1
fi

DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )

cd $DIR/..

if [[ ! -d build-wasm ]]; then
  emcmake cmake -B build-wasm -S . -DCMAKE_BUILD_TYPE=Release -G Ninja || exit 1
fi

cmake --build build-wasm -j8 || exit 1
spider-cli compile build-wasm/april.wasm > io/aprilwasm.luau || exit 1

printf "\nreturn { imports = rt_import_map, exports = rt_export_map, module = module }\n" >> io/aprilwasm.luau
