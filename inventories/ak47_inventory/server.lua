---@diagnostic disable: duplicate-set-field

if Bridge.Inventory ~= "ak47_inventory" then return end

local F = Bridge.Functions

local ak47 = exports["ak47_inventory"]

function F.GetInventory(source)
    return ak47:GetInventory(source) or {}
end

function F.CheckItem(source, item, metadata)
    return ak47:Search(source, "count", item, metadata) or 0
end

function F.GiveItem(source, item, amount, metadata)
    return ak47:AddItem(source, item, amount or 1, nil, metadata) and true or false
end

function F.RemoveItem(source, item, amount, metadata, slot)
    -- Search("slots") already filters by metadata.
    return Bridge.Items.RemoveFromSlots(ak47:Search(source, "slots", item, metadata) or {}, item, amount, nil, slot, function(entry, take)
        return ak47:RemoveItem(source, item, take, entry.slot)
    end)
end

function F.GetItemBySlot(source, slot)
    return Bridge.Items.NormalizeEntry(ak47:GetSlot(source, slot), slot)
end
