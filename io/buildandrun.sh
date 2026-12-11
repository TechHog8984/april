#!/usr/bin/env bash

DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )

if [[ ! -d $DIR/bin ]]; then
  mkdir $DIR/bin
fi

javac $DIR/tech/hog/a.java -d $DIR/bin && java -cp $DIR/bin tech/hog/a
