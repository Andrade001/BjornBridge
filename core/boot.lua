-- Loaded last on each side: checks that the adapter defined every function scripts rely on.

local contract = Bridge.IsServer and {
    "Notify", "GetPlayerId", "GetSource", "GetUsers", "GetIdentity", "CheckPermission",
    "CheckItem", "RemoveItem", "GiveItem", "GetInventory", "GetInventoryWeight", "GetInventoryMaxWeight",
    "GetItemWeight", "GetItemName", "GetItemIndex", "RemoveMoney", "GiveMoney", "Revive", "SetHealth",
    "Prompt", "Request", "Prepare", "Query", "Execute",
    "CanCarryItem", "GetItemBySlot", "SetItemMetadata", "GetItemData", "RegisterUsableItem", "GetMoney", "CanAfford",
} or {
    "Notify", "SetHealth", "AddInstructionKey", "RemoveInstructionKey", "ClearInstructionKeys", "GetItemImage",
}

if Bridge.IsServer then Bridge.Items.ApplyFallbacks() end

local safeReturns = { CheckItem = 0, GetMoney = 0, GetInventoryWeight = 0, GetInventoryMaxWeight = 0, GetItemWeight = 0 }
local tableReturns = { GetUsers = true, GetInventory = true }
local echoReturns = { GetItemName = true, GetItemIndex = true }

local function unavailable(name)
    local warned = false
    return function(...)
        if not warned then
            warned = true
            Bridge.Log("error", Lang.functionUnavailable, name)
        end
        if tableReturns[name] then return {} end
        if echoReturns[name] then return (...) end
        if safeReturns[name] then return safeReturns[name] end
        return false
    end
end

local missing = {}
for _, name in ipairs(contract) do
    if type(Bridge.Functions[name]) ~= "function" then
        missing[#missing + 1] = name
        Bridge.Functions[name] = unavailable(name)
    end
end

if Bridge.State ~= "failed" and #missing > 0 then
    Bridge.Fail(Lang.missingFunctions, Bridge.Adapter, table.concat(missing, ", "))
end

if Bridge.State == "failed" then
    Bridge.Log("error", Lang.bridgeFailed)
else
    Bridge.State = "ready"
end

-- Notify: accepts success/error/warning/info (and the old sucesso/negado/aviso); duration is optional (ms).
local frameworkNotify = Bridge.Functions.Notify

if Bridge.IsServer then
    Bridge.Functions.Notify = function(type, message, source, duration)
        if not source then return Bridge.Log("warn", Lang.notifyNoSource) end
        if Bridge.Notifier ~= "default" then
            return TriggerClientEvent("BjornBridge:notify", source, type, message, duration)
        end
        return frameworkNotify(Bridge.LegacyNotifyType(type), message, source)
    end
else
    Bridge.Functions.Notify = function(type, message, duration)
        if Bridge.Notifier ~= "default" then return Bridge.ShowNotify(type, message, duration) end
        return frameworkNotify(Bridge.LegacyNotifyType(type), message)
    end
end

if Bridge.IsServer then

    local status = Bridge.State == "ready" and "^2✔^0" or "^1✘^0"
    Bridge.Log("info", Lang.bootSummary, Bridge.Version, Bridge.Framework .. " " .. status, Bridge.Inventory, Bridge.Language, Bridge.Notifier, Bridge.DB.Driver() or "-")
end

TriggerEvent("BjornBridge:ready", Bridge.State)
