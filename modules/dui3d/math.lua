local Dui = Bridge.Dui3D

local M = {}
Dui.math = M

function M.dot(a, b)
    return a.x * b.x + a.y * b.y + a.z * b.z
end

function M.cross(a, b)
    return vector3(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x)
end

function M.length(v)
    return math.sqrt(v.x * v.x + v.y * v.y + v.z * v.z)
end

function M.normalize(v)
    local length = M.length(v)
    if length < 0.000001 then return v end
    return v / length
end

-- GTA euler rotation in degrees (rotation order 2) -> right, forward, up.
function M.axes(rot)
    local x, y, z = math.rad(rot.x), math.rad(rot.y), math.rad(rot.z)
    local cx, sx, cy, sy, cz, sz = math.cos(x), math.sin(x), math.cos(y), math.sin(y), math.cos(z), math.sin(z)
    local right = vector3(cz * cy - sz * sx * sy, sz * cy + cz * sx * sy, -cx * sy)
    local forward = vector3(-sz * cx, cz * cx, sx)
    local up = vector3(cz * sy + sz * sx * cy, sz * sy - cz * sx * cy, cx * cy)
    return right, forward, up
end

-- Local vector expressed in the basis (right, forward, up) -> world vector.
function M.fromBasis(v, right, forward, up)
    return right * v.x + forward * v.y + up * v.z
end

function M.nearlyEqual(a, b, epsilon)
    return math.abs(a.x - b.x) < epsilon and math.abs(a.y - b.y) < epsilon and math.abs(a.z - b.z) < epsilon
end
