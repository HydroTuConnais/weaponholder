-- client/commands.lua
-- Gestion des commandes

---------------------------------------------------------------
-- Weapon Position Editor Commands
---------------------------------------------------------------

-- Commande principale pour démarrer l'édition
RegisterCommand('wpedit', function(source, args)
    if #args < 1 then
        TriggerEvent('chat:addMessage', {
            color = {255, 255, 0},
            multiline = true,
            args = {"Weapon Holder", "Usage: /wpedit [nom_arme]\nExemple: /wpedit weapon_pistol"}
        })
        return
    end

    local weaponName = args[1]:lower()
    StartEditingWeapon(weaponName)
end, false)

-- Sauvegarder les modifications
RegisterCommand('wpsave', function()
    if not EditorMode then
        TriggerEvent('chat:addMessage', {
            color = {255, 0, 0},
            multiline = false,
            args = {"Weapon Holder", "Vous n'êtes pas en mode édition!"}
        })
        return
    end
    StopEditingWeapon(true)
end, false)

-- Annuler l'édition
RegisterCommand('wpcancel', function()
    if not EditorMode then
        TriggerEvent('chat:addMessage', {
            color = {255, 0, 0},
            multiline = false,
            args = {"Weapon Holder", "Vous n'êtes pas en mode édition!"}
        })
        return
    end

    -- Recharger l'arme avec sa position originale
    if EditingWeapon then
        RemoveWeaponProp(EditingWeapon)
        Wait(100)
        AttachWeaponToBack(EditingWeapon)
    end

    StopEditingWeapon(false)
end, false)

-- Ajustements de position X, Y, Z
RegisterCommand('wpx', function(source, args)
    if not EditorMode then
        TriggerEvent('chat:addMessage', {
            color = {255, 0, 0},
            multiline = false,
            args = {"Weapon Holder", "Vous devez d'abord utiliser /wpedit [arme]"}
        })
        return
    end

    if #args < 1 then
        TriggerEvent('chat:addMessage', {
            color = {255, 255, 0},
            multiline = false,
            args = {"Weapon Holder", "Usage: /wpx [valeur] - Ajuste la position X"}
        })
        return
    end

    local value = tonumber(args[1])
    if value then
        TempOffset.x = TempOffset.x + (value * AdjustmentStep)
        UpdateWeaponPosition()
    end
end, false)

RegisterCommand('wpy', function(source, args)
    if not EditorMode then
        TriggerEvent('chat:addMessage', {
            color = {255, 0, 0},
            multiline = false,
            args = {"Weapon Holder", "Vous devez d'abord utiliser /wpedit [arme]"}
        })
        return
    end

    if #args < 1 then
        TriggerEvent('chat:addMessage', {
            color = {255, 255, 0},
            multiline = false,
            args = {"Weapon Holder", "Usage: /wpy [valeur] - Ajuste la position Y"}
        })
        return
    end

    local value = tonumber(args[1])
    if value then
        TempOffset.y = TempOffset.y + (value * AdjustmentStep)
        UpdateWeaponPosition()
    end
end, false)

RegisterCommand('wpz', function(source, args)
    if not EditorMode then
        TriggerEvent('chat:addMessage', {
            color = {255, 0, 0},
            multiline = false,
            args = {"Weapon Holder", "Vous devez d'abord utiliser /wpedit [arme]"}
        })
        return
    end

    if #args < 1 then
        TriggerEvent('chat:addMessage', {
            color = {255, 255, 0},
            multiline = false,
            args = {"Weapon Holder", "Usage: /wpz [valeur] - Ajuste la position Z"}
        })
        return
    end

    local value = tonumber(args[1])
    if value then
        TempOffset.z = TempOffset.z + (value * AdjustmentStep)
        UpdateWeaponPosition()
    end
end, false)

-- Ajustements de rotation
RegisterCommand('wprx', function(source, args)
    if not EditorMode then
        TriggerEvent('chat:addMessage', {
            color = {255, 0, 0},
            multiline = false,
            args = {"Weapon Holder", "Vous devez d'abord utiliser /wpedit [arme]"}
        })
        return
    end

    if #args < 1 then
        TriggerEvent('chat:addMessage', {
            color = {255, 255, 0},
            multiline = false,
            args = {"Weapon Holder", "Usage: /wprx [valeur] - Ajuste la rotation X"}
        })
        return
    end

    local value = tonumber(args[1])
    if value then
        TempRotation.x = TempRotation.x + (value * RotationStep)
        UpdateWeaponPosition()
    end
end, false)

