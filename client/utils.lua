-- client/utils.lua
-- Fonctions utilitaires

-- Fonction de débogage
function DebugPrint(message)
    if Config.Debug then
        print('[^2Weapon Holder^7] ' .. message)
    end
end

-- Fonction pour obtenir la taille d'une table
function GetTableSize(t)
    local count = 0
    for _ in pairs(t) do
        count = count + 1
    end
    return count
end
