--!optimize 2

local runner = {}

function runner.initialize(april, natives, runtimelayer, class_to_classpathitem_map)
    runner.april = april
    runner.natives = natives
    runner.runtimelayer = runtimelayer

    natives.registerDefault()
    natives.registerMethods("tech/hog/a", {
        ["nativeTest-()D"] = function(...)
            return april.newDouble(math.random())
        end,
        ["nativeTest2-()J"] = function(...)
            return april.newLong(math.random() * 10)
        end,
    })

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

            function april.getClassLoader(class)
                local path = class_to_classpathitem_map[class]
                -- TODO: better check for rt.jar / jdk classes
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

function runner.runMain(main_class, args, finished)
    local april = runner.april

    local class = april.loadClassByName(main_class)
    local method = class.methods["main-([Ljava/lang/String;)V"]
    coroutine.wrap(function()
        local arg_count = #args
        local args = april.newArray("[C", arg_count)
        for i = 1, arg_count do
            args.list[i] = april.newString(args[i])
        end

        xpcall(method.func, print, april.newReference(args))
        xpcall(april.checkException, print)

        if finished then finished() end
    end)()
end

return runner