RegisterCommand('wpry', function(source, args)
    if not EditorMode then
        TriggerEvent('chat:addMessage', {
            color = {255, 0, 0},
            multiline = false,
            args = {"Weapon Holder", "Vous devez d'abord utiliser /wpedit [arme]"}
        })
        return
    end

    if #args < 1 then
        TriggerEvent('chat:addMessage', {
            color = {255, 255, 0},
            multiline = false,
            args = {"Weapon Holder", "Usage: /wpry [valeur] - Ajuste la rotation Y"}
        })
        return
    end

    local value = tonumber(args[1])
    if value then
        TempRotation.y = TempRotation.y + (value * RotationStep)
        UpdateWeaponPosition()
    end
end, false)

RegisterCommand('wprz', function(source, args)
    if not EditorMode then
        TriggerEvent('chat:addMessage', {
            color = {255, 0, 0},
            multiline = false,
            args = {"Weapon Holder", "Vous devez d'abord utiliser /wpedit [arme]"}
        })
        return
    end

    if #args < 1 then
        TriggerEvent('chat:addMessage', {
            color = {255, 255, 0},
            multiline = false,
            args = {"Weapon Holder", "Usage: /wprz [valeur] - Ajuste la rotation Z"}
        })
        return
    end

    local value = tonumber(args[1])
    if value then
        TempRotation.z = TempRotation.z + (value * RotationStep)
        UpdateWeaponPosition()
    end
end, false)

-- Réinitialiser la position d'une arme
RegisterCommand('wpreset', function(source, args)
    if #args < 1 then
        TriggerEvent('chat:addMessage', {
            color = {255, 255, 0},
            multiline = true,
            args = {"Weapon Holder", "Usage: /wpreset [nom_arme]\nExemple: /wpreset weapon_pistol"}
        })
        return
    end

    local weaponName = args[1]:lower()
    ResetWeaponPosition(weaponName)
end, false)

-- Afficher les valeurs actuelles
RegisterCommand('wpinfo', function()
    if not EditorMode then
        TriggerEvent('chat:addMessage', {
            color = {255, 0, 0},
            multiline = false,
            args = {"Weapon Holder", "Vous n'êtes pas en mode édition!"}
        })
        return
    end

    print('[^2Weapon Holder^7] ==================')
    print('^3Arme en édition:^7 ' .. EditingWeapon)
    print('')
    print('^3Position (Offset):^7')
    print('  X: ^2' .. string.format("%.3f", TempOffset.x) .. '^7')
    print('  Y: ^2' .. string.format("%.3f", TempOffset.y) .. '^7')
    print('  Z: ^2' .. string.format("%.3f", TempOffset.z) .. '^7')
    print('')
    print('^3Rotation:^7')
    print('  X: ^2' .. string.format("%.1f", TempRotation.x) .. '°^7')
    print('  Y: ^2' .. string.format("%.1f", TempRotation.y) .. '°^7')
    print('  Z: ^2' .. string.format("%.1f", TempRotation.z) .. '°^7')
    print('==================')
end, false)

-- Aide pour les commandes
RegisterCommand('wphelp', function()
    print('[^2Weapon Holder^7] ^3=== Commandes d\'édition ===^7')
    print('')
    print('^2Gestion:^7')
    print('  /wpedit [arme]  - Commencer l\'édition (ex: /wpedit weapon_pistol)')
    print('  /wpsave         - Sauvegarder les modifications')
    print('  /wpcancel       - Annuler et quitter l\'édition')
    print('  /wpreset [arme] - Réinitialiser la position d\'une arme')
    print('')
    print('^2Position (utilisez des valeurs positives ou négatives):^7')
    print('  /wpx [valeur]   - Ajuster X (gauche/droite)')
    print('  /wpy [valeur]   - Ajuster Y (avant/arrière)')
    print('  /wpz [valeur]   - Ajuster Z (haut/bas)')
    print('')
    print('^2Rotation (en degrés):^7')
    print('  /wprx [valeur]  - Rotation X (pitch)')
    print('  /wpry [valeur]  - Rotation Y (yaw)')
    print('  /wprz [valeur]  - Rotation Z (roll)')
    print('')
    print('^2Info:^7')
    print('  /wpinfo         - Afficher les valeurs actuelles')
    print('  /wplist         - Lister les positions personnalisées')
    print('')
    print('^3Exemple d\'utilisation:^7')
    print('  /wpedit weapon_pistol')
    print('  /wpx 5   (déplace de 0.05 vers la droite)')
    print('  /wpy -10 (déplace de 0.10 vers l\'arrière)')
    print('  /wprz 45 (rotation de 45 degrés)')
    print('  /wpsave')
end, false)

