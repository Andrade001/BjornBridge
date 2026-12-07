---@diagnostic disable: duplicate-set-field

if Bridge.Inventory ~= "qs-inventory" then return end

local F = Bridge.Functions

local qs = exports["qs-inventory"]

function F.GetInventory(source)
    return qs:GetInventory(source) or {}
end

function F.CheckItem(source, item, metadata)
    if metadata then return Bridge.Items.Count(F.GetInventory(source), item, metadata) end
    return qs:GetItemTotalAmount(source, item) or 0
end

function F.GiveItem(source, item, amount, metadata)
    return qs:AddItem(source, item, amount, nil, metadata) and true or false
end

function F.RemoveItem(source, item, amount, metadata, slot)
    return Bridge.Items.RemoveFromSlots(F.GetInventory(source), item, amount, metadata, slot, function(entry, take)
        return qs:RemoveItem(source, item, take, entry.slot, entry.metadata)
    end)
end

function F.SetItemMetadata(source, slot, metadata)
    return qs:SetItemMetadata(source, slot, metadata) ~= false
end

function F.RegisterUsableItem(item, cb)
    qs:CreateUsableItem(item, function(source, data) cb(source, item, data) end)
    return true
end

Bridge.Items.UseDefinitions(function() return qs:GetItemList() end)
