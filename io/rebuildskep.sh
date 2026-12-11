#!/usr/bin/env bash

DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )

if [[ ! -d $DIR/skep ]]; then
  mkdir $DIR/skep
else
  rm -r $DIR/skep/*
fi

$DIR/../build/april --jar=$JAVA_HOME/jre/lib/rt.jar --output-folder=$DIR/skep
