---@diagnostic disable: duplicate-set-field

if Bridge.Inventory ~= "jaksam_inventory" then return end

local F = Bridge.Functions

local jaksam = exports["jaksam_inventory"]

function F.GetInventory(source)
    return jaksam:getInventory(source) or {}
end

function F.CheckItem(source, item, metadata)
    return jaksam:getTotalItemAmount(source, item, metadata) or 0
end

function F.GiveItem(source, item, amount, metadata)
    return jaksam:addItem(source, item, amount or 1, metadata) and true or false
end

function F.RemoveItem(source, item, amount, metadata, slot)
    return Bridge.Items.RemoveFromSlots(F.GetInventory(source), item, amount, metadata, slot, function(entry, take)
        return jaksam:removeItem(source, item, take, entry.metadata)
    end)
end

function F.GetItemBySlot(source, slot)
    return Bridge.Items.NormalizeEntry(jaksam:getItemFromSlot(source, slot), slot)
end

Bridge.Items.UseDefinitions(function() return jaksam:getStaticItemsList() end)
