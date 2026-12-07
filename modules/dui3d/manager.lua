-- Optional automatic loop: wakes the nearest panels, sleeps far ones and draws what is in view.

local Dui = Bridge.Dui3D

local M = Dui.math
local managed = {}
local running = false

-- Pure helper: panels to keep awake, nearest first, within their wakeDistance, at most `max`.
function Dui.SelectActive(entries, camPos, max)
    local candidates = {}
    for panel, opts in pairs(entries) do
        if panel.center then
            local distance = M.length(panel.center - camPos)
            if distance <= opts.wakeDistance then candidates[#candidates + 1] = { panel = panel, distance = distance } end
        end
    end
    table.sort(candidates, function(a, b) return a.distance < b.distance end)
    local active = {}
    for i = 1, math.min(max, #candidates) do active[candidates[i].panel] = candidates[i].distance end
    return active
end

local function step(now, nextCheck, active)
    local camPos = GetFinalRenderedCamCoord()
    if now >= nextCheck then
        for panel in pairs(managed) do
            if panel.attachment then panel:UpdateAttachment() end
        end
        active = Dui.SelectActive(managed, camPos, Dui.Config.MaxActive)
        for panel in pairs(managed) do
            if active[panel] then
                panel:Wake()
            else
                panel:Sleep()
                if panel.sleptAt and now - panel.sleptAt > Dui.Config.ReleaseAfter then panel:Release() end
            end
        end
        nextCheck = now + Dui.Config.UpdateInterval
    end

    local _, forward = M.axes(GetFinalRenderedCamRot(2))
    local drawn = 0
    for panel in pairs(active) do
        local opts = managed[panel]
        if opts and panel.center then
            local toPanel = panel.center - camPos
            local distance = M.length(toPanel)
            local radius = math.max(panel.width or 1.0, panel.height or 1.0)
            -- Behind-the-camera check with the panel size as margin.
            if distance <= opts.drawDistance and (distance < radius or M.dot(toPanel, forward) > -radius) then
                panel:Draw()
                if opts.debug then panel:DebugDraw(panel.hit) end
                drawn = drawn + 1
            end
        end
    end
    return nextCheck, active, drawn
end

local function loop()
    local nextCheck, active = 0, {}
    while next(managed) do
        nextCheck, active = step(GetGameTimer(), nextCheck, active)
        -- Every frame while a panel is awake nearby; idle polling otherwise.
        Wait(next(active) and 0 or Dui.Config.UpdateInterval)
    end
    running = false
end

---@param opts table? { drawDistance? (10.0), wakeDistance? (drawDistance + 5), debug? }
function Dui.Manage(panel, opts)
    opts = opts or {}
    local drawDistance = opts.drawDistance or 10.0
    managed[panel] = { drawDistance = drawDistance, wakeDistance = opts.wakeDistance or drawDistance + 5.0, debug = opts.debug }
    if not running then
        running = true -- set before the thread starts so two manage() calls in one tick share it
        CreateThread(loop)
    end
end

function Dui.Unmanage(panel)
    managed[panel] = nil
end

Dui._managerStep = step -- exposed for tests
