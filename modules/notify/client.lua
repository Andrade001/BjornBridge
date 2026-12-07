-- Notify providers (client). core/boot.lua swaps Bridge.Functions.Notify for the configured one.

local DEFAULT_DURATION = 5000
local mythicTypes = { success = "success", error = "error", warning = "inform", info = "inform" }
local nativeColors = { success = "~g~", error = "~r~", warning = "~y~", info = "~b~" }

-- Every provider receives the standard type (success | error | warning | info).
Bridge.NotifyProviders = {
    ox_lib = function(kind, message, duration)
        exports["ox_lib"]:notify({ description = message, type = kind == "info" and "inform" or kind, duration = duration })
    end,

    okoknotify = function(kind, message, duration)
        exports["okokNotify"]:Alert("", message, duration, kind, false)
    end,

    mythic_notify = function(kind, message, duration)
        exports["mythic_notify"]:DoHudText(mythicTypes[kind], message, { length = duration })
    end,

    ["codem-notification"] = function(kind, message, duration)
        TriggerEvent("codem-notification:Create", message, kind, nil, duration)
    end,

    ["17mov"] = function(kind, message)
        exports["17mov_Hud"]:ShowNotification(message, kind)
    end,

    ["gs-notify"] = function(kind, message, duration)
        exports["gs-notify"]:Notify(nil, { type = kind, message = message, duration = duration })
    end,

    native = function(kind, message)
        BeginTextCommandThefeedPost("STRING")
        AddTextComponentSubstringPlayerName(nativeColors[kind] .. message)
        EndTextCommandThefeedPostTicker(false, true)
    end,

    custom = function(kind, message, duration)
        Bridge.Config.CustomNotify(kind, message, duration)
    end,
}

function Bridge.ShowNotify(kind, message, duration)
    local provider = Bridge.NotifyProviders[Bridge.Notifier]
    local ok, err = pcall(provider, Bridge.NotifyType(kind), tostring(message), tonumber(duration) or DEFAULT_DURATION)
    if not ok then Bridge.Log("error", "Notify (%s): %s", Bridge.Notifier, tostring(err)) end
end

-- Server -> client notify (only the server can trigger net events to a client).
RegisterNetEvent("BjornBridge:notify", function(kind, message, duration)
    Bridge.Functions.Notify(kind, message, duration)
end)
