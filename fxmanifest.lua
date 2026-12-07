fx_version "cerulean"
game "gta5"
lua54 "yes"
version "2.0.0"
provide "BjornBridge"

author "Bjorn Ironside (bjorn_01)"
description "Discord: https://discord.gg/PJRRHQtavX"


ui_page "web/index.html"

shared_scripts {
    -- "@vrp/lib/utils.lua",           ----- Se utilizar vRP, vRPex ou Creative descomente esta linha. (If you use vRP, vRPex, or Creative, uncomment this line.)
    "config.lua",
    "locales/*.lua",
    "core/init.lua",
}

server_scripts {
    "@mysql-async/lib/MySQL.lua",
    "modules/callback/server.lua",
    "modules/database/server.lua",
    "modules/ui/server.lua",
    "core/items.lua",
    "framework/**/server.lua",
    "inventories/**/server.lua",
    "core/boot.lua",
    "core/version.lua",
}

client_scripts {
    "modules/callback/client.lua",
    "modules/ui/client.lua",
    "modules/items/client.lua",
    "modules/notify/client.lua",
    "framework/**/client.lua",
    "core/boot.lua",
}

files {
    "web/*.html",
    "web/*.css",
    "web/*.js",
    "modules/dui3d/*.lua",        ----- DUI 3D: incluído pelos scripts via "@BjornBridge/modules/dui3d/client.lua"
    "modules/dui3d/web/*.js",
}

dependencies {
    "/onesync",
    "mysql-async",
}