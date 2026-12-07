---@diagnostic disable: duplicate-set-field

if Bridge.Adapter ~= "esx" then return end

local ESX = Bridge.Lazy(function()
    local ok, obj = pcall(function() return exports["es_extended"]:getSharedObject() end)
    if ok and obj then return obj end
    TriggerEvent("esx:getSharedObject", function(shared) obj = shared end) -- legacy ESX
    return obj
end)

local notifyColors = {
    sucesso = "success",
    aviso = "inform",
    negado = "error"
}

function Bridge.Functions.Notify(type, message, source)
    local notifyType = notifyColors[type]
    if source then
        if notifyType then
            TriggerClientEvent("esx:showAdvancedNotification", source, "BjornBridge", "", message, notifyType, 1)
        else
            TriggerClientEvent("esx:showNotification", source, message)
        end
    else
        print(string.format("[BjornBridge][ESX] %s", message))
    end
end

local function getPlayer(source)
    return ESX.GetPlayerFromId(source)
end

function Bridge.Functions.GetPlayerId(source)
    local xPlayer = getPlayer(source)
	return xPlayer and xPlayer.identifier or nil
end

function Bridge.Functions.GetSource(user_id)
    local xPlayer = ESX.GetPlayerFromIdentifier(user_id)
    return xPlayer and xPlayer.source or nil
end

function Bridge.Functions.GetUsers()
    return ESX and ESX.GetPlayers() or {}
end

function Bridge.Functions.GetIdentity(source)
    local xPlayer = getPlayer(source)
    if xPlayer then
        return (xPlayer.getName and xPlayer.getName()) or xPlayer.get("firstName") or xPlayer.get("name") or "Unknown"
    end
end

function Bridge.Functions.CheckPermission(source, permission)
    local xPlayer = getPlayer(source)
    return xPlayer and xPlayer.getGroup and xPlayer.getGroup() == permission
end

function Bridge.Functions.CheckItem(source, item)
    local xPlayer = getPlayer(source)
    local inventoryItem = xPlayer and xPlayer.getInventoryItem(item)
    return inventoryItem and inventoryItem.count or 0
end

-- ESX inventory functions return nothing, so the result is checked here.
function Bridge.Functions.RemoveItem(source, item, amount)
    local xPlayer = getPlayer(source)
    if not xPlayer or Bridge.Functions.CheckItem(source, item) < amount then return false end
    xPlayer.removeInventoryItem(item, amount)
    return true
end

function Bridge.Functions.GiveItem(source, item, amount)
    local xPlayer = getPlayer(source)
    if not xPlayer or (xPlayer.canCarryItem and not xPlayer.canCarryItem(item, amount)) then return false end
    xPlayer.addInventoryItem(item, amount)
    return true
end

function Bridge.Functions.CanCarryItem(source, item, amount)
    local xPlayer = getPlayer(source)
    if not xPlayer then return false end
    return not xPlayer.canCarryItem or xPlayer.canCarryItem(item, amount or 1)
end

function Bridge.Functions.GetInventory(source)
    local xPlayer = getPlayer(source)
    return xPlayer and xPlayer.getInventory() or {}
end

function Bridge.Functions.GetInventoryWeight(source)
    local xPlayer = getPlayer(source)
    if xPlayer then
        if xPlayer.getWeight then
            return xPlayer.getWeight()
        end
        if xPlayer.weight then
            return xPlayer.weight
        end
    end
end

function Bridge.Functions.GetInventoryMaxWeight(source)
    local xPlayer = getPlayer(source)
    if xPlayer then
        if xPlayer.getMaxWeight then
            return xPlayer.getMaxWeight()
        end
        if xPlayer.maxWeight then
            return xPlayer.maxWeight
        end
    end
end

function Bridge.Functions.GetItemWeight(item)
    if ESX and ESX.Items and ESX.Items[item] then
        return ESX.Items[item].weight
    end
end

function Bridge.Functions.GetItemName(item)
    if ESX and ESX.Items and ESX.Items[item] then
        return ESX.Items[item].label or item
    end
    return item
end

function Bridge.Functions.GetItemIndex(item)
    return item
end

function Bridge.Functions.RegisterUsableItem(item, cb)
    ESX.RegisterUsableItem(item, function(source, _, data) cb(source, item, data) end)
    return true
end

-- account: nil/"cash" = money, "bank", or any ESX account name (ex.: "black_money").
local function accountName(account)
    account = Bridge.Account(account) or "cash"
    return account == "cash" and "money" or account
end

function Bridge.Functions.GetMoney(source, account)
    local xPlayer = getPlayer(source)
    local data = xPlayer and xPlayer.getAccount(accountName(account))
    return data and data.money or 0
end

function Bridge.Functions.RemoveMoney(source, amount, account)
    local xPlayer = getPlayer(source)
    if not xPlayer or Bridge.Functions.GetMoney(source, account) < amount then return false end
    xPlayer.removeAccountMoney(accountName(account), amount)
    return true
end

function Bridge.Functions.GiveMoney(source, amount, account)
    local xPlayer = getPlayer(source)
    if not xPlayer then return false end
    xPlayer.addAccountMoney(accountName(account), amount)
    return true
end

Bridge.Capabilities["money.bank"] = true

function Bridge.Functions.Revive(source, health)
    TriggerClientEvent("esx_ambulancejob:revive", source)
    Bridge.Functions.SetHealth(source, health)
end

function Bridge.Functions.SetHealth(source, health)
    TriggerClientEvent("BjornBridge:client:setHealth", source, health or 200)
end
