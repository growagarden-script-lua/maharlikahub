-- Recommended Roblox Studio entry point. Place this LocalScript and all four
-- ModuleScripts in the same folder under StarterPlayerScripts.
local names = { ["main.lua"] = "main", ["global_ui.lua"] = "global_ui", ["Library.lua"] = "Library", ["source.lua"] = "source" }
local function loadModule(name)
    assert(names[name], "Unknown module: " .. tostring(name))
    local module = script.Parent:WaitForChild(names[name], 10)
    assert(module, "Missing module: " .. name)
    return require(module)
end
local ok, err = pcall(function() loadModule("main.lua")(loadModule, "1.2.0") end)
if not ok then warn("[MAHARLIKAHUB] Startup failed: " .. tostring(err)) end