-- Lister les armes avec positions personnalisées
RegisterCommand('wplist', function()
    if GetTableSize(CustomPositions) == 0 then
        TriggerEvent('chat:addMessage', {
            color = {255, 165, 0},
            multiline = false,
            args = {"Weapon Holder", "Aucune position personnalisée sauvegardée"}
        })
        return
    end

    print('[^2Weapon Holder^7] ^3Positions personnalisées:^7')
    for weaponName in pairs(CustomPositions) do
        print('  - ^2' .. weaponName .. '^7')
    end
end, false)

-- Commande principale pour ouvrir le menu
RegisterCommand('wpmenu', function()
    OpenMainMenu()
end, false)

---------------------------------------------------------------
-- Debug Commands
---------------------------------------------------------------

RegisterCommand('reloadweaponholder', function()
    RemoveAllWeaponProps()
    CurrentWeaponHash = nil
    LastInventoryWeapons = {}
    IsWearingBackpack = false
    LoadCustomPositions()
    Wait(500)
    SyncWeaponsWithInventory()
    DebugPrint('^2Rechargé avec succès^7')
end, false)

RegisterCommand('weaponholderdebug', function()
    Config.Debug = not Config.Debug
    print('[^2Weapon Holder^7] Debug ' .. (Config.Debug and '^2activé^7' or '^1désactivé^7'))
end, false)

RegisterCommand('weaponholderlist', function()
    print('[^2Weapon Holder^7] ==================')
    print('Arme en main: ' .. tostring(CurrentWeaponHash or 'aucune'))
    print('Props actifs:')
    for weaponName, propData in pairs(WeaponProps) do
        local exists = DoesEntityExist(propData.entity)
        print('  - ' .. weaponName .. ' (existe: ' .. tostring(exists) .. ')')
    end
    print('==================')
end, false)

RegisterCommand('testbackpack', function()
    local ped = PlayerPedId()
    local drawable = GetPedDrawableVariation(ped, 5)
    local texture = GetPedTextureVariation(ped, 5)

    print('[^2Weapon Holder^7] ==================')
    print('^3Drawable Actuel:^7')
    print('  Component 5 (Bag): Drawable ^2' .. drawable .. '^7, Texture ^2' .. texture .. '^7')
    print('')
    print('  Configuré dans la liste: ' .. (Config.BackpackDrawables[drawable] and '^2OUI^7' or '^1NON^7'))
    print('')
    print('^3État:^7')
    print('  Sac détecté: ' .. (IsWearingBackpack and '^2OUI^7' or '^1NON^7'))
    print('==================')
    print('')
    print('^3Pour ajouter ce drawable:^7')
    print('  Config.BackpackDrawables[' .. drawable .. '] = true')
end, false)

RegisterCommand('listallitems', function(source, args)
    local searchTerm = args[1] and args[1]:lower() or nil
    local items = QBCore.Shared.Items
    local count = 0

    print('[^2Weapon Holder^7] ==================')
    if searchTerm then
        print('^3Recherche pour: "' .. searchTerm .. '"^7')
    else
        print('^3Liste de tous les items^7')
    end
    print('')

    for itemName, itemData in pairs(items) do
        if not searchTerm or itemName:lower():find(searchTerm) or (itemData.label and itemData.label:lower():find(searchTerm)) then
            count = count + 1
            print('^2' .. itemName .. '^7 - ' .. (itemData.label or 'N/A'))
        end
    end

    print('')
    print('^3Total: ' .. count .. ' items^7')
    print('==================')
    print('')
    print('^3Exemples:^7')
    print('  /listallitems bag    - Recherche "bag"')
    print('  /listallitems sac    - Recherche "sac"')
    print('  /listallitems weapon - Recherche "weapon"')
end, false)
