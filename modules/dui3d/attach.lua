-- Keeps a panel glued to an entity or one of its bones.

local Dui = Bridge.Dui3D

local Panel = Dui.Panel
local M = Dui.math
local EPSILON = 0.0005

---@param opts table { bone? (name or ped bone id), offset? vector3, rotation? vector3 (degrees, local), width?, height?, zOffset? }
function Panel:Attach(entity, opts)
    opts = opts or {}
    self.attachment = {
        entity = entity, bone = opts.bone,
        offset = opts.offset or vector3(0.0, 0.0, 0.0), rotation = opts.rotation or vector3(0.0, 0.0, 0.0),
        width = opts.width, height = opts.height, zOffset = opts.zOffset,
    }
    self.attachment.localRight, self.attachment.localForward, self.attachment.localUp = M.axes(self.attachment.rotation)
    self:UpdateAttachment()
end

function Panel:Detach()
    self.attachment = nil
end

local function boneIndex(entity, bone)
    if type(bone) == "string" then return GetEntityBoneIndexByName(entity, bone) end
    if IsEntityAPed(entity) then return GetPedBoneIndex(entity, bone) end
    return bone
end

-- Returns false when the entity is gone (the panel is then detached and not drawn).
function Panel:UpdateAttachment()
    local a = self.attachment
    if not DoesEntityExist(a.entity) then
        self.attachment = nil
        return false
    end

    local origin, right, forward, up
    if a.bone then
        local index = boneIndex(a.entity, a.bone)
        if index == -1 then return false end
        origin = GetWorldPositionOfEntityBone(a.entity, index)
        right, forward, up = M.axes(GetEntityBoneRotation(a.entity, index))
    else
        right, forward, up, origin = GetEntityMatrix(a.entity)
    end

    local center = origin + M.fromBasis(a.offset, right, forward, up)
    local panelRight = M.fromBasis(a.localRight, right, forward, up)
    local panelUp = M.fromBasis(a.localUp, right, forward, up)

    -- Only rebuild the mesh when something actually moved.
    if a.center and M.nearlyEqual(a.center, center, EPSILON) and M.nearlyEqual(a.right, panelRight, EPSILON) and M.nearlyEqual(a.up, panelUp, EPSILON) then
        return true
    end
    a.center, a.right, a.up = center, panelRight, panelUp
    -- The page faces the local forward: right is mirrored (see setTransform).
    self:SetFrame(center, -panelRight, panelUp, a.width, a.height, a.zOffset)
    return true
end
