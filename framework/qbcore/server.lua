---@diagnostic disable: duplicate-set-field

if Bridge.Adapter ~= "qbcore" then return end

local QBCore = Bridge.Lazy(function() return exports["qb-core"]:GetCoreObject() end)

local notifyColors = {
    sucesso = "success",
    aviso = "primary",
    negado = "error"
}

function Bridge.Functions.Notify(type, message, source)
    local notifyType = notifyColors[type]
    QBCore.Functions.Notify(source, message, notifyType, 5000)
end

local function getPlayer(source)
    return QBCore.Functions.GetPlayer(source)
end

function Bridge.Functions.GetPlayerId(source)
    local xPlayer = getPlayer(source)
	return xPlayer and xPlayer.PlayerData.citizenid or nil
end

function Bridge.Functions.GetSource(citizenId)
    local xPlayer = QBCore.Functions.GetPlayerByCitizenId(citizenId)
    return xPlayer and xPlayer.PlayerData.source or nil
end

function Bridge.Functions.GetUsers()
    return QBCore.Functions.GetPlayers()
end

function Bridge.Functions.GetIdentity(source)
    local xPlayer = getPlayer(source)
    if xPlayer then
        local info = xPlayer.PlayerData.charinfo or {}
        return string.format("%s %s", info.firstname or "", info.lastname or ""):gsub("^%s*(.-)%s*$", "%1")
    end
end

function Bridge.Functions.CheckPermission(source, permission)
    if QBCore.Functions.HasPermission(source, permission) then
        return true
    else
        local xPlayer = getPlayer(source)
        return xPlayer and xPlayer.PlayerData.job and xPlayer.PlayerData.job.name == permission
    end
end

local function playerItems(source)
    local xPlayer = getPlayer(source)
    return xPlayer and xPlayer.PlayerData.items or {}
end

function Bridge.Functions.CheckItem(source, item, metadata)
    return Bridge.Items.Count(playerItems(source), item, metadata)
end

function Bridge.Functions.RemoveItem(source, item, amount, metadata, slot)
    local xPlayer = getPlayer(source)
    if not xPlayer then return false end
    if not metadata and not slot then return xPlayer.Functions.RemoveItem(item, amount) and true or false end
    return Bridge.Items.RemoveFromSlots(playerItems(source), item, amount, metadata, slot, function(entry, take)
        return xPlayer.Functions.RemoveItem(item, take, entry.slot)
    end)
end

function Bridge.Functions.GiveItem(source, item, amount, metadata)
    local xPlayer = getPlayer(source)
    return xPlayer and xPlayer.Functions.AddItem(item, amount, nil, metadata) and true or false
end

function Bridge.Functions.GetInventory(source)
    return playerItems(source)
end

function Bridge.Functions.SetItemMetadata(source, slot, metadata)
    local xPlayer = getPlayer(source)
    local items = xPlayer and xPlayer.PlayerData.items
    if not items or not items[slot] then return false end
    items[slot].info = metadata
    xPlayer.Functions.SetInventory(items)
    return true
end

function Bridge.Functions.GetInventoryWeight(source)
    local xPlayer = getPlayer(source)
    return xPlayer and xPlayer.PlayerData.weight or nil
end

function Bridge.Functions.GetInventoryMaxWeight(source)
    local xPlayer = getPlayer(source)
    return xPlayer and xPlayer.PlayerData.maxweight or nil
end

function Bridge.Functions.GetItemWeight(item)
    if QBCore.Shared and QBCore.Shared.Items and QBCore.Shared.Items[item] then
        return QBCore.Shared.Items[item].weight
    end
end

function Bridge.Functions.GetItemName(item)
    if QBCore.Shared and QBCore.Shared.Items and QBCore.Shared.Items[item] then
        return QBCore.Shared.Items[item].label or item
    end
    return item
end

function Bridge.Functions.GetItemIndex(item)
    return item
end

function Bridge.Functions.RegisterUsableItem(item, cb)
    QBCore.Functions.CreateUseableItem(item, function(source, data) cb(source, item, data) end)
    return true
end

-- account: nil/"cash", "bank" or any QBCore money type (ex.: "crypto").
function Bridge.Functions.GetMoney(source, account)
    local xPlayer = getPlayer(source)
    return xPlayer and xPlayer.PlayerData.money[Bridge.Account(account) or "cash"] or 0
end

function Bridge.Functions.RemoveMoney(source, amount, account)
    local xPlayer = getPlayer(source)
    return xPlayer and xPlayer.Functions.RemoveMoney(Bridge.Account(account) or "cash", amount) or false
end

function Bridge.Functions.GiveMoney(source, amount, account)
    local xPlayer = getPlayer(source)
    return xPlayer and xPlayer.Functions.AddMoney(Bridge.Account(account) or "cash", amount) or false
end

Bridge.Capabilities["money.bank"] = true

function Bridge.Functions.Revive(source, health)
    TriggerClientEvent("hospital:client:Revive", source)
    Bridge.Functions.SetHealth(source, health)
end

function Bridge.Functions.SetHealth(source, health)
    TriggerClientEvent("BjornBridge:client:setHealth", source, health or 200)
end
