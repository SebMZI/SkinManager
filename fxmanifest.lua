fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'SMZI (Anrazzi) / MY (Mylano.) - FiveM'
description 'Skin Manager for ESX, QBCore, Custom'
version '1.0.0'

shared_scripts {
    "shared/utils.lua",
    "config.lua",
    "locales/*.lua",
}

client_script "client/main.lua"

server_scripts {
    "@oxmysql/lib/MySQL.lua",
    "server/main.lua"
}

escrow_ignore {
    "client/main.lua",
    "server/main.lua",
    "shared/utils.lua",
    "config.lua",
    "locales/*.lua"
}