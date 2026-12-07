---@diagnostic disable: duplicate-set-field

if Bridge.Inventory ~= "core_inventory" then return end

local F = Bridge.Functions

local core = exports["core_inventory"]

function F.GetInventory(source)
    return core:getInventory(source) or {}
end

function F.CheckItem(source, item, metadata)
    return Bridge.Items.Count(F.GetInventory(source), item, metadata)
end

function F.GiveItem(source, item, amount, metadata)
    return core:addItem(source, item, amount or 1, metadata) and true or false
end

function F.RemoveItem(source, item, amount, metadata, slot)
    return Bridge.Items.RemoveFromSlots(F.GetInventory(source), item, amount, metadata, slot, function(entry, take)
        return core:removeItem(source, item, take, entry.slot)
    end)
end

function F.GetItemBySlot(source, slot)
    return Bridge.Items.NormalizeEntry(core:getItemBySlot(source, slot), slot)
end

Bridge.Items.UseDefinitions(function() return core:getItemsList() end)
