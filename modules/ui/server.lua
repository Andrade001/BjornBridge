---@diagnostic disable: duplicate-set-field
-- Shared defaults for every framework. An adapter can override them (tnet does).

function Bridge.Functions.Prompt(source, message, placeholder, timeoutSeconds)
    local timeoutMs = (timeoutSeconds or 120) * 1000
    local text = Bridge.Callback.AwaitClient(source, "BjornBridge:prompt", timeoutMs, message, placeholder or "", timeoutMs)
    if type(text) == "string" then
        text = text:gsub("^%s*(.-)%s*$", "%1")
        if text == "" then return nil end
        return text
    end
    return nil
end

function Bridge.Functions.Request(source, message, timeoutSeconds)
    local timeoutMs = ((timeoutSeconds or 30) * 1000)
    local accepted = Bridge.Callback.AwaitClient(source, "BjornBridge:request", timeoutMs, message, timeoutMs)
    return accepted == true
end
