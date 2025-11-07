fx_version 'cerulean'
game 'gta5'

author 'Hydro'
description 'Weapon Holder System with Real-Time NUI Editor'
version '2.1.0'

lua54 'yes'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}

dependencies {
    'ox_lib'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js'
}

client_scripts {
    'client/utils.lua',      -- Fonctions utilitaires
    'client/storage.lua',    -- Système de sauvegarde
    'client/backpack.lua',   -- Gestion sac à dos
    'client/weapons.lua',    -- Gestion des armes
    'client/editor.lua',     -- Éditeur de position
    'client/nui.lua',        -- Gestion NUI et callbacks
    'client/menu.lua',       -- Système de menus
    'client/events.lua',     -- Gestion des events
    'client/commands.lua',   -- Commandes
    'client/main.lua'        -- Point d'entrée principal (threads)
}
