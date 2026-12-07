---@diagnostic disable: duplicate-set-field

if Bridge.Adapter ~= "creativev5" then return end

local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
local vRP = Proxy.getInterface("vRP")
local vRPClient = Tunnel.getInterface("vRP")

module("vrp", "lib/itemlist")

local notifyColors = {
    sucesso = "verde",
    aviso = "amarelo",
    negado = "vermelho"
}

function Bridge.Functions.Notify(type, message, source)
    local color = notifyColors[type]
    TriggerClientEvent("Notify", source, color, message, 5000)
end

function Bridge.Functions.GetPlayerId(source)
    return vRP.getUserId(source)
end

function Bridge.Functions.GetSource(user_id)
    if vRP.userSource then
        return vRP.userSource(user_id)
    end
    if vRP.getUserSource then
        return vRP.getUserSource(user_id)
    end
    if vRP.Source then
        return vRP.Source(user_id)
    end
end

function Bridge.Functions.GetUsers()
    return vRP.userList()
end

function Bridge.Functions.GetIdentity(source)
    local user_id = Bridge.Functions.GetPlayerId(source)
    local identity = vRP.userIdentity(user_id)
    return identity and identity.name or "Unknown"
end

function Bridge.Functions.CheckPermission(source, permission)
    local user_id = Bridge.Functions.GetPlayerId(source)
    return vRP.hasPermission(user_id, permission)
end

function Bridge.Functions.CheckItem(source, item)
    local user_id = Bridge.Functions.GetPlayerId(source)
    local amount = vRP.itemAmount(user_id, item)
    return type(amount) == "table" and amount[1] or amount
end

function Bridge.Functions.RemoveItem(source, item, amount)
    local userId = Bridge.Functions.GetPlayerId(source)
    local hasTimestampSuffix = item:match("^.+%-%d+$") ~= nil
    local itemToRemove = item

    if not hasTimestampSuffix then
        local itemData = vRP.getInventoryItemAmount(userId, item)
        itemToRemove = (itemData and itemData[2]) or item
    end

    return vRP.tryGetInventoryItem(userId, itemToRemove, amount)
end

function Bridge.Functions.GiveItem(source, item, amount)
    local user_id = Bridge.Functions.GetPlayerId(source)
    return vRP.giveInventoryItem(user_id, item, amount, true)
end

function Bridge.Functions.GetInventory(source)
    local user_id = Bridge.Functions.GetPlayerId(source)
    return vRP.userInventory(user_id)
end

function Bridge.Functions.GetInventoryWeight(source)
    local user_id = Bridge.Functions.GetPlayerId(source)
    return vRP.inventoryWeight(user_id)
end

function Bridge.Functions.GetInventoryMaxWeight(source)
    local user_id = Bridge.Functions.GetPlayerId(source)
    return vRP.getWeight(user_id)
end

function Bridge.Functions.GetItemWeight(item)
    return itemWeight(item)
end

function Bridge.Functions.GetItemName(item)
    return itemName(item)
end

function Bridge.Functions.GetItemIndex(item)
    return itemIndex(item)
end

-- account: nil = legacy behaviour (paymentFull), "cash" = "dollars" item. Bank is not exposed by Creative.
function Bridge.Functions.GetMoney(source, account)
    account = Bridge.Account(account) or "cash"
    if account == "cash" then return tonumber(Bridge.Functions.CheckItem(source, "dollars")) or 0 end
    Bridge.Unsupported("GetMoney:" .. account)
    return 0
end

function Bridge.Functions.RemoveMoney(source, amount, account)
    account = Bridge.Account(account)
    if account == nil then
        local user_id = Bridge.Functions.GetPlayerId(source)
        return user_id and vRP.paymentFull(user_id, amount) or false
    end
    if account == "cash" then return Bridge.Functions.RemoveItem(source, "dollars", amount) and true or false end
    Bridge.Unsupported("RemoveMoney:" .. account)
    return false
end

function Bridge.Functions.GiveMoney(source, amount, account)
    account = Bridge.Account(account) or "cash"
    if account ~= "cash" then
        Bridge.Unsupported("GiveMoney:" .. account)
        return false
    end
    local user_id = Bridge.Functions.GetPlayerId(source)
    return user_id and vRP.giveInventoryItem(user_id, "dollars", amount, true) or false
end

function Bridge.Functions.Revive(source, health)
    vRPClient.revivePlayer(source, health or 400)
end

function Bridge.Functions.SetHealth(source, health)
    vRPClient.revivePlayer(source, health or 400)
end
