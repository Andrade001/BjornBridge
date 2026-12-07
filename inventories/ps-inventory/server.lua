---@diagnostic disable: duplicate-set-field

if Bridge.Inventory ~= "ps-inventory" then return end

local F = Bridge.Functions

-- GetInventory stays with the QBCore adapter (PlayerData.items is kept in sync by ps-inventory).
local ps = exports["ps-inventory"]

local function itemsByName(source, item)
    return ps:GetItemsByName(source, item) or {}
end

function F.CheckItem(source, item, metadata)
    return Bridge.Items.Count(itemsByName(source, item), item, metadata)
end

function F.GiveItem(source, item, amount, metadata)
    return ps:AddItem(source, item, amount, nil, metadata) and true or false
end

function F.RemoveItem(source, item, amount, metadata, slot)
    return Bridge.Items.RemoveFromSlots(itemsByName(source, item), item, amount, metadata, slot, function(entry, take)
        return ps:RemoveItem(source, item, take, entry.slot)
    end)
end

function F.GetItemBySlot(source, slot)
    return Bridge.Items.NormalizeEntry(ps:GetItemBySlot(source, slot), slot)
end
