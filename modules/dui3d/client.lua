-- Bridge.Dui3D: 3D DUI panels for client scripts.
-- Usage (fxmanifest of the script that draws the panels):
--     client_scripts { "@BjornBridge/modules/dui3d/client.lua", "client/*.lua" }
--     dependency "BjornBridge"
-- This include creates the script's global `Bridge` (same as GetBridge()) and adds Bridge.Dui3D to it,
-- so the script must NOT shadow it with `local Bridge = exports["BjornBridge"]:GetBridge()`.
-- It runs inside the consumer resource: drawing has no export cost and every DUI is destroyed
-- when that resource stops. Page helper: nui://BjornBridge/modules/dui3d/web/bridgedui.js
-- Naming: PascalCase = public API, lowercase methods/fields = internal.

if Bridge and Bridge.Dui3D then return end

Bridge = Bridge or exports["BjornBridge"]:GetBridge()

Bridge.Dui3D = {
    Panels = {},
    Config = {
        MaxActive = 4,          -- managed panels kept awake at the same time (nearest first)
        PoolSize = 4,           -- DUIs kept parked for reuse instead of destroyed
        UpdateInterval = 250,   -- ms between manager distance checks
        ReleaseAfter = 30000,   -- ms a sleeping managed panel keeps its DUI before returning it to the pool
    },
}

local parts = { "math", "panel", "render", "input", "attach", "manager", "focus", "replace" }

for _, part in ipairs(parts) do
    local path = ("modules/dui3d/%s.lua"):format(part)
    local source = LoadResourceFile("BjornBridge", path)
    if not source then error(("Bridge.Dui3D: %s not found, is BjornBridge started?"):format(path), 0) end
    local chunk, err = load(source, ("@@BjornBridge/%s"):format(path), "t", _ENV)
    if not chunk then error(err, 0) end
    chunk()
end
