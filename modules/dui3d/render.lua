---@diagnostic disable: param-type-mismatch -- DrawMarker takes nil texture dict/name
-- Geometry (flat quad + paper roll) and drawing.

local Dui = Bridge.Dui3D

local Panel = Dui.Panel
local M = Dui.math
local dot, cross, normalize = M.dot, M.cross, M.normalize
local DRAW_POLY_3_COLOURS = 0x736D7AA1B750856B

local whiteTxd
local function white()
    if whiteTxd then return whiteTxd, "white" end
    local name = GetCurrentResourceName() .. "_dui3d_white"
    local tex = CreateRuntimeTexture(CreateRuntimeTxd(name), "white", 4, 4)
    for x = 0, 3 do
        for y = 0, 3 do SetRuntimeTexturePixel(tex, x, y, 255, 255, 255, 255) end
    end
    CommitRuntimeTexture(tex)
    whiteTxd = name
    return name, "white"
end

-------------------------------------------------------------------------
------------------------ Placement --------------------------------------
-------------------------------------------------------------------------

-- center: world point; right/up: panel axes (the page faces cross(right, up)); width/height in meters.
function Panel:SetFrame(center, right, up, width, height, zOffset)
    self.right = normalize(right)
    self.up = normalize(up - self.right * dot(up, self.right))
    self.normal = cross(self.right, self.up)
    self.center = center
    self.width, self.height = width or self.width or 1.0, height or self.height or 1.0
    self.zOffset = zOffset or self.zOffset or 0.0
    self.surface = center + self.normal * self.zOffset
    self:buildFlat()
    self.mesh, self.rollStrips = nil, nil
    if self.progress < 1.0 then self:buildRoll() end
end

-- position + GTA rotation (degrees); the page faces the rotation's forward vector.
function Panel:SetTransform(position, rotation, width, height, zOffset)
    local right, _, up = M.axes(rotation)
    self:SetFrame(position, -right, up, width, height, zOffset)
end

-- position + facing normal (+ optional up, default world Z).
function Panel:SetNormal(position, normal, up, width, height, zOffset)
    up = up or vector3(0.0, 0.0, 1.0)
    normal = normalize(normal)
    if math.abs(dot(normal, up)) > 0.999 then up = vector3(0.0, 1.0, 0.0) end
    self:SetFrame(position, cross(up, normal), up, width, height, zOffset)
end

---@param opts table { radius?, segments?, direction? "forward"|"backward", core?, angleStep? (degrees), shade?, smooth?, shadow? }
function Panel:SetRoll(opts)
    local r = self.roll
    self.roll = {
        radius = opts.radius or r.radius,
        segments = math.max(1, math.floor(opts.segments or r.segments)),
        direction = opts.direction or r.direction,
        core = opts.core or r.core,
        angleStep = opts.angleStep and math.rad(opts.angleStep) or r.angleStep,
        shade = opts.shade or r.shade,
        smooth = opts.smooth == nil and r.smooth or opts.smooth,
        shadow = opts.shadow or r.shadow,
    }
    if self.center and self.progress < 1.0 then self:buildRoll() end
end

-- 1.0 = flat/open, 0.0 = fully rolled.
function Panel:SetProgress(progress)
    progress = math.min(math.max(progress, 0.0), 1.0)
    if progress == self.progress and (progress >= 1.0 or self.mesh) then return end
    self.progress = progress
    self.mesh, self.rollStrips = nil, nil
    if progress < 1.0 and self.center then self:buildRoll() end
end

function Panel:SetColor(r, g, b, a)
    local c = self.color
    c[1], c[2], c[3], c[4] = math.floor(r), math.floor(g), math.floor(b), math.floor(a or 255)
end

-- Point on the flat surface from UV (s = 0..1 left->right, v = 0..1 top->bottom).
function Panel:SurfacePoint(s, v)
    return self.surface + self.right * ((s - 0.5) * self.width) + self.up * ((0.5 - v) * self.height)
end

function Panel:RollEdge(s, progress)
    local sign = self.roll.direction == "backward" and -1.0 or 1.0
    local radius = math.max(self.roll.radius * math.sqrt(math.max(1.0 - progress, 0.0)), 0.003)
    return self.surface + self.up * (sign * self.height * (progress - 0.5)) + self.right * ((s - 0.5) * self.width) + self.normal * (radius * 2.0)
end

