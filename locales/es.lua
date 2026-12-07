Locales = Locales or {}

Locales["es"] = {
    promptTitle = "Indicador",
    requestTitle = "Solicitud",
    inputLabel = "Complete el campo abajo",
    acceptTitle = "Aceptar",
    declineTitle = "Rechazar",

    bootSummary = "v%s | Framework: %s | Inventario: %s | Idioma: %s | Notify: %s | Base de datos: %s",
    bridgeFailed = "BjornBridge NO está listo. Los scripts que dependen de él no funcionarán hasta corregir el config.lua.",
    languageUnknown = "El idioma \"%s\" no existe. Usando \"en\".",
    frameworkNotSet = "Framework no definida en el config.lua.",
    frameworkUnknown = "La framework \"%s\" no existe. Valores válidos: %s",
    frameworkResourceMissing = "Framework \"%s\" configurada, pero el resource \"%s\" no fue encontrado (estado: %s).",
    frameworkStartsLater = "El resource \"%s\" aún no ha iniciado. El Bridge lo usará cuando inicie; para evitar este aviso, pon ensure BjornBridge después de él en el server.cfg.",
    frameworkMarkerMismatch = "Framework configurada: \"%s\", pero el archivo \"%s\" no existe en vrp. Revisa si elegiste la versión correcta en el config.lua.",
    vrpLibNotLoaded = "@vrp/lib/utils.lua no se cargó. Descoméntala en el fxmanifest y luego ejecuta refresh y ensure.",
    inventoryUnknown = "El inventario \"%s\" no existe. Valores válidos: %s. Usando \"default\".",
    inventoryResourceMissing = "Inventario \"%s\" configurado, pero su resource no fue encontrado. Usando \"default\".",
    notifyUnknown = "El notify \"%s\" no existe. Valores válidos: %s. Usando \"default\".",
    notifyResourceMissing = "Notify \"%s\" configurado, pero el resource \"%s\" no fue encontrado. Usando \"default\".",
    notifyCustomMissing = "Notify \"custom\" configurado, pero CustomNotify no es una función en el config.lua. Usando \"default\".",
    missingFunctions = "El adaptador \"%s\" no definió: %s. Revisa los errores de arriba en la consola.",
    functionUnavailable = "Se llamó a Bridge.Functions.%s, pero BjornBridge no está listo.",
    notifyNoSource = "Notify llamado en el servidor sin source, ignorado.",
    unsupportedFeature = "%s no es compatible con la configuración actual (%s).",
    callbackError = "Error en el callback \"%s\": %s",
    missingSqlDriver = "No se detectó un driver MySQL (oxmysql/mysql-async).",
    updateNewVersion = "Nueva versión disponible: %s (actual: %s)",
    updateUpToDate = "Estás usando la última versión (%s)",
    updateError = "No se pudo verificar actualizaciones."
}
