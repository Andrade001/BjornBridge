---@diagnostic disable: duplicate-set-field

if Bridge.Inventory ~= "origen_inventory" then return end

local F = Bridge.Functions

local origen = exports["origen_inventory"]

function F.GetInventory(source)
    local inventory = origen:getInventory(source)
    return inventory and inventory.inventory or {}
end

function F.CheckItem(source, item, metadata)
    if metadata then return Bridge.Items.Count(F.GetInventory(source), item, metadata) end
    return origen:getItemCount(source, item) or 0
end

function F.GiveItem(source, item, amount, metadata)
    return origen:AddItem(source, item, amount or 1, metadata) and true or false
end

function F.RemoveItem(source, item, amount, metadata, slot)
    return Bridge.Items.RemoveFromSlots(F.GetInventory(source), item, amount, metadata, slot, function(entry, take)
        return origen:removeItem(source, item, take, nil, entry.slot)
    end)
end

function F.GetItemBySlot(source, slot)
    return Bridge.Items.NormalizeEntry(origen:getSlot(source, slot), slot)
end

function F.SetItemMetadata(source, slot, metadata)
    return origen:setMetadata(source, slot, metadata) and true or false
end

Bridge.Items.UseDefinitions(function() return origen:getItems() end)
