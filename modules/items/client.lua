---@diagnostic disable: duplicate-set-field
-- Item image path for NUIs: config.lua ItemImagePath > configured inventory > framework default.

local frameworkImages = {
    qbcore = "nui://qb-inventory/html/images/%s.png",
}

local function imagePattern()
    local custom = Bridge.Config.ItemImagePath
    if type(custom) == "string" and custom ~= "" then return custom end
    local inventory = Bridge.Inventories[Bridge.Inventory]
    return inventory and inventory.image or frameworkImages[Bridge.Adapter]
end

function Bridge.Functions.GetItemImage(item)
    local pattern = imagePattern()
    return pattern and item and pattern:format(item) or nil
end
