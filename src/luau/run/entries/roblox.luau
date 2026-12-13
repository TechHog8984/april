--!optimize 2

local april = require(game:GetService("ReplicatedStorage"):FindFirstChild("april"):FindFirstChild("april"))
local natives = require(game:GetService("ReplicatedStorage"):FindFirstChild("april"):FindFirstChild("natives"))
local runner = require(game:GetService("ReplicatedStorage"):FindFirstChild("april"):FindFirstChild("runner"))
local runtimelayer = require(game:GetService("ReplicatedStorage"):FindFirstChild("april"):FindFirstChild("runtimelayer"))

local main_class = "tech/hog/a"
local classpath_list = {
    assert(game:GetService("ReplicatedStorage"):FindFirstChild("skep")),
    -- assert(game:GetService("ReplicatedStorage"):FindFirstChild("target"))
}

local mainargs = {}

natives.setupWasm(require(game:GetService("ReplicatedStorage"):FindFirstChild("april"):FindFirstChild("aprilwasm")))
natives.isFile = runtimelayer.isFile
natives.isDir = runtimelayer.isDir
natives.fileExists = runtimelayer.fileExists
natives.readFile = runtimelayer.readFile
natives.writeFile = runtimelayer.writeFile
natives.mkDir = runtimelayer.mkDir
natives.setJavaHome("/javahome")
natives.setJavaLibraryPath("/media/Documents/cpp/april/io")

april.registerClassMap({})

local class_to_classpathitem_map = {}

local function pathToInstance(parent, path)
    local instance = parent
    for part in path:gmatch("([^/]+)/?") do
        instance = instance:FindFirstChild(part)
        if not instance then return nil end
    end

    return instance
end

function april.fetchClass(classname)
    for _, parent in classpath_list do
        local inst = pathToInstance(parent, classname)
        if inst then
            local class = require(inst)
            class_to_classpathitem_map[class] = parent.Name
            return class
        end
    end
    error("failed to find class from classpath: " .. classname)
end

runner.initialize(april, natives, runtimelayer, class_to_classpathitem_map)

runner.runMain(main_class, mainargs)

