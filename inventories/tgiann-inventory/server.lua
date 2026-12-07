---@diagnostic disable: duplicate-set-field

if Bridge.Inventory ~= "tgiann-inventory" then return end

local F = Bridge.Functions

local tgiann = exports["tgiann-inventory"]

function F.GetInventory(source)
    return tgiann:GetPlayerItems(source) or {}
end

function F.CheckItem(source, item, metadata)
    return tgiann:GetItemCount(source, item, metadata) or 0
end

function F.GiveItem(source, item, amount, metadata)
    return tgiann:AddItem(source, item, amount or 1, nil, metadata) and true or false
end

function F.RemoveItem(source, item, amount, metadata, slot)
    return Bridge.Items.RemoveFromSlots(F.GetInventory(source), item, amount, metadata, slot, function(entry, take)
        return tgiann:RemoveItem(source, item, take, entry.slot, entry.metadata)
    end)
end

function F.GetItemBySlot(source, slot)
    return Bridge.Items.NormalizeEntry(tgiann:GetItemBySlot(source, slot), slot)
end

function F.SetItemMetadata(source, slot, metadata)
    local current = tgiann:GetItemBySlot(source, slot)
    if not current then return false end
    return tgiann:UpdateItemMetadata(source, current, slot, metadata) ~= false
end

Bridge.Items.UseDefinitions(function() return tgiann:GetItemList() end)
