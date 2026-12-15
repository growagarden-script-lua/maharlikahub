-- Loads only the independent MAHARLIKAHUB visual preview.
local BASE="https://raw.githubusercontent.com/growagarden-script-lua/maharlikahub/refs/heads/main/"
local function getModule(filename)
    local ok,source=pcall(function() return game:HttpGet(BASE..filename) end)
    assert(ok and type(source)=="string","[MAHARLIKAHUB UI] Download failed: "..filename)
    local chunk,err=loadstring(source,"@"..filename)
    assert(chunk,"[MAHARLIKAHUB UI] Compile failed: "..filename..": "..tostring(err))
    local run,result=pcall(chunk)
    assert(run,"[MAHARLIKAHUB UI] Module failed: "..filename..": "..tostring(result))
    return result
end
local schema=getModule("ui_schema.lua")
local build=getModule("ui_preview.lua")
local library=getModule("Library.lua")
assert(type(build)=="function" and type(library)=="table" and type(schema)=="table","Invalid UI module")
return build(library,schema)
