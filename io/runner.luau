--!optimize 2

local april = require("@april/april")
local natives = require("@april/natives")
local runtimelayer = require("./runtimelayer")

local runner = {}

function runner.initialize(classpath_list)
    natives.registerDefault()
    natives.registerMethods("tech/hog/a", {
        ["nativeTest-()D"] = function(...)
            return april.newDouble(math.random())
        end,
        ["nativeTest2-()J"] = function(...)
            return april.newLong(math.random() * 10)
        end,
    })

    local class_to_classpathitem_map = {}

    function april.fetchClass(classname)
        for _, dir in classpath_list do
            local path = dir .. '/' .. classname
            if runtimelayer.isFile(path .. ".luau") then
                local class = require(path)
                class_to_classpathitem_map[class] = dir
                return class
            end
        end
        error("failed to find class from classpath: " .. classname)
    end

    -- TODO: thread initialization first
    do
        local class = april.loadClassByName("java/lang/System")
        local method = class.methods["initializeSystemClass-()V"]
        method.func()
    end

    do
        local classloader
        pcall(function()
            classloader = april.getClass("AprilClassLoader")
        end)

        if classloader then
            local classloaderobj = april.newObject(classloader)
            april.getClass("java/lang/ClassLoader").methods["<init>-()V"].func(april.newReference(classloaderobj))

            -- local map = { ["./out"] = classloaderobj, ["./outjar"] = classloaderobj }
            -- function april.getClassLoader(class)
            --     return map[class_to_classpathitem_map[class]]
            -- end
            function april.getClassLoader(class)
                local path = class_to_classpathitem_map[class]
                if path and path:match("%.?/?skep") then
                    return nil
                end
                return classloaderobj
            end
        else
            print("WARNING: no AprilClassLoader")
        end
    end
end

function runner.runMain(main_class, args)
    local class = april.loadClassByName(main_class)
    local method = class.methods["main-([Ljava/lang/String;)V"]
    coroutine.wrap(function()
        local arg_count = #args
        local args = april.newArray("[C", arg_count)
        for i = 1, arg_count do
            args.list[i] = april.newString(args[i])
        end

        method.func( april.newReference(args) )
        april.checkException()
    end)()
end

return runner
