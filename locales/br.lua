Locales = Locales or {}

Locales["br"] = {
    promptTitle = "Prompt",
    requestTitle = "Pedido",
    inputLabel = "Preencha o campo abaixo",
    acceptTitle = "Aceitar",
    declineTitle = "Negar",

    bootSummary = "v%s | Framework: %s | Inventário: %s | Idioma: %s | Notify: %s | Banco: %s",
    bridgeFailed = "BjornBridge NÃO está pronto. Os scripts que dependem dele não vão funcionar até o config.lua ser corrigido.",
    languageUnknown = "Idioma \"%s\" não existe. Usando \"en\".",
    frameworkNotSet = "Framework não definida no config.lua.",
    frameworkUnknown = "Framework \"%s\" não existe. Valores válidos: %s",
    frameworkResourceMissing = "Framework \"%s\" configurada, mas o resource \"%s\" não foi encontrado (estado: %s).",
    frameworkStartsLater = "O resource \"%s\" ainda não iniciou. O Bridge vai usá-lo quando ele iniciar; para evitar este aviso, coloque ensure BjornBridge depois dele no server.cfg.",
    frameworkMarkerMismatch = "Framework configurada: \"%s\", mas o arquivo \"%s\" não existe na vrp. Confira se escolheu a versão certa no config.lua.",
    vrpLibNotLoaded = "@vrp/lib/utils.lua não foi carregada, descomente no fxmanifest, dê refresh e ensure!",
    inventoryUnknown = "Inventário \"%s\" não existe. Valores válidos: %s. Usando \"default\".",
    inventoryResourceMissing = "Inventário \"%s\" configurado, mas o resource não foi encontrado. Usando \"default\".",
    notifyUnknown = "Notify \"%s\" não existe. Valores válidos: %s. Usando \"default\".",
    notifyResourceMissing = "Notify \"%s\" configurado, mas o resource \"%s\" não foi encontrado. Usando \"default\".",
    notifyCustomMissing = "Notify \"custom\" configurado, mas CustomNotify não é uma função no config.lua. Usando \"default\".",
    missingFunctions = "O adaptador \"%s\" não definiu: %s. Verifique os erros acima no console.",
    functionUnavailable = "Bridge.Functions.%s foi chamada, mas o BjornBridge não está pronto.",
    notifyNoSource = "Notify chamado no servidor sem source, ignorado.",
    unsupportedFeature = "%s não é suportado com a configuração atual (%s).",
    callbackError = "Erro no callback \"%s\": %s",
    missingSqlDriver = "Nenhum driver MySQL detectado (oxmysql/mysql-async).",
    updateNewVersion = "Nova versão disponível: %s (atual: %s)",
    updateUpToDate = "Você está utilizando a versão mais recente (%s)",
    updateError = "Não foi possível verificar atualizações."
}
