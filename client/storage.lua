-- client/storage.lua
-- Système de sauvegarde et chargement des positions personnalisées

-- Variables partagées (déclarées dans main.lua)
CustomPositions = CustomPositions or {}

-- Sauvegarde les positions personnalisées
function SaveCustomPositions()
    local data = json.encode(CustomPositions)
    SetResourceKvp('weaponholder_positions', data)
    DebugPrint('^2Positions personnalisées sauvegardées^7')
    return true
end

-- Charge les positions personnalisées
function LoadCustomPositions()
    local data = GetResourceKvpString('weaponholder_positions')
    if data then
        CustomPositions = json.decode(data) or {}
        DebugPrint('^2Positions personnalisées chargées: ' .. GetTableSize(CustomPositions) .. ' armes^7')
        return true
    end
    DebugPrint('^3Aucune position personnalisée trouvée^7')
    return false
end

-- Récupère la position d'une arme (personnalisée ou par défaut)
function GetWeaponPosition(weaponName)
    -- Priorité aux positions personnalisées
    if CustomPositions[weaponName] then
        return CustomPositions[weaponName]
    end
    -- Sinon, utiliser la config par défaut
    if Config.WeaponModels[weaponName] then
        return Config.WeaponModels[weaponName]
    end
    return nil
end

-- Réinitialise la position d'une arme
function ResetWeaponPosition(weaponName)
    if CustomPositions[weaponName] then
        CustomPositions[weaponName] = nil
        SaveCustomPositions()

        -- Recharger l'arme avec la position par défaut
        RemoveWeaponProp(weaponName)
        Wait(100)
        AttachWeaponToBack(weaponName)

        TriggerEvent('chat:addMessage', {
            color = {0, 255, 0},
            multiline = false,
            args = {"Weapon Holder", "Position réinitialisée pour: " .. weaponName}
        })
        return true
    else
        TriggerEvent('chat:addMessage', {
            color = {255, 165, 0},
            multiline = false,
            args = {"Weapon Holder", "Aucune position personnalisée pour: " .. weaponName}
        })
        return false
    end
end
