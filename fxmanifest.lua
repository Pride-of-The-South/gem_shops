fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'gem_shops'
author 'GoPostal / GEM Dev'
description 'EWE-Inventory-styled shop system across all 45 GTA V store locations with gem_interaction prompts, gem_robbery integration, and ewe-inventory checkout'
version '1.0.0'

ui_page 'web/index.html'

files {
    'web/index.html',
    'web/style.css',
    'web/app.js',
    'web/inter.woff2',
    'web/LICENSE-inter.txt',
    'web/images/*.svg',
}

dependencies {
    'gem_interaction',
}

shared_scripts {
    'config.lua',
    'clothing_catalogue.lua',
}

server_scripts {
    'server/main.lua',
    'server/outfits.lua',
    'server/clothing.lua',
}

client_scripts {
    'client/main.lua',
    'client/outfits.lua',
    'client/clothing.lua',
}
