-- MAHARLIKAHUB Standalone | optional raw-source bootstrap for a compatible, authorized Lua host.
-- In Roblox Studio, use studio.client.lua instead.
local BASE = "https://raw.githubusercontent.com/growagarden-script-lua/maharlikahub/refs/heads/main/"
local VERSION = "1.0.0"
local allowed = { ["main.lua"] = true, ["global_ui.lua"] = true, ["Library.lua"] = true, ["source.lua"] = true }
local cache, loading = {}, {}

local function loadModule(name)
    assert(allowed[name], "Unknown module: " .. tostring(name))
    if cache[name] ~= nil then return cache[name] end
    assert(not loading[name], "Circular dependency: " .. name)
    loading[name] = true
    local ok, result = pcall(function()
        local body = game:HttpGet(BASE .. name)
        assert(type(body) == "string" and #body > 0, "Empty response")
        assert(not body:match("^%s*<"), "Expected Lua, received HTML")
        local chunk, err = loadstring(body, "@" .. name)
        assert(chunk, err or "Compile failed")
        local value = chunk()
        assert(value ~= nil, "Module returned nil")
        return value
    end)
    loading[name] = nil
    if not ok then error("[MAHARLIKAHUB " .. VERSION .. "] " .. name .. ": " .. tostring(result), 2) end
    cache[name] = result
    return result
end

local ok, result = pcall(function()
    return loadModule("main.lua")(loadModule, VERSION)
end)
if not ok then
    warn("[MAHARLIKAHUB] Startup failed: " .. tostring(result))
    return nil
end
return result
