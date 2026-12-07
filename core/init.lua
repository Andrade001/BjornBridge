local resourceName = GetCurrentResourceName()

Bridge = {
    ResourceName = resourceName,
    Config = BridgeConfig,
    Functions = {},
    Version = GetResourceMetadata(resourceName, "version", 0),
    IsServer = IsDuplicityVersion(),
    State = "booting",
}

-------------------------------------------------------------------------
------------------------ Supported systems ------------------------------
-------------------------------------------------------------------------

-- adapter: folder in framework/ | resource: must be started | vrpLib: needs @vrp/lib/utils.lua | marker: file expected inside the vrp of that version
Bridge.Frameworks = {
    vrp = { adapter = "vrpex", resource = "vrp", vrpLib = true },
    vrpex = { resource = "vrp", vrpLib = true },
    creativev5 = { resource = "vrp", vrpLib = true, marker = "lib/itemlist.lua" },
    creativev6 = { resource = "vrp", vrpLib = true, marker = "config/Item.lua" },
    creativenetwork = { resource = "vrp", vrpLib = true, marker = "config/Item.lua" },
    creativeenchanted = { resource = "vrp", vrpLib = true, marker = "config/Item.lua" },
    esx = { resource = "es_extended" },
    qbcore = { resource = "qb-core" },
    qbox = { resource = "qbx_core", inventory = "ox_inventory" }, -- inventory: what "default" means for this framework
    tnet = { resource = "tnet_core" },
}

Bridge.FrameworkAliases = { esextended = "esx", qbx = "qbox", qbxcore = "qbox" }

-- image: nui path used by Bridge.Functions.GetItemImage (%s = item name)
Bridge.Inventories = {
    default = {},
    ox_inventory = { resource = "ox_inventory", image = "nui://ox_inventory/web/images/%s.png" },
    ["qs-inventory"] = { resource = "qs-inventory", image = "nui://qs-inventory/html/images/%s.png" },
    ["ps-inventory"] = { resource = "ps-inventory", image = "nui://ps-inventory/html/images/%s.png" },
    ["codem-inventory"] = { resource = "codem-inventory", image = "nui://codem-inventory/html/itemimages/%s.png" },
    core_inventory = { resource = "core_inventory" },
    ak47_inventory = { resource = "ak47_inventory" },
    origen_inventory = { resource = "origen_inventory" },
    ["tgiann-inventory"] = { resource = "tgiann-inventory", image = "nui://tgiann-inventory/inventory_images/images/%s.webp" },
    jaksam_inventory = { resource = "jaksam_inventory", image = "nui://jaksam_inventory/_images/%s.png" },
}

Bridge.InventoryAliases = {
    framework = "default", ox = "ox_inventory", qs = "qs-inventory", ps = "ps-inventory", codem = "codem-inventory",
    core = "core_inventory", ak47 = "ak47_inventory", origen = "origen_inventory", tgiann = "tgiann-inventory", jaksam = "jaksam_inventory",
}

-- resource = must be started; "default" = framework notify, "native" = GTA feed, "custom" = Config.CustomNotify.
Bridge.Notifiers = {
    default = {}, native = {}, custom = {},
    ox_lib = { resource = "ox_lib" },
    okoknotify = { resource = "okokNotify" },
    mythic_notify = { resource = "mythic_notify" },
    ["codem-notification"] = { resource = "codem-notification" },
    ["17mov"] = { resource = "17mov_Hud" },
    ["gs-notify"] = { resource = "gs-notify" },
}

Bridge.NotifierAliases = {
    framework = "default", standalone = "native", ox = "ox_lib", okok = "okoknotify", mythic = "mythic_notify",
    codem = "codem-notification", ["17mov_hud"] = "17mov", gs = "gs-notify",
}

-- Every notify type accepted by Bridge.Functions.Notify -> standard type.
local notifyTypes = {
    success = "success", sucesso = "success", verde = "success",
    error = "error", erro = "error", negado = "error", vermelho = "error",
    warning = "warning", warn = "warning", aviso = "warning", amarelo = "warning",
    info = "info", inform = "info", primary = "info", azul = "info",
}

-- Standard type -> name the framework adapters already understand.
local legacyTypes = { success = "sucesso", error = "negado", warning = "aviso", info = "aviso" }

function Bridge.NotifyType(kind)
    return notifyTypes[tostring(kind or ""):lower()] or "info"
end

-- Unknown types (ex.: a Creative custom color) are passed through untouched.
function Bridge.LegacyNotifyType(kind)
    local standard = notifyTypes[tostring(kind or ""):lower()]
    return standard and legacyTypes[standard] or kind
end

-- Filled by adapters (ex.: "money.bank") and by core/items.lua ("inventory.metadata", "inventory.usable").
Bridge.Capabilities = {}

function Bridge.Supports(feature)
    return Bridge.Capabilities[feature] == true
end

Bridge.LanguageAliases = { ["pt-br"] = "br", ptbr = "br", pt = "br" }

-------------------------------------------------------------------------
------------------------ Log / Lang -------------------------------------
-------------------------------------------------------------------------

local logColors = { info = "^2", warn = "^3", error = "^1", debug = "^5" }

function Bridge.Log(level, message, ...)
    if level == "debug" and not Bridge.Config.Debug then return end
    if select("#", ...) > 0 then message = message:format(...) end
    print(("^6[BjornBridge]^0 %s%s^0"):format(logColors[level] or "^0", message))
