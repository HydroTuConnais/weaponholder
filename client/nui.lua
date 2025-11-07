-- client/nui.lua
-- Gestion de l'interface NUI et callbacks

-- Ouvre l'éditeur NUI
function OpenNUIEditor()
    if not EditingWeapon then
        lib.notify({
            title = 'Erreur',
            description = 'Aucune arme en édition',
            type = 'error'
        })
        return
    end

    local displayName = EditingWeapon:gsub('weapon_', ''):upper()

    -- Envoyer les données à la NUI
    SendNUIMessage({
        action = 'openEditor',
        weaponName = displayName,
        offset = {
            x = TempOffset.x,
            y = TempOffset.y,
            z = TempOffset.z
        },
        rotation = {
            x = TempRotation.x,
            y = TempRotation.y,
            z = TempRotation.z
        }
    })

    -- Activer le focus NUI
    SetNuiFocus(true, true)
end

-- Ferme l'éditeur NUI
function CloseNUIEditor()
    SendNUIMessage({
        action = 'closeEditor'
    })

    SetNuiFocus(false, false)
end

-- Callback: Mise à jour de la position (EN TEMPS RÉEL)
RegisterNUICallback('updatePosition', function(data, cb)
    if not EditorMode or not EditingWeapon then
        cb('ok')
        return
    end

    -- Mettre à jour la valeur
    if data.axis == 'x' then
        TempOffset.x = data.value
    elseif data.axis == 'y' then
        TempOffset.y = data.value
    elseif data.axis == 'z' then
        TempOffset.z = data.value
    end

    -- Mettre à jour la position de l'arme EN DIRECT
    UpdateWeaponPosition()

    cb('ok')
end)

-- Callback: Mise à jour de la rotation (EN TEMPS RÉEL)
RegisterNUICallback('updateRotation', function(data, cb)
    if not EditorMode or not EditingWeapon then
        cb('ok')
        return
    end

    -- Mettre à jour la valeur
    if data.axis == 'x' then
        TempRotation.x = data.value
    elseif data.axis == 'y' then
        TempRotation.y = data.value
    elseif data.axis == 'z' then
        TempRotation.z = data.value
    end

    -- Mettre à jour la position de l'arme EN DIRECT
    UpdateWeaponPosition()

    cb('ok')
end)

-- Callback: Sauvegarder la position
RegisterNUICallback('savePosition', function(data, cb)
    if EditorMode and EditingWeapon then
        StopEditingWeapon(true)
        lib.notify({
            title = 'Weapon Holder',
            description = 'Position sauvegardée!',
            type = 'success'
        })
    end

    CloseNUIEditor()
    cb('ok')
end)

-- Callback: Annuler l'édition
RegisterNUICallback('cancelEdit', function(data, cb)
    if EditingWeapon then
        RemoveWeaponProp(EditingWeapon)
        Wait(100)
        AttachWeaponToBack(EditingWeapon)
    end

    StopEditingWeapon(false)
    lib.notify({
        title = 'Weapon Holder',
        description = 'Édition annulée',
        type = 'info'
    })

    CloseNUIEditor()
    cb('ok')
end)

-- Callback: Fermer l'éditeur (ESC)
RegisterNUICallback('closeEditor', function(data, cb)
    if EditingWeapon then
        RemoveWeaponProp(EditingWeapon)
        Wait(100)
        AttachWeaponToBack(EditingWeapon)
    end

    StopEditingWeapon(false)
    CloseNUIEditor()

    cb('ok')
end)
