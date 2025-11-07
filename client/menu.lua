-- client/menu.lua
-- Système de menus OX_LIB avec sliders

-- Menu principal
function OpenMainMenu()
    lib.registerContext({
        id = 'weaponholder_main',
        title = '🔫 Weapon Holder Menu',
        options = {
            {
                title = '✏️ Éditer une arme',
                description = 'Modifier la position d\'une arme sur votre personnage',
                icon = 'pen-to-square',
                onSelect = function()
                    OpenWeaponSelectionMenu()
                end
            },
            {
                title = '📋 Mes positions personnalisées',
                description = 'Voir et gérer vos positions sauvegardées',
                icon = 'list',
                onSelect = function()
                    OpenCustomPositionsMenu()
                end
            },
            {
                title = '🔄 Recharger les armes',
                description = 'Resynchroniser toutes les armes',
                icon = 'rotate',
                onSelect = function()
                    RemoveAllWeaponProps()
                    CurrentWeaponHash = nil
                    LastInventoryWeapons = {}
                    IsWearingBackpack = false
                    LoadCustomPositions()
                    Wait(500)
                    SyncWeaponsWithInventory()
                    lib.notify({
                        title = 'Weapon Holder',
                        description = 'Armes rechargées avec succès',
                        type = 'success'
                    })
                end
            },
            {
                title = 'ℹ️ Aide',
                description = 'Afficher l\'aide et les commandes',
                icon = 'circle-info',
                onSelect = function()
                    OpenHelpMenu()
                end
            }
        }
    })
    lib.showContext('weaponholder_main')
end

-- Menu de sélection d'armes
function OpenWeaponSelectionMenu()
    local options = {}

    -- Récupérer les armes dans l'inventaire
    local hasWeapons = false
    for weaponName in pairs(LastInventoryWeapons) do
        hasWeapons = true
        local displayName = weaponName:gsub('weapon_', ''):upper()
        local hasCustom = CustomPositions[weaponName] ~= nil

        table.insert(options, {
            title = displayName,
            description = hasCustom and '✅ Position personnalisée' or '📍 Position par défaut',
            icon = 'gun',
            onSelect = function()
                StartEditingWeapon(weaponName)
                Wait(500)
                OpenEditMenu()
            end
        })
    end

    if not hasWeapons then
        table.insert(options, {
            title = 'Aucune arme',
            description = 'Vous n\'avez pas d\'armes dans votre inventaire',
            icon = 'circle-xmark',
            disabled = true
        })
    end

    table.insert(options, {
        title = '🔙 Retour',
        icon = 'arrow-left',
        onSelect = function()
            OpenMainMenu()
        end
    })

    lib.registerContext({
        id = 'weaponholder_selection',
        title = '🔫 Sélectionner une arme',
        menu = 'weaponholder_main',
        options = options
    })
    lib.showContext('weaponholder_selection')
end

-- Menu d'édition avec sliders
function OpenEditMenu()
    if not EditorMode or not EditingWeapon then
        lib.notify({
            title = 'Erreur',
            description = 'Aucune arme en édition',
            type = 'error'
        })
        return
    end

    local displayName = EditingWeapon:gsub('weapon_', ''):upper()

    lib.registerContext({
        id = 'weaponholder_edit',
        title = '✏️ Édition: ' .. displayName,
        options = {
            {
                title = '📍 Ajuster la Position',
                description = 'X: ' ..
                string.format("%.3f", TempOffset.x) ..
                ' | Y: ' .. string.format("%.3f", TempOffset.y) .. ' | Z: ' .. string.format("%.3f", TempOffset.z),
                icon = 'arrows-up-down-left-right',
                onSelect = function()
                    OpenPositionSliders()
                end
            },
            {
                title = '🔄 Ajuster la Rotation',
                description = 'X: ' ..
                string.format("%.1f°", TempRotation.x) ..
                ' | Y: ' .. string.format("%.1f°", TempRotation.y) .. ' | Z: ' .. string.format("%.1f°", TempRotation.z),
                icon = 'rotate',
                onSelect = function()
                    OpenRotationSliders()
                end
            },
            {
                title = '💾 Sauvegarder',
                description = 'Enregistrer les modifications',
                icon = 'floppy-disk',
                onSelect = function()
                    StopEditingWeapon(true)
                    lib.notify({
                        title = 'Weapon Holder',
                        description = 'Position sauvegardée!',
                        type = 'success'
                    })
                    OpenMainMenu()
                end
            },
            {
                title = '❌ Annuler',
                description = 'Annuler les modifications',
                icon = 'xmark',
                onSelect = function()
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
                    OpenMainMenu()
                end
            }
        }
    })
    lib.showContext('weaponholder_edit')
end

