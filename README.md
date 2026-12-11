# april

april is a Java bytecode to Lua source code conversion tool.

# NOTES
1. april is WORK IN PROGRESS and UNSTABLE!
2. april targets Java 8
3. april outputs [Luau](https://github.com/luau-lang/luau) with potential plans for supporting other dialects in the future 

# BUILDING
```bash
git clone https://github.com/TechHog8984/april.git
cd april
cmake -B build -S . && cmake --build build
```

# RUNNING
```bash
./build/april path/to/classfile/foo.class --output=out/foo.luau
```

## ACTUALLY DOING SOMETHING
To run an actual java file that uses the standard library packages, you first need to convert a runtime jar:
```bash
mkdir io/javaruntime
# make sure JAVA_HOME points to a jdk, or just provide the path to your jre
./build/april --jar=$JAVA_HOME/jre/lib/rt.jar --output-folder=io/javaruntime
```
Then compile and convert your code:
```bash
cd io # contains the runner (io/runner.luau & io/cli.luau). currently for cli targets (the only targets are cli: lune and lute) you need to be in this folder
mkdir bin && mkdir out
javac MyFile.java -D bin
../build/april out/MyFile.class --output=out/MyFile.luau
```
And finally run it with the runner:
```bash
# in io
lute run cli --class-path=./javaruntime,./out MyClass
```
