-- Rays, hit testing and mouse/keyboard forwarding.

local Dui = Bridge.Dui3D

local Panel = Dui.Panel
local M = Dui.math
local dot = M.dot

-- Hit on the flat panel (rolled panels are not interactive). Returns { t, pos, s, v } or nil.
function Panel:Raycast(origin, dir, maxDistance)
    if not self.center or self.mesh or not self:IsAwake() then return nil end
    local n = self.normal
    local denom = dot(dir, n)
    if denom > -0.0001 then return nil end -- parallel or looking at the back
    local t = dot(self.surface - origin, n) / denom
    if t < 0.0 or (maxDistance and t > maxDistance) then return nil end
    local pos = origin + dir * t
    local rel = pos - self.surface
    local x, y = dot(rel, self.right) / self.width, dot(rel, self.up) / self.height
    if math.abs(x) > 0.5 or math.abs(y) > 0.5 then return nil end
    local hit = self.hit or {}
    hit.t, hit.pos, hit.s, hit.v, hit.panel = t, pos, x + 0.5, 0.5 - y, self
    self.hit = hit
    return hit
end

-- Nearest hit among the given panels (default: every panel of this resource).
function Dui.Raycast(origin, dir, maxDistance, panels)
    local best
    for _, panel in pairs(panels or Dui.Panels) do
        local hit = panel:Raycast(origin, dir, maxDistance)
        if hit and (not best or hit.t < best.t) then best = { t = hit.t, pos = hit.pos, s = hit.s, v = hit.v, panel = panel } end
    end
    return best and best.panel, best
end

-- Ray through the screen center (where the camera looks).
function Dui.CameraRay()
    local _, forward = M.axes(GetFinalRenderedCamRot(2))
    return GetFinalRenderedCamCoord(), forward
end

-- Ray through a screen point (0..1). Defaults to the mouse cursor position.
function Dui.CursorRay(x, y)
    x = x or GetDisabledControlNormal(0, 239)
    y = y or GetDisabledControlNormal(0, 240)
    local right, forward, up = M.axes(GetFinalRenderedCamRot(2))
    local tanY = math.tan(math.rad(GetFinalRenderedCamFov()) / 2)
    local tanX = tanY * GetAspectRatio(false)
    local dir = forward + right * ((x * 2.0 - 1.0) * tanX) + up * ((1.0 - y * 2.0) * tanY)
    return GetFinalRenderedCamCoord(), M.normalize(dir)
end

-- UV -> page pixel (clamped to resolution - 1). Only sends when it moved at least mouseStep pixels.
function Panel:Pointer(s, v)
    if not self:IsAwake() then return end
    local x = math.min(math.max(math.floor(s * self.resW), 0), self.resW - 1)
    local y = math.min(math.max(math.floor(v * self.resH), 0), self.resH - 1)
    if self.mouseX and math.abs(x - self.mouseX) < self.mouseStep and math.abs(y - self.mouseY) < self.mouseStep then return self.mouseX, self.mouseY end
    self.mouseX, self.mouseY = x, y
    SendDuiMouseMove(self.dui, x, y)
    return x, y
end

---@param button "left"|"middle"|"right"
function Panel:MouseDown(button)
    if not self:IsAwake() or self.pressed[button] then return end
    self.pressed[button] = true
    SendDuiMouseDown(self.dui, button)
end

function Panel:MouseUp(button)
    if not self:IsAwake() or not self.pressed[button] then return end
    self.pressed[button] = nil
    SendDuiMouseUp(self.dui, button)
end

function Panel:Wheel(deltaY)
    if self:IsAwake() then SendDuiMouseWheel(self.dui, deltaY, 0) end
end

-- DUI has no real keyboard: keys go as messages and bridgedui.js turns them into keydown/keyup events.
function Panel:Key(name, down)
    self.keys = self.keys or {}
    if (self.keys[name] or false) == down then return end
    self.keys[name] = down or nil
    self:Send({ action = "dui3d:key", key = name, down = down })
end

-- Pointer left the panel: release buttons/keys so nothing stays stuck.
function Panel:Leave()
    if not self.dui then return end
    for button in pairs(self.pressed) do SendDuiMouseUp(self.dui, button) end
    for name in pairs(self.keys or {}) do self:Send({ action = "dui3d:key", key = name, down = false }) end
    local wasInside = self.mouseX ~= nil
    self.pressed, self.keys, self.mouseX, self.mouseY = {}, {}, nil, nil
    if wasInside then
        SendDuiMouseMove(self.dui, -1, -1)
        self:Send({ action = "dui3d:leave" })
    end
end
