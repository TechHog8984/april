#!/usr/bin/env bash

cmake --build build-wasm -j8 || exit 1
spider-cli compile build-wasm/april.wasm > io/aprilwasm.luau || exit 1

printf "\nreturn { imports = rt_import_map, exports = rt_export_map, module = module }\n" >> io/aprilwasm.luau