-------------------------------------------------------------------------
------------------------ Mesh -------------------------------------------
-------------------------------------------------------------------------

function Panel:vertex(pos, s, v)
    return { pos.x, pos.y, pos.z, self.flipU and 1.0 - s or s, self.flipV and 1.0 - v or v, pos = pos }
end

function Panel:buildFlat()
    local hw, hh, c = self.right * (self.width / 2), self.up * (self.height / 2), self.surface
    self.flat = { self:vertex(c - hw + hh, 0.0, 0.0), self:vertex(c + hw + hh, 1.0, 0.0), self:vertex(c + hw - hh, 1.0, 1.0), self:vertex(c - hw - hh, 0.0, 1.0) }
end

function Panel:row(anchor, axis, arc, along, height, sign)
    local v = sign > 0 and 1.0 - arc / self.height or arc / self.height
    local base = anchor + axis * along + self.normal * height
    local hw = self.right * (self.width / 2)
    return { self:vertex(base - hw, 0.0, v), self:vertex(base + hw, 1.0, v) }
end

function Panel:shadeRows(rows, sign)
    local shade = self.roll.shade
    for i, row in ipairs(rows) do
        local prev, nextRow = rows[math.max(i - 1, 1)], rows[math.min(i + 1, #rows)]
        local t = (nextRow[1].pos + nextRow[2].pos) - (prev[1].pos + prev[2].pos)
        local facing = 1.0
        if M.length(t) > 0.000001 then facing = dot(normalize(cross(self.right, t)) * sign, self.normal) end
        row.front = shade + (1.0 - shade) * math.max(facing, 0.0)
        row.back = shade + (1.0 - shade) * math.max(-facing, 0.0)
    end
end

function Panel:buildRoll()
    local roll, length = self.roll, self.height
    local flat = length * self.progress
    local rest = length - flat
    local radius = math.max(roll.radius * math.sqrt(rest / length), 0.003)
    local core = radius * roll.core
    local turns = rest / (math.pi * (radius + core))
    local shrink = turns > 0 and (radius - core) / (2 * math.pi * turns) or 0.0
    local sign = roll.direction == "backward" and -1.0 or 1.0
    local axis = self.up * sign
    local anchor = self.surface - axis * (length / 2)
    local rows = { self:row(anchor, axis, 0.0, 0.0, 0.0, sign) }
    if flat > 0.0001 then rows[2] = self:row(anchor, axis, flat, flat, 0.0, sign) end

    local step, arc, theta = length / roll.segments, flat, 0.0
    while arc < length - 0.00001 do
        local r0 = math.max(radius - shrink * theta, core)
        local ds = math.min(length - arc, step, r0 * roll.angleStep)
        theta = theta + ds / math.max(radius - shrink * (theta + ds / (2.0 * r0)), core)
        arc = arc + ds
        local r = math.max(radius - shrink * theta, core)
        rows[#rows + 1] = self:row(anchor, axis, arc, flat + r * math.sin(theta), radius - r * math.cos(theta), sign)
    end

    self:shadeRows(rows, sign)
    self.mesh, self.flatRows, self.sign = rows, flat > 0.0001 and 2 or 1, sign
    self.edge = (rows[#rows][1].pos + rows[#rows][2].pos) / 2
    self.rollContact, self.rollAxis, self.rollRadius = anchor + axis * flat, axis, radius
    self.rollCenter = self.rollContact + self.normal * radius

    -- Geometry is immutable until the next build; only order/facing change with the camera.
    local strips = {}
    for i = self.flatRows, #rows - 1 do
        local lower, upper = rows[i], rows[i + 1]
        if sign < 0 then lower, upper = upper, lower end
        local tl, tr, br, bl = upper[1], upper[2], lower[2], lower[1]
        strips[#strips + 1] = {
            index = i, tl = tl, tr = tr, br = br, bl = bl, upper = upper, lower = lower,
            center = (rows[i][1].pos + rows[i][2].pos + rows[i + 1][1].pos + rows[i + 1][2].pos) / 4.0 - self.rollCenter,
            normal = cross(bl.pos - tl.pos, tr.pos - tl.pos),
        }
    end
    self.rollStrips, self.orderCam = strips, nil
end

-------------------------------------------------------------------------
------------------------ Draw -------------------------------------------
-------------------------------------------------------------------------

local function farFirst(a, b)
    if a.depth == b.depth then return a.index > b.index end
    return a.depth < b.depth
end

function Panel:tri(a, b, c, fa, fb, fc)
    local col = self.color
    if self.mesh then
        if not self.roll.smooth then
            local f = (fa + fb + fc) / 3.0
            fa, fb, fc = f, f, f
        end
        Citizen.InvokeNative(DRAW_POLY_3_COLOURS, a[1], a[2], a[3], b[1], b[2], b[3], c[1], c[2], c[3],
            col[1] * fa + 0.0, col[2] * fa + 0.0, col[3] * fa + 0.0, col[4], col[1] * fb + 0.0, col[2] * fb + 0.0, col[3] * fb + 0.0, col[4],
            col[1] * fc + 0.0, col[2] * fc + 0.0, col[3] * fc + 0.0, col[4], self.txd, self.tex,
            a[4] + 0.0, a[5] + 0.0, 1.0, b[4] + 0.0, b[5] + 0.0, 1.0, c[4] + 0.0, c[5] + 0.0, 1.0)
    else
        local f = (fa + fb + fc) / 3.0
        DrawTexturedPoly(a[1], a[2], a[3], b[1], b[2], b[3], c[1], c[2], c[3], math.floor(col[1] * f), math.floor(col[2] * f), math.floor(col[3] * f), col[4],
            self.txd, self.tex, a[4], a[5], 1.0, b[4], b[5], 1.0, c[4], c[5], 1.0)
    end
    self.polys = self.polys + 1
end

function Panel:backTri(a, b, c, fa, fb, fc)
    local col, back = self.color, self.backColor
    if not self.roll.smooth then
        local f = (fa + fb + fc) / 3.0
        fa, fb, fc = f, f, f
    end
    local txd, tex = white()
    local r, g, bl = back[1] * col[1] / 255, back[2] * col[2] / 255, back[3] * col[3] / 255
    Citizen.InvokeNative(DRAW_POLY_3_COLOURS, a[1], a[2], a[3], b[1], b[2], b[3], c[1], c[2], c[3],
        r * fa + 0.0, g * fa + 0.0, bl * fa + 0.0, col[4], r * fb + 0.0, g * fb + 0.0, bl * fb + 0.0, col[4], r * fc + 0.0, g * fc + 0.0, bl * fc + 0.0, col[4],
        txd, tex, 0.5, 0.5, 1.0, 0.5, 0.5, 1.0, 0.5, 0.5, 1.0)
    self.polys = self.polys + 1
end

function Panel:quad(tl, tr, br, bl, fu, fl, back)
    if back then
        -- Back winding stays opposite to the front, even when flipped.
        if self.flipWinding then
            self:backTri(tl, br, tr, fu, fl, fu)
            self:backTri(tl, bl, br, fu, fl, fl)
        else
            self:backTri(tl, tr, br, fu, fu, fl)
            self:backTri(tl, br, bl, fu, fl, fl)
        end
    elseif self.flipWinding then
        self:tri(tl, tr, br, fu, fu, fl)
        self:tri(tl, br, bl, fu, fl, fl)
    else
        self:tri(tl, br, tr, fu, fl, fu)
        self:tri(tl, bl, br, fu, fl, fl)
    end
end

local function shadowQuad(txd, tex, p1, p2, p3, p4, a12, a34)
    Citizen.InvokeNative(DRAW_POLY_3_COLOURS, p1.x, p1.y, p1.z, p2.x, p2.y, p2.z, p3.x, p3.y, p3.z, 0.0, 0.0, 0.0, a12, 0.0, 0.0, 0.0, a12, 0.0, 0.0, 0.0, a34, txd, tex, 0.5, 0.5, 1.0, 0.5, 0.5, 1.0, 0.5, 0.5, 1.0)
    Citizen.InvokeNative(DRAW_POLY_3_COLOURS, p1.x, p1.y, p1.z, p3.x, p3.y, p3.z, p4.x, p4.y, p4.z, 0.0, 0.0, 0.0, a12, 0.0, 0.0, 0.0, a34, 0.0, 0.0, 0.0, a34, txd, tex, 0.5, 0.5, 1.0, 0.5, 0.5, 1.0, 0.5, 0.5, 1.0)
end

function Panel:shadow()
    local strength = self.roll.shadow
    if not self.roll.smooth or strength <= 0.0 or not self.rollContact or self.rollRadius < 0.004 then return end
    local txd, tex = white()
    local r, axis = self.rollRadius, self.rollAxis
    local hw = self.right * (self.width / 2 + r * 0.25)
    local c = self.rollContact + self.normal * 0.0006
    local behind, ahead = c - axis * (r * 1.1), c + axis * (r * 1.6)
    local alpha = math.floor(255 * strength * self.color[1] / 255)
    shadowQuad(txd, tex, behind - hw, behind + hw, c + hw, c - hw, 0, alpha)
    shadowQuad(txd, tex, c - hw, c + hw, ahead + hw, ahead - hw, alpha, 0)
    self.polys = self.polys + 4
end

-- Call every frame. Returns how many polygons were drawn.
function Panel:Draw()
    self.polys = 0
    if self.attachment and not self:UpdateAttachment() then return 0 end
    if not self:IsAwake() or not self.center or self.state == "failed" then return 0 end

    if not self.mesh then
        local f = self.flat
        self:quad(f[1], f[2], f[3], f[4], 1.0, 1.0, false)
        return self.polys
    end

    local rows, cam = self.mesh, GetFinalRenderedCamCoord()
    self:shadow()

    -- The flat part is the base layer: drawing it after the curl could cover the raised paper.
    if self.flatRows == 2 then
        local lower, upper = rows[1], rows[2]
        if self.sign < 0 then lower, upper = upper, lower end
        self:quad(upper[1], upper[2], lower[2], lower[1], 1.0, 1.0, false)
    end

    local strips, oldCam = self.rollStrips, self.orderCam
    if not oldCam or oldCam.x ~= cam.x or oldCam.y ~= cam.y or oldCam.z ~= cam.z then
        local view = cam - self.rollCenter
        for i = 1, #strips do
            local strip = strips[i]
            local c, n, v = strip.center, strip.normal, strip.tl.pos
            strip.depth = c.x * view.x + c.y * view.y + c.z * view.z
            strip.back = n.x * (cam.x - v.x) + n.y * (cam.y - v.y) + n.z * (cam.z - v.z) < 0.0
        end
        table.sort(strips, farFirst)
        self.orderCam = cam
    end

    for i = 1, #strips do
        local strip = strips[i]
        local upper, lower, back = strip.upper, strip.lower, strip.back
        self:quad(strip.tl, strip.tr, strip.br, strip.bl, back and upper.back or upper.front, back and lower.back or lower.front, back)
    end
    return self.polys
end

local function marker(p, size, r, g, b, a)
    DrawMarker(28, p.x, p.y, p.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, size, size, size, r, g, b, a, false, false, 2, false, nil, nil, false)
end

function Panel:DebugDraw(hit)
    if not self.center then return end
    local rows = self.mesh
    if not rows then
        local f = self.flat
        for i = 1, 4 do
            local a, b = f[i], f[i % 4 + 1]
            DrawLine(a[1], a[2], a[3], b[1], b[2], b[3], 80, 200, 255, 255)
        end
        DrawLine(f[1][1], f[1][2], f[1][3], f[3][1], f[3][2], f[3][3], 80, 200, 255, 120)
    else
        for i, row in ipairs(rows) do
            local a, b = row[1].pos, row[2].pos
            DrawLine(a.x, a.y, a.z, b.x, b.y, b.z, 255, 180, 60, 255)
            if rows[i + 1] then
                local c, d = rows[i + 1][1].pos, rows[i + 1][2].pos
                DrawLine(a.x, a.y, a.z, c.x, c.y, c.z, 255, 180, 60, 200)
                DrawLine(b.x, b.y, b.z, d.x, d.y, d.z, 255, 180, 60, 200)
            end
        end
        if self.rollCenter then
            local c, top = self.rollCenter, self.rollCenter + self.normal * self.rollRadius
            marker(c, 0.008, 60, 160, 255, 230)
            DrawLine(c.x, c.y, c.z, top.x, top.y, top.z, 60, 160, 255, 255)
            DrawLine(self.rollContact.x, self.rollContact.y, self.rollContact.z, c.x, c.y, c.z, 255, 255, 255, 200)
        end
        if self.edge then marker(self.edge, 0.012, 255, 60, 60, 220) end
    end
    marker(self.surface - self.right * (self.width / 2) + self.up * (self.height / 2), 0.01, 80, 255, 120, 220)
    if hit then marker(hit.pos, 0.006, 255, 255, 255, 255) end
end
