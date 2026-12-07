---@diagnostic disable: duplicate-set-field

if Bridge.Adapter ~= "vrpex" then return end

local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
local vRP = Proxy.getInterface("vRP")
local vRPClient = Tunnel.getInterface("vRP")

local notifyColors = {
    sucesso = "sucesso",
    aviso = "aviso",
    negado = "negado"
}

function Bridge.Functions.Notify(type, message, source)
    local color = notifyColors[type]
    TriggerClientEvent("Notify", source, color, message, 5000)
end

function Bridge.Functions.GetPlayerId(source)
    return vRP.getUserId(source)
end

function Bridge.Functions.GetSource(user_id)
    return vRP.getUserSource(user_id)
end

function Bridge.Functions.GetUsers()
    return vRP.getUsers()
end

function Bridge.Functions.GetIdentity(source)
    local user_id = Bridge.Functions.GetPlayerId(source)
    local identity = vRP.getUserIdentity(user_id)
    if identity then
        return (identity.name or "") .. (identity.firstname and (" " .. identity.firstname) or "")
    end
end

function Bridge.Functions.CheckPermission(source, permission)
    local user_id = Bridge.Functions.GetPlayerId(source)
    return vRP.hasPermission(user_id, permission)
end

function Bridge.Functions.CheckItem(source, item)
    local user_id = Bridge.Functions.GetPlayerId(source)
    local amount = vRP.getInventoryItemAmount(user_id, item)
    return type(amount) == "table" and amount[1] or amount
end

function Bridge.Functions.RemoveItem(source, item, amount)
    local user_id = Bridge.Functions.GetPlayerId(source)
    return vRP.tryGetInventoryItem(user_id, item, amount)
end

function Bridge.Functions.GiveItem(source, item, amount)
    local user_id = Bridge.Functions.GetPlayerId(source)
    return vRP.giveInventoryItem(user_id, item, amount, true)
end

function Bridge.Functions.GetInventory(source)
    local user_id = Bridge.Functions.GetPlayerId(source)
    return vRP.getInventory(user_id)
end

function Bridge.Functions.GetInventoryWeight(source)
    local user_id = Bridge.Functions.GetPlayerId(source)
    return vRP.getInventoryWeight(user_id)
end

function Bridge.Functions.GetInventoryMaxWeight(source)
    local user_id = Bridge.Functions.GetPlayerId(source)
    return vRP.getInventoryMaxWeight(user_id)
end

function Bridge.Functions.GetItemWeight(item)
    return vRP.getItemWeight(item)
end

function Bridge.Functions.GetItemName(item)
    return (vRP.itemNameList and vRP.itemNameList(item)) or item
end

function Bridge.Functions.GetItemIndex(item)
    return (vRP.itemIndexList and vRP.itemIndexList(item)) or item
end

-- account: nil = legacy behaviour (wallet, then bank), "cash" or "bank".
function Bridge.Functions.GetMoney(source, account)
    local user_id = vRP.getUserId(source)
    if not user_id then return 0 end
    account = Bridge.Account(account) or "cash"
    if account == "cash" then return vRP.getMoney(user_id) or 0 end
    if account == "bank" then return vRP.getBankMoney(user_id) or 0 end
    Bridge.Unsupported("GetMoney:" .. account)
    return 0
end

function Bridge.Functions.RemoveMoney(source, amount, account)
    local user_id = vRP.getUserId(source)
    if not user_id then return false end
    account = Bridge.Account(account)
    if account == nil then return vRP.tryFullPayment(user_id, amount) or vRP.tryPayment(user_id, amount) end
    if account == "cash" then return vRP.tryPayment(user_id, amount) or false end
    if account == "bank" then
        local balance = vRP.getBankMoney(user_id) or 0
        if balance < amount then return false end
        vRP.setBankMoney(user_id, balance - amount)
        return true
    end
    Bridge.Unsupported("RemoveMoney:" .. account)
    return false
end

function Bridge.Functions.GiveMoney(source, amount, account)
    local user_id = vRP.getUserId(source)
    if not user_id then return false end
    account = Bridge.Account(account) or "cash"
    if account == "cash" then vRP.giveMoney(user_id, amount) return true end
    if account == "bank" then vRP.giveBankMoney(user_id, amount) return true end
    Bridge.Unsupported("GiveMoney:" .. account)
    return false
end

Bridge.Capabilities["money.bank"] = true

function Bridge.Functions.Revive(source, health)
    vRPClient.killGod(source)
    vRPClient.setHealth(source, health or 400)
end

function Bridge.Functions.SetHealth(source, health)
    vRPClient.setHealth(source, health or 400)
end
