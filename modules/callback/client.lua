Bridge.Callback = Bridge.Callback or {}

local handlers = {}
local pending = {}
local defaultTimeout = 60000

local function generateRequestId()
    local requestId
    repeat
        requestId = string.format("c:%s:%d", GetGameTimer(), math.random(100000, 999999))
    until not pending[requestId]
    return requestId
end

function Bridge.Callback.RegisterClient(name, fn)
    handlers[name] = fn
end

RegisterNetEvent("BjornBridge:callbackClient", function(requestId, name, ...)
    local handler = handlers[name]
    local ok, err = true, nil
    if handler then ok, err = pcall(handler, requestId, ...) end

    if not handler or not ok then
        if not ok then Bridge.Log("error", Lang.callbackError, tostring(name), tostring(err)) end
        TriggerServerEvent("BjornBridge:callbackClientResult", requestId, nil)
    end
end)

-- timeoutMs: nil uses 60s, 0 or less waits forever.
function Bridge.Callback.AwaitServer(name, timeoutMs, ...)
    local requestId = generateRequestId()
    local p = promise.new()
    pending[requestId] = p
    timeoutMs = timeoutMs or defaultTimeout

    TriggerServerEvent("BjornBridge:callbackServer", requestId, name, ...)

    if timeoutMs > 0 then
        SetTimeout(timeoutMs, function()
            if pending[requestId] then
                pending[requestId] = nil
                p:resolve(nil)
            end
        end)
    end

    return Citizen.Await(p)
end

RegisterNetEvent("BjornBridge:callbackServerResult", function(requestId, ...)
    local p = pending[requestId]
    if p then
        pending[requestId] = nil
        p:resolve(...)
    end
end)

AddEventHandler("onResourceStop", function(res)
    if res ~= GetCurrentResourceName() then return end
    for requestId, p in pairs(pending) do
        pending[requestId] = nil
        p:resolve(nil)
    end
end)
