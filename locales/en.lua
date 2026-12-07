Locales = Locales or {}

Locales["en"] = {
    promptTitle = "Prompt",
    requestTitle = "Request",
    inputLabel = "Fill in the field below",
    acceptTitle = "Accept",
    declineTitle = "Decline",

    bootSummary = "v%s | Framework: %s | Inventory: %s | Language: %s | Notify: %s | Database: %s",
    bridgeFailed = "BjornBridge is NOT ready. Scripts that depend on it will not work until config.lua is fixed.",
    languageUnknown = "Language \"%s\" does not exist. Using \"en\".",
    frameworkNotSet = "Framework not defined in config.lua.",
    frameworkUnknown = "Framework \"%s\" does not exist. Valid values: %s",
    frameworkResourceMissing = "Framework \"%s\" is configured, but resource \"%s\" was not found (state: %s).",
    frameworkStartsLater = "Resource \"%s\" has not started yet. The Bridge will use it once it starts; to avoid this warning, put ensure BjornBridge after it in server.cfg.",
    frameworkMarkerMismatch = "Configured framework: \"%s\", but file \"%s\" does not exist in vrp. Check that you picked the right version in config.lua.",
    vrpLibNotLoaded = "@vrp/lib/utils.lua was not loaded. Uncomment it in the fxmanifest and then refresh and ensure!",
    inventoryUnknown = "Inventory \"%s\" does not exist. Valid values: %s. Using \"default\".",
    inventoryResourceMissing = "Inventory \"%s\" is configured, but its resource was not found. Using \"default\".",
    notifyUnknown = "Notify \"%s\" does not exist. Valid values: %s. Using \"default\".",
    notifyResourceMissing = "Notify \"%s\" is configured, but resource \"%s\" was not found. Using \"default\".",
    notifyCustomMissing = "Notify \"custom\" is configured, but CustomNotify is not a function in config.lua. Using \"default\".",
    missingFunctions = "Adapter \"%s\" did not define: %s. Check the errors above in the console.",
    functionUnavailable = "Bridge.Functions.%s was called, but BjornBridge is not ready.",
    notifyNoSource = "Server Notify called without a source, ignored.",
    unsupportedFeature = "%s is not supported with the current setup (%s).",
    callbackError = "Error in callback \"%s\": %s",
    missingSqlDriver = "No MySQL driver detected (oxmysql/mysql-async).",
    updateNewVersion = "New version available: %s (current: %s)",
    updateUpToDate = "You are using the latest version (%s)",
    updateError = "Could not check for updates."
}
