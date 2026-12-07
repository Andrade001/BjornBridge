---@diagnostic disable: duplicate-set-field

if Bridge.Adapter ~= "qbox" then return end

local notifyColors = {
    sucesso = "success",
    aviso = "warning",
    negado = "error"
}

function Bridge.Functions.Notify(type, message, source)
    local notifyType = notifyColors[type]
    exports["qbx_core"]:Notify(source, message, notifyType, 5000)
end

local function getPlayer(source)
    return exports["qbx_core"]:GetPlayer(source)
end

function Bridge.Functions.GetPlayerId(source)
    local xPlayer = getPlayer(source)
	return xPlayer and xPlayer.PlayerData.citizenid or nil
end

function Bridge.Functions.GetSource(user_id)
    return exports["qbx_core"]:GetSource(user_id)
end

function Bridge.Functions.GetUsers()
    return exports["qbx_core"]:GetPlayersData()
end

function Bridge.Functions.GetIdentity(source)
    local xPlayer = getPlayer(source)
    if xPlayer then
        local info = xPlayer.PlayerData.charinfo or {}
        return string.format("%s %s", info.firstname or "", info.lastname or ""):gsub("^%s*(.-)%s*$", "%1")
    end
end

function Bridge.Functions.CheckPermission(source, permission)

    if IsPlayerAceAllowed(source, permission) then
        return true
    end

    if exports["qbx_core"]:HasGroup(source, permission) then
        return true
    end

    local xPlayer = getPlayer(source)

    if xPlayer and xPlayer.PlayerData.job and xPlayer.PlayerData.job.name == permission then
        return true
    end

    -- Deprecated.
    local ok, hasPerm = pcall(function()
        return exports["qbx_core"]:HasPermission(source, permission)
    end)

    if ok and hasPerm then
        return true
    end
end

-- Items (CheckItem, GiveItem, GetInventory, weights...) come from inventories/ox_inventory.

function Bridge.Functions.GetItemIndex(item)
    return item
end

function Bridge.Functions.RegisterUsableItem(item, cb)
    exports["qbx_core"]:CreateUseableItem(item, function(source, data) cb(source, item, data) end)
    return true
end

-- account: nil/"cash", "bank" or any Qbox money type.
function Bridge.Functions.GetMoney(source, account)
    return exports["qbx_core"]:GetMoney(source, Bridge.Account(account) or "cash") or 0
end

function Bridge.Functions.RemoveMoney(source, amount, account)
    return exports["qbx_core"]:RemoveMoney(source, Bridge.Account(account) or "cash", amount) or false
end

function Bridge.Functions.GiveMoney(source, amount, account)
    return exports["qbx_core"]:AddMoney(source, Bridge.Account(account) or "cash", amount) or false
end

Bridge.Capabilities["money.bank"] = true

function Bridge.Functions.Revive(source, health)
    TriggerClientEvent("hospital:client:Revive", source)
    Bridge.Functions.SetHealth(source, health)
end

function Bridge.Functions.SetHealth(source, health)
    TriggerClientEvent("BjornBridge:client:setHealth", source, health or 200)
end
