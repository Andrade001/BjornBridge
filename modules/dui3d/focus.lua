---@diagnostic disable: param-type-mismatch -- DrawMarker takes nil texture dict/name
-- Focus mode: the player interacts with one panel; game controls are blocked meanwhile.

local Dui = Bridge.Dui3D

local focus

local MOUSE = { left = 24, right = 25 }           -- INPUT_ATTACK / INPUT_AIM
local WHEEL_UP, WHEEL_DOWN = 241, 242             -- INPUT_CURSOR_SCROLL_UP / DOWN
local DEFAULT_EXIT = { 200, 177 }                 -- ESC / Backspace
local PUSH_TO_TALK = 249

---@param opts table? { cursor? (true = mouse cursor, false = screen center), maxDistance? (5.0), keys? { [name] = control }, exitControls?, wheelDelta? (120), drawCursor?, onExit? }
function Dui.Focus(panel, opts)
    if focus then Dui.Unfocus() end
    opts = opts or {}
    local state = {
        panel = panel, opts = opts, cursor = opts.cursor ~= false, maxDistance = opts.maxDistance or 5.0,
        keys = opts.keys or {}, exits = opts.exitControls or DEFAULT_EXIT, wheel = opts.wheelDelta or 120,
    }
    focus = state

    CreateThread(function()
        while focus == state do
            DisableAllControlActions(0)
            EnableControlAction(0, PUSH_TO_TALK, true)
            if state.cursor then SetMouseCursorActiveThisFrame() end

            local origin, dir
            if state.cursor then origin, dir = Dui.CursorRay() else origin, dir = Dui.CameraRay() end
            local hit = panel:Raycast(origin, dir, state.maxDistance)

            if hit then
                panel:Pointer(hit.s, hit.v)
                for button, control in pairs(MOUSE) do
                    if IsDisabledControlJustPressed(0, control) then panel:MouseDown(button) end
                    if IsDisabledControlJustReleased(0, control) then panel:MouseUp(button) end
                end
                if IsDisabledControlJustPressed(0, WHEEL_UP) then panel:Wheel(state.wheel) end
                if IsDisabledControlJustPressed(0, WHEEL_DOWN) then panel:Wheel(-state.wheel) end
                if opts.drawCursor and not state.cursor then
                    DrawMarker(28, hit.pos.x, hit.pos.y, hit.pos.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.006, 0.006, 0.006, 255, 255, 255, 255, false, false, 2, false, nil, nil, false)
                end
            else
                panel:Leave()
            end

            for name, control in pairs(state.keys) do
                if IsDisabledControlJustPressed(0, control) then panel:Key(name, true) end
                if IsDisabledControlJustReleased(0, control) then panel:Key(name, false) end
            end

            for _, control in ipairs(state.exits) do
                if IsDisabledControlJustPressed(0, control) then Dui.Unfocus() break end
            end
            Wait(0)
        end
    end)
end

function Dui.Unfocus()
    local state = focus
    if not state then return end
    focus = nil
    state.panel:Leave()
    if state.opts.onExit then state.opts.onExit(state.panel) end
end

function Dui.Focused()
    return focus and focus.panel
end
