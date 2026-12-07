---@diagnostic disable: duplicate-set-field
-- Item helpers shared by every inventory adapter (server only).

Bridge.Items = {}

local labels = {}

-- shortcut: labels are cached for the whole session, call Bridge.Items.ClearCache() if items change at runtime
function Bridge.Items.Label(name)
    if labels[name] == nil then
        local ok, label = pcall(Bridge.Functions.GetItemName, name)
        labels[name] = ok and label or name
    end
    return labels[name]
end

function Bridge.Items.ClearCache()
    labels = {}
end

-- Copy of an inventory entry with the standard fields added (original fields are kept).
function Bridge.Items.NormalizeEntry(entry, key)
    if type(entry) ~= "table" then return nil end
    local name = entry.name or entry.item
    if not name then return nil end

    local item = {}
    for field, value in pairs(entry) do item[field] = value end
    item.name = name
    item.amount = tonumber(entry.amount or entry.count) or 0
    item.slot = entry.slot or tonumber(key) or key
    item.metadata = entry.metadata or entry.info or entry.meta
    item.label = entry.label or Bridge.Items.Label(name)
    return item
end

-- Keeps the original keys (slot maps stay slot maps, arrays stay arrays).
function Bridge.Items.Normalize(list)
    local normalized = {}
    if type(list) ~= "table" then return normalized end
    if type(list.items) == "table" then list = list.items end
    if type(list.inventory) == "table" then list = list.inventory end

    for key, entry in pairs(list) do
        normalized[key] = Bridge.Items.NormalizeEntry(entry, key)
    end
    return normalized
end

function Bridge.Items.Matches(entry, name, metadata)
    if not entry or entry.name ~= name then return false end
    if not metadata then return true end
    local current = entry.metadata or {}
    for field, value in pairs(metadata) do
        if current[field] ~= value then return false end
    end
    return true
end

function Bridge.Items.Count(list, name, metadata)
    local total = 0
    for _, entry in pairs(Bridge.Items.Normalize(list)) do
        if Bridge.Items.Matches(entry, name, metadata) then total = total + entry.amount end
    end
    return total
end

function Bridge.Items.FindSlot(list, slot)
    for _, entry in pairs(Bridge.Items.Normalize(list)) do
        if tostring(entry.slot) == tostring(slot) then return entry end
    end
end

-- Removes across every matching slot. removeFn(entry, amount) must return true on success.
-- Checks the total first so nothing is removed when the player does not have enough.
function Bridge.Items.RemoveFromSlots(list, name, amount, metadata, slot, removeFn)
    amount = amount or 1
    local matches, total = {}, 0
    for _, entry in pairs(Bridge.Items.Normalize(list)) do
        if Bridge.Items.Matches(entry, name, metadata) and (slot == nil or tostring(entry.slot) == tostring(slot)) then
            matches[#matches + 1] = entry
            total = total + entry.amount
        end
    end
    if total < amount then return false end

    local remaining = amount
    for _, entry in ipairs(matches) do
        if remaining <= 0 then break end
        local take = math.min(entry.amount, remaining)
        if removeFn(entry, take) then remaining = remaining - take end
    end
    return remaining == 0
end

-- Replaces GetItemName/GetItemWeight with the inventory item list. Keeps the framework ones if fetch fails.
function Bridge.Items.UseDefinitions(fetch)
    local cache, expires = nil, 0
    local frameworkName, frameworkWeight = Bridge.Functions.GetItemName, Bridge.Functions.GetItemWeight

    local function definitions()
        if cache == nil or GetGameTimer() > expires then
            local ok, list = pcall(fetch)
            cache, expires = (ok and type(list) == "table") and list or false, GetGameTimer() + 60000
        end
        return cache
    end

    Bridge.Functions.GetItemName = function(item)
        local list = definitions()
        local data = list and list[item]
        if data then return data.label or data.name or item end
        return frameworkName and frameworkName(item) or item
    end

    Bridge.Functions.GetItemWeight = function(item)
        local list = definitions()
        local data = list and list[item]
        if data then return tonumber(data.weight) or 0 end
        return frameworkWeight and frameworkWeight(item) or 0
    end
end

-------------------------------------------------------------------------
------------------------ Fallbacks --------------------------------------
-------------------------------------------------------------------------
-- Called by core/boot.lua after every adapter loaded: fills new API functions an adapter did not define.

function Bridge.Items.ApplyFallbacks()
    local F = Bridge.Functions

    Bridge.Capabilities["inventory.metadata"] = type(F.SetItemMetadata) == "function"
    Bridge.Capabilities["inventory.usable"] = type(F.RegisterUsableItem) == "function"

    local rawInventory = F.GetInventory
    if rawInventory then
        F.GetInventory = function(source)
            return Bridge.Items.Normalize(rawInventory(source))
        end
    end

    F.CanCarryItem = F.CanCarryItem or function(source, item, amount)
        local weight, maxWeight = F.GetInventoryWeight(source), F.GetInventoryMaxWeight(source)
        local itemWeight = F.GetItemWeight(item)
        if not tonumber(weight) or not tonumber(maxWeight) or not tonumber(itemWeight) then return true end
        return weight + itemWeight * (amount or 1) <= maxWeight
    end

    F.GetItemBySlot = F.GetItemBySlot or function(source, slot)
        return Bridge.Items.FindSlot(F.GetInventory(source), slot)
    end

    F.SetItemMetadata = F.SetItemMetadata or function()
        Bridge.Unsupported("SetItemMetadata")
        return false
    end

    F.RegisterUsableItem = F.RegisterUsableItem or function()
        Bridge.Unsupported("RegisterUsableItem")
        return false
    end

    F.GetItemData = F.GetItemData or function(item)
        return { name = item, label = F.GetItemName(item), weight = F.GetItemWeight(item) }
    end

    F.GetMoney = F.GetMoney or function()
        Bridge.Unsupported("GetMoney")
        return 0
    end

    F.CanAfford = F.CanAfford or function(source, amount, account)
        return (tonumber(F.GetMoney(source, account)) or 0) >= amount
    end
end
