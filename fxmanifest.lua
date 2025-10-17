fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'SMZI (Anrazzi) / MY (Mylano.) - FiveM'
description 'Skin Manager for ESX, QBCore, Custom'
version '1.0.0'

shared_scripts {
    "config.lua",
    "locales/*.lua",
    "shared/utils.lua",
}

client_script "client/main.lua",

server_scripts {
    "@oxmysql/lib/MySQL.lua",
    "server/main.lua"
}

