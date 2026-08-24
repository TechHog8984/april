#!/usr/bin/env bash

javac test.java && ../build/april test.class --output=test.luau \
  && ../build/april test\$BasicType.class --output=test\$BasicType.luau \
  && ../build/april test\$Name.class --output=test\$Name.luau
