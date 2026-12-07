-- Panel lifecycle and the DUI pool.

local Dui = Bridge.Dui3D

local Panel = {}
Panel.__index = Panel
Dui.Panel = Panel

local resource = GetCurrentResourceName()
local pool = {}         -- parked DUIs: { dui, txd, tex, width, height }
local duiCounter, panelCounter = 0, 0

-- Runtime txds are never freed by the game, so DUIs (and their textures) are reused instead of recreated.
local function acquire(width, height, url)
    for i = #pool, 1, -1 do
        local entry = pool[i]
        if entry.width == width and entry.height == height then
            table.remove(pool, i)
            SetDuiUrl(entry.dui, url)
            return entry
        end
    end
    duiCounter = duiCounter + 1
    local name = ("%s_dui3d_%d"):format(resource, duiCounter)
    local entry = { width = width, height = height, txd = name .. "_txd", tex = name .. "_tex" }
    entry.dui = CreateDui(url, width, height)
    CreateRuntimeTextureFromDuiHandle(CreateRuntimeTxd(entry.txd), entry.tex, GetDuiHandle(entry.dui))
    return entry
end

local function release(entry)
    if #pool < Dui.Config.PoolSize then
        SetDuiUrl(entry.dui, "about:blank")
        pool[#pool + 1] = entry
    else
        DestroyDui(entry.dui)
    end
end

Dui.PoolCount = function() return #pool end

---@param opts table { url, resolution = { width, height }, name?, size = { width, height }?, lazy?, timeout?, mouseStep?, flipU?, flipV?, flipWinding?, backColor? }
function Dui.Create(opts)
    assert(type(opts) == "table" and opts.url, "Bridge.Dui3D.Create: url is required")
    local res = opts.resolution or {}
    local resW, resH = math.floor(res.width or res[1] or 1280), math.floor(res.height or res[2] or 720)
    panelCounter = panelCounter + 1

    local panel = setmetatable({
        name = ("%s_%d"):format(opts.name or "panel", panelCounter),
        url = opts.url, resW = resW, resH = resH,
        timeout = opts.timeout or 5000, mouseStep = opts.mouseStep or 1,
        flipU = opts.flipU == true, flipV = opts.flipV ~= false, flipWinding = opts.flipWinding == true,
        color = { 255, 255, 255, 255 }, backColor = opts.backColor or { 226, 220, 204 },
        progress = 1.0, pressed = {}, polys = 0, state = "idle", sleeping = false,
        roll = { radius = 0.035, segments = 16, direction = "forward", core = 0.25, angleStep = math.rad(18.0), shade = 0.55, smooth = true, shadow = 0.0 },
    }, Panel)
    if opts.size then panel.width, panel.height = opts.size.width or opts.size[1], opts.size.height or opts.size[2] end

    Dui.Panels[panel.name] = panel
    if not opts.lazy then panel:Wake() end
    return panel
end

-- "idle" (no DUI yet) | "loading" | "ready" | "failed" | "sleeping" | "destroyed"
function Panel:Status()
    if self.state == "loading" then
        if IsDuiAvailable(self.dui) then
            self.state = "ready"
        elseif GetGameTimer() - self.loadStart > self.timeout then
            self.state = "failed"
        end
    end
    return self.state
end

function Panel:IsAwake()
    return self.dui ~= nil and not self.sleeping and self.state ~= "destroyed"
end

function Panel:Wake()
    if self.state == "destroyed" or self:IsAwake() then return end
    if self.handle then
        SetDuiUrl(self.dui, self.url)
    else
        self.handle = acquire(self.resW, self.resH, self.url)
        self.dui, self.txd, self.tex = self.handle.dui, self.handle.txd, self.handle.tex
    end
    self.sleeping, self.state, self.loadStart = false, "loading", GetGameTimer()
end

-- Keeps the DUI but unloads the page (cheap to wake again).
function Panel:Sleep()
    if not self.dui or self.sleeping then return end
    self:Leave()
    SetDuiUrl(self.dui, "about:blank")
    self.sleeping, self.state, self.sleptAt = true, "sleeping", GetGameTimer()
end

-- Returns the DUI to the pool; the next wake() takes one again.
function Panel:Release()
    if not self.handle then return end
    self:Leave()
    release(self.handle)
    self.handle, self.dui, self.txd, self.tex = nil, nil, nil, nil
    self.sleeping = false
    if self.state ~= "destroyed" then self.state = "idle" end
end

function Panel:Destroy()
    if self.state == "destroyed" then return end
    if Dui.Unmanage then Dui.Unmanage(self) end
    if Dui.Focused and Dui.Focused() == self then Dui.Unfocus() end
    if self.replaced then RemoveReplaceTexture(self.replaced[1], self.replaced[2]) self.replaced = nil end
    self:Release()
    self.state = "destroyed"
    Dui.Panels[self.name] = nil
end

function Panel:SetUrl(url)
    self.url = url
    if self:IsAwake() then
        SetDuiUrl(self.dui, url)
        self.state, self.loadStart = "loading", GetGameTimer()
    end
end

function Panel:Send(data)
    if self:IsAwake() then SendDuiMessage(self.dui, json.encode(data)) end
end

AddEventHandler("onResourceStop", function(name)
    if name ~= resource then return end
    for _, panel in pairs(Dui.Panels) do panel:Destroy() end
    for _, entry in ipairs(pool) do DestroyDui(entry.dui) end
    pool = {}
end)
