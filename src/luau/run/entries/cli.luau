--!optimize 2

local april = require("@april/april")
local natives = require("@april/natives")
local runner = require("@run/runner")
local runtimelayer = require("@run/runtimelayer")
local argv = runtimelayer.getProcessArgs(...)

local argc = #argv
if argc < 2 then
    runtimelayer.panic("Usage: " .. argv[1] .. " [options] MAINCLASS\n\noptions:\n  --class-path=COMMA_SEPARATED_DIRECTORY_LIST\n  --log-fetched  - log fetched classes to classfetchlog.txt\n  --wasm  - setup wasm\n")
end

local main_class
local classpath_list = { }

local function fixForRequire(path)
    -- local result = runtimelayer.runProcess("pwd", {})
    -- assert(result.ok, "pwd failed: " .. result.stderr or "")

    -- local wd = result.stdout:match("(.+)\n$")

    -- result = runtimelayer.runProcess("realpath", { path })
    local result = runtimelayer.runProcess("realpath", { path })
    assert(result.ok, "realpath failed: " .. result.stderr or "")

    local realpath = result.stdout:match("(.+)\n$")
    local _, relative = realpath:match("^(.+)/april/(.+)")

    if not relative then
        error("only relative paths work for class paths currently")
    end

    return "@root/" .. relative
end

local mainargs = {}
local log_fetched = false
local setup_wasm = false

do
    local pass_args_i
    local main_class_i
    local i = 2
    while i <= argc do
        local arg = argv[i]
        local classpath = arg:match("^%-%-class%-path=(.+)")
        if classpath then
            for a in classpath:gmatch("([^,]+),?") do
                classpath_list[#classpath_list + 1] = fixForRequire(a)
            end

            i += 1
            continue
        elseif arg == "--" then
            pass_args_i = i
            break
        elseif arg == "--log-fetched" then
            log_fetched = true

            i += 1
            continue
        elseif arg == "--wasm" then
            setup_wasm = true

            i += 1
            continue
        end

        if main_class_i then
            runtimelayer.panic("Invalid argument " .. arg .. ". Run with no arguments for usage\n")
        end

        main_class_i = i

        i += 1
    end

    if not main_class_i then
        runtimelayer.panic("You must provide main class. Run with no arguments for usage\n")
    end
    main_class = argv[main_class_i]

    if pass_args_i then
        for j = pass_args_i, argc do
            mainargs[j] = argv[j]
        end
    end
end

natives.runProcess = runtimelayer.runProcess
natives.isFile = runtimelayer.isFile
natives.isDir = runtimelayer.isDir
natives.fileExists = runtimelayer.fileExists
natives.readFile = runtimelayer.readFile
natives.writeFile = runtimelayer.writeFile
natives.mkDir = runtimelayer.mkDir
natives.setJavaHome((assert(runtimelayer.env.JAVA_HOME, "no JAVA_HOME environment variable")))
natives.setJavaLibraryPath("/media/Documents/cpp/april/io")

if setup_wasm then
    natives.setupWasm(require("./aprilwasm"))
end

april.registerClassMap({})

local class_to_classpathitem_map = {}
local fetch_log = {}
local fetch_log_count = 1

function april.fetchClass(classname)
    if log_fetched then
        fetch_log[classname] = true
        fetch_log_count += 1
    end

    for _, dir in classpath_list do
        local path = dir .. '/' .. classname
        local success, result = pcall(require, path)
        if success then
            local class = result
            class_to_classpathitem_map[class] = dir
            return class
        end
    end

    error("failed to find class from classpath: " .. classname)
end

runner.initialize(april, natives, runtimelayer, class_to_classpathitem_map)

runner.runMain(main_class, mainargs, if log_fetched then function()
    local t = table.create(fetch_log_count)
    for name in fetch_log do
        table.insert(t, name)
    end
    runtimelayer.writeFile("classfetchlog.txt", table.concat(t, '\n'))
end else nil)
