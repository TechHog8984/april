# april

april is a VM in Luau plus a Java bytecode to Luau source code conversion tool.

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
april path/to/classfile/foo.class --output=out/foo.luau
```

## ACTUALLY DOING SOMETHING
To run an actual java file that uses the standard library packages, you first need to convert a runtime jar:
```bash
mkdir io/javaruntime
# see RUNTIME JAR
april --jar=$JAVA_HOME/jre/lib/rt.jar --output-folder=io/javaruntime
```
Then compile and convert your code:
```bash
cd io # for cli targets you need to be in this folder due to require semantics
mkdir bin && mkdir out
javac MyFile.java -d bin
april bin/MyFile.class --output=out/MyFile.luau
```
And finally run it with the runner:
```bash
# in io
lute run entry_cli --class-path=./javaruntime,./out MyClass
```

## RUNNING IN ROBLOX
To run in Roblox, first setup a rojo project. Below are instructions for creating a new rojo project, but you can use an existing once as long as ReplicatedStorage.april contains the needed april sources, ReplicatedStorage.skep contains converted rt.jar and ReplicatedStorage.target contains converted target application (note that you can simply change the paths in entry_roblox.luau to suit your needs as well, but moving things from ReplicatedStorage.april would require manual modifications to either april's generation code or each converted file).
```bash
# see https://github.com/sovereignSatellite/spider
APRIL_DIR/scripts/buildwasm.sh

rojo init java_app
cd java_app

# in default.project.json, replace
# "ReplicatedStorage": {
#   "Shared": {
#     "$path": "src/shared"
#   }
# },
# with
# "ReplicatedStorage": {
#   "$path": "src/shared"
# },

mkdir src/shared/april
cp APRIL_DIR/src/*.luau src/shared/april

mkdir src/shared/skep
# for rt.jar, see RUNTIME JAR
april --roblox-require --jar=rt.jar --output-folder=src/shared/skep

# NOTE that if you used proguard to shrink the runtime jar, your application should already have been converted by the above step making this unnecessary
mkdir src/shared/target
april --roblox-require path/to/target.class --output=src/shared/target/class.lua

cp APRIL_DIR/io/runner.luau src/shared/april
cp APRIL_DIR/io/runtimelayer.luau src/shared/april
cp APRIL_DIR/io/aprilwasm.luau src/shared/april

# edit the requires in april.luau and natives.luau to use ReplicatedStorage
# for example,
# local descriptor_parser = require("@april/descriptor")
# becomes
# local descriptor_parser = require(game:GetService("ReplicatedStorage"):FindFirstChild("april"):FindFirstChild("descriptor"))

# move entry_roblox.luau to your target script path
# NOTE that if you used proguard make sure to uncomment the "target" require in classpath_list at the top
cp APRIL_DIR/io/entry_roblox.luau src/server/runjavaprogram.server.luau
```

## RUNTIME JAR
Converting the rt.jar (from $JAVA_HOME/jre/lib/rt.jar) directly works but in certain runtimes such as Roblox it can be beneficial to strip down the jar a bit, so there is a somewhat-effective shrink.pro file you can use with proguard:
```bash
cd io
# NOTE: if you don't have proguard, you can download it from the github page https://github.com/Guardsquare/proguard/releases
# NOTE: edit shrink.pro and make sure to adjust the paths at the top to have both your input
#       program jar / compiled output folder AND the correct path to your rt.jar
java -jar proguard.jar @shrink.pro
```
Note that now the jar contains both the runtime and your target application.

## BUNDLING
The first step to bundling is to run the program with the cli entry while passing the --log-session flag. For example:
```bash
cd io
lute run ../src/luau/run/entries/cli.luau --class-path=./out,./skep tech/hog/a --log-session
```
This will create the file loggedsession.luau which entries/cli.luau will use when bundling.
The next step is to create and modify a copy of entries/cli.luau:
```bash
# in io
cp ../src/luau/run/entries/cli.luau tempentry.luau
# see the top of the copied file for more information
```
Then, run [darklua](https://darklua.com):
```bash
# in io
# note that this can take a while
darklua process -c darkluabundle.json tempentry.luau bundled.luau
#                                                    ^^ output file path
```
If all went well, the resulting file should be able to be ran in any luau environment.
