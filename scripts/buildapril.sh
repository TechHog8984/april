#!/usr/bin/env bash

if ! command -v cmake >/dev/null 2>&1; then
  echo "error: no cmake found"
  exit 1
fi

DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )

cd $DIR/..

if [[ ! -d build ]]; then
  cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -G Ninja || exit 1
fi

cmake --build build -j8 || exit 1
