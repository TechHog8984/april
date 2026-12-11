#!/usr/bin/env bash

DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )

if [[ ! -d $DIR/out/tech/hog ]]; then
  mkdir -p $DIR/out/tech/hog
fi

for f in $DIR/bin/tech/hog/*; do
  name=$(basename "${f%.*}")
  echo $name
  $DIR/../build/april $f --output=$DIR/out/tech/hog/$name.luau || exit 1
done
