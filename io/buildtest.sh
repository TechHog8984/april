#!/usr/bin/env bash

DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )

if [[ ! -d $DIR/testbin ]]; then
  mkdir $DIR/testbin
else
  rm $DIR/testbin/*
fi

javac $DIR/test.java -d $DIR/testbin && $DIR/../build/april $DIR/testbin/test.class --output=$DIR/testbin/test.luau \
  && $DIR/../build/april $DIR/testbin/test\$BasicType.class --output=$DIR/testbin/test\$BasicType.luau \
  && $DIR/../build/april $DIR/testbin/test\$Name.class --output=$DIR/testbin/test\$Name.luau
