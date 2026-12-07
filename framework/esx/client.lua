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

function Bridge.Functions.Notify(type, message)
    local notifyType = notifyColors[type]
    if notifyType then
        ESX.ShowAdvancedNotification("BjornBridge", "", message, notifyType, 1)
    else
        ESX.ShowNotification(message)
    end
end

function Bridge.Functions.SetHealth(health)
    local ped = PlayerPedId()
    SetEntityHealth(ped, health or 200)
end

RegisterNetEvent("BjornBridge:client:setHealth", function(health)
    Bridge.Functions.SetHealth(health)
end)