-- Sliders pour la position avec mise à jour en temps réel
function OpenPositionSliders()
    local input = lib.inputDialog('📍 Ajuster la Position', {
        {
            type = 'slider',
            label = 'Position X (Gauche ← → Droite)',
            default = math.floor((TempOffset.x + 0.5) * 100),
            min = 0,
            max = 100,
            step = 1
        },
        {
            type = 'slider',
            label = 'Position Y (Arrière ← → Avant)',
            default = math.floor((TempOffset.y + 0.5) * 100),
            min = 0,
            max = 100,
            step = 1
        },
        {
            type = 'slider',
            label = 'Position Z (Bas ← → Haut)',
            default = math.floor((TempOffset.z + 0.5) * 100),
            min = 0,
            max = 100,
            step = 1
        }
    })

    if input then
        -- Convertir les valeurs de 0-100 en -0.5 à 0.5
        TempOffset.x = (input[1] / 100) - 0.5
        TempOffset.y = (input[2] / 100) - 0.5
        TempOffset.z = (input[3] / 100) - 0.5

        UpdateWeaponPosition()

        lib.notify({
            title = 'Position mise à jour',
            description = string.format('X: %.3f | Y: %.3f | Z: %.3f', TempOffset.x, TempOffset.y, TempOffset.z),
            type = 'info'
        })

        Wait(100)
        OpenEditMenu()
    else
        OpenEditMenu()
    end
end

-- Sliders pour la rotation avec mise à jour en temps réel
function OpenRotationSliders()
    local input = lib.inputDialog('🔄 Ajuster la Rotation', {
        {
            type = 'slider',
            label = 'Rotation X - Pitch (Inclinaison)',
            default = math.floor(TempRotation.x + 180),
            min = 0,
            max = 360,
            step = 1
        },
        {
            type = 'slider',
            label = 'Rotation Y - Yaw (Gauche/Droite)',
            default = math.floor(TempRotation.y + 180),
            min = 0,
            max = 360,
            step = 1
        },
        {
            type = 'slider',
            label = 'Rotation Z - Roll (Roulis)',
            default = math.floor(TempRotation.z + 180),
            min = 0,
            max = 360,
            step = 1
        }
    })

    if input then
        -- Convertir les valeurs de 0-360 en -180 à 180
        TempRotation.x = input[1] - 180
        TempRotation.y = input[2] - 180
        TempRotation.z = input[3] - 180

        UpdateWeaponPosition()

        lib.notify({
            title = 'Rotation mise à jour',
            description = string.format('X: %.1f° | Y: %.1f° | Z: %.1f°', TempRotation.x, TempRotation.y, TempRotation.z),
            type = 'info'
        })

        Wait(100)
        OpenEditMenu()
    else
        OpenEditMenu()
    end
end

-- Menu des positions personnalisées
function OpenCustomPositionsMenu()
    local options = {}

    if GetTableSize(CustomPositions) == 0 then
        table.insert(options, {
            title = 'Aucune position personnalisée',
            description = 'Vous n\'avez pas encore sauvegardé de positions',
            icon = 'circle-info',
            disabled = true
        })
    else
        for weaponName in pairs(CustomPositions) do
            local displayName = weaponName:gsub('weapon_', ''):upper()
            table.insert(options, {
                title = displayName,
                description = 'Cliquer pour réinitialiser',
                icon = 'gun',
                onSelect = function()
                    OpenConfirmResetMenu(weaponName)
                end
            })
        end
    end

    table.insert(options, {
        title = '🔙 Retour',
        icon = 'arrow-left',
        onSelect = function()
            OpenMainMenu()
        end
    })

    lib.registerContext({
        id = 'weaponholder_custom',
        title = '📋 Positions Personnalisées',
        menu = 'weaponholder_main',
        options = options
    })
    lib.showContext('weaponholder_custom')
end

-- Menu de confirmation de réinitialisation
function OpenConfirmResetMenu(weaponName)
    local displayName = weaponName:gsub('weapon_', ''):upper()

    local alert = lib.alertDialog({
        header = '⚠️ Confirmation',
        content = 'Voulez-vous réinitialiser la position de **' .. displayName .. '** ?',
        centered = true,
        cancel = true,
        labels = {
            confirm = 'Oui, réinitialiser',
            cancel = 'Non, annuler'
        }
    })

    if alert == 'confirm' then
        ResetWeaponPosition(weaponName)
        lib.notify({
            title = 'Weapon Holder',
            description = 'Position réinitialisée: ' .. displayName,
            type = 'success'
        })
    end

    OpenCustomPositionsMenu()
end

-- Menu d'aide
function OpenHelpMenu()
    lib.registerContext({
        id = 'weaponholder_help',
        title = 'ℹ️ Aide',
        menu = 'weaponholder_main',
        options = {
            {
                title = '📖 Comment ça marche?',
                description =
                '1. Sélectionnez une arme à éditer\n2. Ajustez position et rotation avec les sliders\n3. Sauvegardez vos modifications',
                icon = 'book',
                disabled = true
            },
            {
                title = '💡 Axes de position',
                description = 'X = Gauche/Droite | Y = Avant/Arrière | Z = Haut/Bas',
                icon = 'lightbulb',
                disabled = true
            },
            {
                title = '🔄 Axes de rotation',
                description = 'X = Pitch (inclinaison) | Y = Yaw (rotation) | Z = Roll (roulis)',
                icon = 'rotate',
                disabled = true
            },
            {
                title = '⌨️ Commande menu',
                description = '/wpmenu - Ouvrir ce menu',
                icon = 'keyboard',
                disabled = true
            },
            {
                title = '🔙 Retour',
                icon = 'arrow-left',
                onSelect = function()
                    OpenMainMenu()
                end
            }
        }
    })
    lib.showContext('weaponholder_help')
end
