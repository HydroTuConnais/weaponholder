-- client/editor.lua
-- Système d'édition des positions d'armes

-- Variables partagées (déclarées dans main.lua)
EditorMode = EditorMode or false
EditingWeapon = EditingWeapon or nil
TempOffset = TempOffset or {x = 0.0, y = 0.0, z = 0.0}
TempRotation = TempRotation or {x = 0.0, y = 0.0, z = 0.0}
AdjustmentStep = AdjustmentStep or 0.01
RotationStep = RotationStep or 1.0

-- Met à jour la position de l'arme en édition
function UpdateWeaponPosition()
    if not EditingWeapon or not WeaponProps[EditingWeapon] then return end

    local ped = PlayerPedId()
    local propData = WeaponProps[EditingWeapon]

    if DoesEntityExist(propData.entity) then
        DetachEntity(propData.entity, true, false)

        AttachEntityToEntity(
            propData.entity,
            ped,
            GetPedBoneIndex(ped, propData.data.bone),
            TempOffset.x,
            TempOffset.y,
            TempOffset.z,
            TempRotation.x,
            TempRotation.y,
            TempRotation.z,
            false,
            false,
            false,
            false,
            2,
            true
        )
    end
end

-- Démarre l'édition d'une arme
function StartEditingWeapon(weaponName)
    if not Config.WeaponModels[weaponName] then
        TriggerEvent('chat:addMessage', {
            color = {255, 0, 0},
            multiline = false,
            args = {"Weapon Holder", "Cette arme n'existe pas dans la config!"}
        })
        return
    end

    -- Vérifier si le joueur possède l'arme
    local hasWeapon = false
    for name in pairs(LastInventoryWeapons) do
        if name == weaponName then
            hasWeapon = true
            break
        end
    end

    if not hasWeapon then
        TriggerEvent('chat:addMessage', {
            color = {255, 165, 0},
            multiline = false,
            args = {"Weapon Holder", "Vous devez avoir cette arme dans votre inventaire!"}
        })
        return
    end

    EditorMode = true
    EditingWeapon = weaponName

    -- Charger les positions existantes ou par défaut
    local currentPos = GetWeaponPosition(weaponName)
    TempOffset = {x = currentPos.offset.x, y = currentPos.offset.y, z = currentPos.offset.z}
    TempRotation = {x = currentPos.rotation.x, y = currentPos.rotation.y, z = currentPos.rotation.z}

    -- S'assurer que l'arme est attachée
    if not WeaponProps[weaponName] then
        AttachWeaponToBack(weaponName)
        Wait(500)
    end

    TriggerEvent('chat:addMessage', {
        color = {0, 255, 0},
        multiline = true,
        args = {"Weapon Holder", "Mode édition activé pour: " .. weaponName .. "\nUtilisez le menu pour ajuster la position"}
    })
end

-- Arrête l'édition d'une arme
function StopEditingWeapon(save)
    if not EditorMode then return end

    if save and EditingWeapon then
        -- Copier la configuration de base
        local baseConfig = Config.WeaponModels[EditingWeapon]
        CustomPositions[EditingWeapon] = {
            model = baseConfig.model,
            bone = baseConfig.bone,
            slot = baseConfig.slot,
            offset = {x = TempOffset.x, y = TempOffset.y, z = TempOffset.z},
            rotation = {x = TempRotation.x, y = TempRotation.y, z = TempRotation.z}
        }

        SaveCustomPositions()

        TriggerEvent('chat:addMessage', {
            color = {0, 255, 0},
            multiline = false,
            args = {"Weapon Holder", "Position sauvegardée pour: " .. EditingWeapon}
        })
    else
        TriggerEvent('chat:addMessage', {
            color = {255, 165, 0},
            multiline = false,
            args = {"Weapon Holder", "Édition annulée"}
        })
    end

    EditorMode = false
    EditingWeapon = nil
end

-- Ajuste une valeur de position ou rotation
function AdjustValue(axis, type, amount)
    if type == 'position' then
        local value = amount * AdjustmentStep
        if axis == 'x' then
            TempOffset.x = TempOffset.x + value
        elseif axis == 'y' then
            TempOffset.y = TempOffset.y + value
        else
            TempOffset.z = TempOffset.z + value
        end
    else
        local value = amount * RotationStep
        if axis == 'x' then
            TempRotation.x = TempRotation.x + value
        elseif axis == 'y' then
            TempRotation.y = TempRotation.y + value
        else
            TempRotation.z = TempRotation.z + value
        end
    end

    UpdateWeaponPosition()
end
