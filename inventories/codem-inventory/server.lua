---@diagnostic disable: duplicate-set-field

if Bridge.Inventory ~= "codem-inventory" then return end

local F = Bridge.Functions

local codem = exports["codem-inventory"]

local function itemsByName(source, item)
    return codem:GetItemsByName(source, item) or {}
end

function F.GetInventory(source)
    return codem:GetInventory(GetPlayerIdentifierByType(source, "license"), source) or {}
end

function F.CheckItem(source, item, metadata)
    if metadata then return Bridge.Items.Count(itemsByName(source, item), item, metadata) end
    return codem:GetItemsTotalAmount(source, item) or 0
end

function F.GiveItem(source, item, amount, metadata)
    return codem:AddItem(source, item, amount, nil, metadata) and true or false
end

function F.RemoveItem(source, item, amount, metadata, slot)
    return Bridge.Items.RemoveFromSlots(itemsByName(source, item), item, amount, metadata, slot, function(entry, take)
        return codem:RemoveItem(source, item, take, entry.slot)
    end)
end

function F.GetItemBySlot(source, slot)
    return Bridge.Items.NormalizeEntry(codem:GetItemBySlot(source, slot), slot)
end

function F.SetItemMetadata(source, slot, metadata)
    return codem:SetItemMetadata(source, slot, metadata) ~= false
end