end

function Bridge.Fail(message, ...)
    Bridge.State = "failed"
    Bridge.Log("error", message, ...)
end

function Bridge.IsReady()
    return Bridge.State == "ready"
end

local unsupportedWarned = {}

-- Logs once per feature that the current framework/inventory cannot do it.
function Bridge.Unsupported(feature)
    if unsupportedWarned[feature] then return end
    unsupportedWarned[feature] = true
    Bridge.Log("warn", Lang.unsupportedFeature, feature, ("%s / %s"):format(tostring(Bridge.Framework), tostring(Bridge.Inventory)))
end

-- nil stays nil (legacy behaviour of each framework); cash/money/wallet -> "cash".
function Bridge.Account(account)
    if account == nil then return nil end
    account = tostring(account):lower()
    if account == "money" or account == "wallet" then return "cash" end
    return account
end

Lang = setmetatable({}, {
    __index = function(_, key)
        local locale = Locales[Bridge.Language] or Locales["en"]
        return locale[key] or Locales["en"][key] or key
    end
})

-------------------------------------------------------------------------
------------------------ Validation -------------------------------------
-------------------------------------------------------------------------

local function clean(value)
    return (tostring(value or ""):lower():gsub("^%s*(.-)%s*$", "%1"))
end

local function sortedKeys(list)
    local keys = {}
    for key in pairs(list) do keys[#keys + 1] = key end
    table.sort(keys)
    return table.concat(keys, ", ")
end

-- A resource that only starts after the Bridge in server.cfg is fine: adapters call it at runtime.
local function exists(resource)
    local state = GetResourceState(resource)
    return state ~= "missing" and state ~= "unknown", state
end

local function isStarted(resource)
    local state = GetResourceState(resource)
    return state == "started" or state == "starting"
end

-- Framework object fetched on first use (the framework may start after the Bridge).
function Bridge.Lazy(fetch)
    return setmetatable({}, {
        __index = function(self, key)
            local object = fetch()
            if type(object) ~= "table" then return nil end
            setmetatable(self, { __index = object })
            return object[key]
        end
    })
end

local function validateLanguage()
    local language = clean(Bridge.Config.Language)
    language = Bridge.LanguageAliases[language] or language
    Bridge.Language = language

    if not Locales[language] then
        Bridge.Language = "en"
        Bridge.Log("warn", Lang.languageUnknown, language)
    end
end

local function validateFramework()
    local configured = Bridge.Config.Framework
    local key = clean(configured):gsub("[%s%-_]", "")
    key = Bridge.FrameworkAliases[key] or key
    Bridge.Framework = key

    if key == "" then return Bridge.Fail(Lang.frameworkNotSet) end

    local framework = Bridge.Frameworks[key]
    if not framework then return Bridge.Fail(Lang.frameworkUnknown, tostring(configured), sortedKeys(Bridge.Frameworks)) end

    local found, state = exists(framework.resource)
    if not found then return Bridge.Fail(Lang.frameworkResourceMissing, key, framework.resource, state) end
    if Bridge.IsServer and not isStarted(framework.resource) then
        Bridge.Log("warn", Lang.frameworkStartsLater, framework.resource)
    end

    if framework.vrpLib and type(module) ~= "function" then return Bridge.Fail(Lang.vrpLibNotLoaded) end

    -- Warning only: never switches the configured framework.
    if framework.marker and Bridge.IsServer and not LoadResourceFile(framework.resource, framework.marker) then
        Bridge.Log("warn", Lang.frameworkMarkerMismatch, key, framework.marker)
    end

    Bridge.Adapter = framework.adapter or key
end

local function validateInventory()
    local inventory = clean(Bridge.Config.Inventory ~= nil and Bridge.Config.Inventory or "default")
    inventory = Bridge.InventoryAliases[inventory] or inventory
    local framework = Bridge.Frameworks[Bridge.Framework or ""]
    if inventory == "default" and framework and framework.inventory then inventory = framework.inventory end
    Bridge.Inventory = inventory

    local definition = Bridge.Inventories[inventory]
    if not definition then
        Bridge.Inventory = "default"
        return Bridge.Log("warn", Lang.inventoryUnknown, inventory, sortedKeys(Bridge.Inventories))
    end

    if definition.resource and not exists(definition.resource) then
        Bridge.Inventory = "default"
        Bridge.Log("warn", Lang.inventoryResourceMissing, inventory)
    end
end

local function validateNotify()
    local notify = clean(Bridge.Config.Notify ~= nil and Bridge.Config.Notify or "default")
    notify = Bridge.NotifierAliases[notify] or notify
    Bridge.Notifier = notify

    local definition = Bridge.Notifiers[notify]
    if not definition then
        Bridge.Notifier = "default"
        return Bridge.Log("warn", Lang.notifyUnknown, notify, sortedKeys(Bridge.Notifiers))
    end

    if notify == "custom" and type(Bridge.Config.CustomNotify) ~= "function" then
        Bridge.Notifier = "default"
        return Bridge.Log("warn", Lang.notifyCustomMissing)
    end

    if definition.resource and not exists(definition.resource) then
        Bridge.Notifier = "default"
        Bridge.Log("warn", Lang.notifyResourceMissing, notify, definition.resource)
    end
end

validateLanguage()
validateFramework()
validateInventory()
validateNotify()

exports("GetBridge", function()
    return Bridge
end)

exports("IsReady", Bridge.IsReady)
