BridgeConfig = {

    ["UpdateCheck"] = true,     ----- Verifica atualizações ao iniciar. (Enable update check.)
    ["Debug"] = false,          ----- Mostra logs extras no console. (Show extra console logs.)
    ["Language"] = "br",        ----- br | en | es
    ["Framework"] = "vrpex",    ----- vrp | vrpex | creativev5 | creativev6 | creativeNetwork | creativeEnchanted | esx | qbcore | qbox | tnet
    ["Inventory"] = "default",  ----- default | ox_inventory | qs-inventory | ps-inventory | codem-inventory | core_inventory | ak47_inventory | origen_inventory | tgiann-inventory | jaksam_inventory
    ["Notify"] = "default",     ----- default (notify da framework) | ox_lib | okokNotify | mythic_notify | codem-notification | 17mov | gs-notify | native | custom
    ["ItemImagePath"] = "",     ----- Opcional, imagem dos itens para as NUIs, ex.: "nui://vrp_inventory/web/images/%s.png" (vazio = padrão do inventário)

    ["Keys"] = {

        ["RequestAccept"] =  "Y",
        ["RequestDecline"] = "N",

    },

    ----- Usado com ["Notify"] = "custom". Roda no client. type: success | error | warning | info
    ----- (Used with ["Notify"] = "custom". Runs on the client.)
    ["CustomNotify"] = function(type, message, duration)
        TriggerEvent("Notify", type, message, duration)
    end,
}