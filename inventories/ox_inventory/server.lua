---@diagnostic disable: duplicate-set-field

if Bridge.Inventory ~= "ox_inventory" then return end

local F = Bridge.Functions

local ox = exports["ox_inventory"]

function F.GetInventory(source)
    return ox:GetInventoryItems(source) or {}
end

function F.CheckItem(source, item, metadata, strict)
    return ox:GetItemCount(source, item, metadata, strict) or 0
end

function F.CanCarryItem(source, item, amount, metadata)
    return ox:CanCarryItem(source, item, amount or 1, metadata) == true
end

function F.GiveItem(source, item, amount, metadata)
    if not F.CanCarryItem(source, item, amount, metadata) then return false end
    return ox:AddItem(source, item, amount, metadata) and true or false
end

function F.RemoveItem(source, item, amount, metadata, slot)
    return ox:RemoveItem(source, item, amount, metadata, slot) and true or false
end

function F.GetItemBySlot(source, slot)
    return Bridge.Items.NormalizeEntry(ox:GetSlot(source, slot), slot)
end

function F.SetItemMetadata(source, slot, metadata)
    ox:SetMetadata(source, slot, metadata)
    return true
end

function F.GetInventoryWeight(source)
    local inventory = ox:GetInventory(source)
    return inventory and inventory.weight or 0
end

function F.GetInventoryMaxWeight(source)
    local inventory = ox:GetInventory(source)
    return inventory and inventory.maxWeight or 0
end

Bridge.Items.UseDefinitions(function() return ox:Items() end)
