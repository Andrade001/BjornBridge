local function semverToNumber(v)
    v = tostring(v or ""):gsub("^v", "")
    local major, minor, patch = v:match("^(%d+)%.(%d+)%.(%d+)")
    if not major then return nil end
    return (tonumber(major) * 1000000) + (tonumber(minor) * 1000) + tonumber(patch)
end

if not Bridge.Config.UpdateCheck then return end

PerformHttpRequest("https://api.github.com/repos/Andrade001/BjornBridge/releases/latest", function(status, body)
    local data = status == 200 and body and json.decode(body)
    local latestTag = data and data.tag_name
    local latest, current = semverToNumber(latestTag), semverToNumber(Bridge.Version)

    if not latest or not current then return Bridge.Log("warn", Lang.updateError) end

    if latest > current then
        Bridge.Log("warn", Lang.updateNewVersion, latestTag, Bridge.Version)
    else
        Bridge.Log("info", Lang.updateUpToDate, Bridge.Version)
    end
end, "GET", "", { ["User-Agent"] = "BjornBridge" })
