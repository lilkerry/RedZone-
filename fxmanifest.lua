fx_version 'cerulean'
game 'gta5'

author 'KERRYGAMER'
description 'Realistic Red Zone System for FiveM - QBCore/QBX'
version '1.0.0'

shared_scripts {
    'shared/config.lua',
    '@qb-core/shared/locale.lua',
}

client_scripts {
    'client/client.lua',
    'client/effects.lua',
    'client/utils.lua',
}

server_scripts {
    'server/server.lua',
    'server/logs.lua',
}

lua54 'yes'
