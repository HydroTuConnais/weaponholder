-- client.lua
local QBCore = exports['qb-core']:GetCoreObject()
local weaponProps = {}
local currentWeaponHash = nil
local lastInventoryWeapons = {}
local isWearingBackpack = false

---------------------------------------------------------------
-- Weapon Position Editor System
---------------------------------------------------------------
local editorMode = false
local editingWeapon = nil
local customPositions = {}
local tempOffset = {x = 0.0, y = 0.0, z = 0.0}
local tempRotation = {x = 0.0, y = 0.0, z = 0.0}
local adjustmentStep = 0.01
local rotationStep = 1.0

-- Fonction de débogage
local function DebugPrint(message)
    if Config.Debug then
        print('[^2Weapon Holder^7] ' .. message)
    end
end

---------------------------------------------------------------
-- Custom Position Save/Load System
---------------------------------------------------------------
local function SaveCustomPositions()
    local data = json.encode(customPositions)
    SetResourceKvp('weaponholder_positions', data)
    DebugPrint('^2Positions personnalisées sauvegardées^7')
    return true
end

local function LoadCustomPositions()
    local data = GetResourceKvpString('weaponholder_positions')
    if data then
        customPositions = json.decode(data) or {}
        DebugPrint('^2Positions personnalisées chargées: ' .. GetTableSize(customPositions) .. ' armes^7')
        return true
    end
    DebugPrint('^3Aucune position personnalisée trouvée^7')
    return false
end

local function GetWeaponPosition(weaponName)
    -- Priorité aux positions personnalisées
    if customPositions[weaponName] then
        return customPositions[weaponName]
    end
    -- Sinon, utiliser la config par défaut
    if Config.WeaponModels[weaponName] then
        return Config.WeaponModels[weaponName]
    end
    return nil
end

function GetTableSize(t)
    local count = 0
    for _ in pairs(t) do
        count = count + 1
    end
    return count
end

---------------------------------------------------------------
-- Editor Mode Functions
---------------------------------------------------------------
local function UpdateWeaponPosition()
    if not editingWeapon or not weaponProps[editingWeapon] then return end

    local ped = PlayerPedId()
    local propData = weaponProps[editingWeapon]

    if DoesEntityExist(propData.entity) then
        DetachEntity(propData.entity, true, false)

        AttachEntityToEntity(
            propData.entity,
            ped,
            GetPedBoneIndex(ped, propData.data.bone),
            tempOffset.x,
            tempOffset.y,
            tempOffset.z,
            tempRotation.x,
            tempRotation.y,
            tempRotation.z,
            false,
            false,
            false,
            false,
            2,
            true
        )
    end
end

local function StartEditingWeapon(weaponName)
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
    for name in pairs(lastInventoryWeapons) do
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

    editorMode = true
    editingWeapon = weaponName

    -- Charger les positions existantes ou par défaut
    local currentPos = GetWeaponPosition(weaponName)
    tempOffset = {x = currentPos.offset.x, y = currentPos.offset.y, z = currentPos.offset.z}
    tempRotation = {x = currentPos.rotation.x, y = currentPos.rotation.y, z = currentPos.rotation.z}

    -- S'assurer que l'arme est attachée
    if not weaponProps[weaponName] then
        AttachWeaponToBack(weaponName)
        Wait(500)
    end

    TriggerEvent('chat:addMessage', {
        color = {0, 255, 0},
        multiline = true,
        args = {"Weapon Holder", "Mode édition activé pour: " .. weaponName .. "\nUtilisez le menu pour ajuster la position"}
    })
end

local function StopEditingWeapon(save)
    if not editorMode then return end

    if save and editingWeapon then
        -- Copier la configuration de base
        local baseConfig = Config.WeaponModels[editingWeapon]
        customPositions[editingWeapon] = {
            model = baseConfig.model,
            bone = baseConfig.bone,
            slot = baseConfig.slot,
            offset = {x = tempOffset.x, y = tempOffset.y, z = tempOffset.z},
            rotation = {x = tempRotation.x, y = tempRotation.y, z = tempRotation.z}
        }

        SaveCustomPositions()

        TriggerEvent('chat:addMessage', {
            color = {0, 255, 0},
            multiline = false,
            args = {"Weapon Holder", "Position sauvegardée pour: " .. editingWeapon}
        })
    else
        TriggerEvent('chat:addMessage', {
            color = {255, 165, 0},
            multiline = false,
            args = {"Weapon Holder", "Édition annulée"}
        })
    end

    editorMode = false
    editingWeapon = nil
end

local function ResetWeaponPosition(weaponName)
    if customPositions[weaponName] then
        customPositions[weaponName] = nil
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

-- Fonction pour supprimer tous les props d'armes
local function RemoveAllWeaponProps()
    for weaponName, propData in pairs(weaponProps) do
        if propData.entity and DoesEntityExist(propData.entity) then
            DebugPrint('Suppression du prop: ' .. weaponName)
            DeleteObject(propData.entity)
        end
    end
    weaponProps = {}
end

local function RemoveWeaponProp(weaponName)
    if weaponProps[weaponName] and weaponProps[weaponName].entity then
        if DoesEntityExist(weaponProps[weaponName].entity) then
            DebugPrint('Suppression du prop: ' .. weaponName)
            DeleteObject(weaponProps[weaponName].entity)
        end
        weaponProps[weaponName] = nil
    end
end

-- Fonction pour vérifier si le joueur porte un sac à dos
local function CheckBackpack()
    local ped = PlayerPedId()
    local drawable = GetPedDrawableVariation(ped, 5)
    
    if Config.BackpackDrawables[drawable] then
        return true, drawable
    end
    
    return false, drawable
end

-- Fonction pour attacher une arme au dos
local function AttachWeaponToBack(weaponName)
    CreateThread(function()
        local ped = PlayerPedId()
        local weaponData = GetWeaponPosition(weaponName)

        if CheckBackpack() then
            DebugPrint('^3Appel anormal suite au 5s de tempo, blocage de l\'attachement de l\'arme forcée.^7')
            return
        end

        if not weaponData then
            DebugPrint('^3Arme non configurée: ' .. weaponName .. '^7')
            return
        end
        
        if weaponProps[weaponName] and DoesEntityExist(weaponProps[weaponName].entity) then
            return
        end

        DebugPrint('Attachement de: ' .. weaponName)
        
        local coords = GetEntityCoords(ped)
        local weaponModel = weaponData.model
        
        RequestModel(weaponModel)
        local timeout = 0
        while not HasModelLoaded(weaponModel) and timeout < 100 do
            Wait(10)
            timeout = timeout + 1
        end
        
        if not HasModelLoaded(weaponModel) then
            DebugPrint('^1Erreur chargement modèle: ' .. weaponModel .. '^7')
            return
        end
        
        local weaponProp = CreateObject(weaponModel, coords.x, coords.y, coords.z, false, false, false)
        SetEntityCollision(weaponProp, false, false)
        SetEntityCompletelyDisableCollision(weaponProp, false, false)
        
        AttachEntityToEntity(
            weaponProp,
            ped,
            GetPedBoneIndex(ped, weaponData.bone),
            weaponData.offset.x,
            weaponData.offset.y,
            weaponData.offset.z,
            weaponData.rotation.x,
            weaponData.rotation.y,
            weaponData.rotation.z,
            false,
            false,
            false,
            false,
            2,
            true
        )
        
        weaponProps[weaponName] = {
            entity = weaponProp,
            data = weaponData
        }
        
        DebugPrint('^2Arme attachée: ' .. weaponName .. '^7')

        SetModelAsNoLongerNeeded(weaponModel)
    end)
end

-- Fonction pour synchroniser les armes avec l'inventaire
local function SyncWeaponsWithInventory()
    Wait(100)

    local PlayerData = QBCore.Functions.GetPlayerData()
    if not PlayerData or not PlayerData.items then return end

    local hasBackpack = CheckBackpack()

    if hasBackpack ~= isWearingBackpack then
        isWearingBackpack = hasBackpack
        if hasBackpack then
            DebugPrint('^3Sac à dos équipé - Masquage des armes^7')
            RemoveAllWeaponProps()
            return
        else
            DebugPrint('^3Sac à dos retiré - Synchronisation des armes^7')
        end
    end

    if isWearingBackpack then
       DebugPrint('Sac à dos équipé - Armes masquées')
       RemoveAllWeaponProps()
       return
    end

    local inventoryWeapons = {}

    for _, item in pairs(PlayerData.items) do
        if item and item.name and string.find(item.name, '^weapon_') and Config.WeaponModels[item.name] then
            inventoryWeapons[item.name] = true
        end
    end

    for weaponName in pairs(weaponProps) do
        if not inventoryWeapons[weaponName] then
            RemoveWeaponProp(weaponName)
        end
    end

    for weaponName in pairs(inventoryWeapons) do
        if not weaponProps[weaponName] and weaponName ~= currentWeaponHash then
            AttachWeaponToBack(weaponName)
        end
    end

    lastInventoryWeapons = {}
    for k, v in pairs(inventoryWeapons) do
        lastInventoryWeapons[k] = v
    end
end

-- Fonction pour mettre à jour l'état du sac à dos
local function UpdateBackpackState()
    local hasBackpack, drawable = CheckBackpack()
    
    if hasBackpack ~= isWearingBackpack then
        isWearingBackpack = hasBackpack
        
        if hasBackpack then
            DebugPrint('^3Sac à dos équipé (Drawable: ' .. drawable .. ') - Masquage des armes^7')
            RemoveAllWeaponProps()
        else
            DebugPrint('^2Sac à dos retiré (Drawable: ' .. drawable .. ') - Affichage des armes^7')
            Wait(100)
            SyncWeaponsWithInventory()
        end
    end
end


---------------------------------------------------------------
--- Threads
---------------------------------------------------------------

local lastDrawable = -1
CreateThread(function ()
    DebugPrint('^3=== Weapon Holder Démarré - Backpack Check ===^7')
    -- Charger les positions personnalisées au démarrage
    LoadCustomPositions()
    Wait(2000)

    while true do
        Wait(Config.BackpackCheckDelay)

        local ped = PlayerPedId()
        local currentDrawable = GetPedDrawableVariation(ped, 5)

        if currentDrawable ~= lastDrawable then
            DebugPrint('Changement de drawable détecté: ' .. lastDrawable .. ' -> ' .. currentDrawable)
            lastDrawable = currentDrawable
            UpdateBackpackState()
        end
    end
end)

CreateThread(function()
    DebugPrint('^3=== Weapon Holder Démarré - Weapon Sync ===^7')
    Wait(2000)
    SyncWeaponsWithInventory()

    local lastWeapon = nil
    while true do
        Wait(500)
        local ped = PlayerPedId()
        local currentWeapon = GetSelectedPedWeapon(ped)
        local weaponName = nil

        for name in pairs(Config.WeaponModels) do
            if GetHashKey(string.upper(name)) == currentWeapon then
                weaponName = name
                break
            end
        end

        if weaponName ~= lastWeapon then
            if weaponName and weaponProps[weaponName] then
                RemoveWeaponProp(weaponName)
            elseif not weaponName then
                for invWeapon in pairs(lastInventoryWeapons) do
                    if not weaponProps[invWeapon] then
                        AttachWeaponToBack(invWeapon)
                    end
                end
            end
            lastWeapon = weaponName
            currentWeaponHash = weaponName
        end
    end
end)


---------------------------------------------------------------
-- Player load/unload events
---------------------------------------------------------------

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    DebugPrint('Joueur chargé, synchronisation...')
    LoadCustomPositions()
    Wait(2000)
    SyncWeaponsWithInventory()
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    DebugPrint('Déconnexion, nettoyage...')
    RemoveAllWeaponProps()
    currentWeaponHash = nil
    lastInventoryWeapons = {}
    isWearingBackpack = false
end)

RegisterNetEvent('QBCore:Player:SetPlayerData', function()
    SyncWeaponsWithInventory()
end)


---------------------------------------------------------------
-- Events from inventory or weapon changes
---------------------------------------------------------------

RegisterNetEvent('weapons:client:SetCurrentWeapon', function()
    Wait(100)
    SyncWeaponsWithInventory()
end)

RegisterNetEvent('inventory:client:ItemBox', function(itemData)
    if itemData and itemData.name and Config.WeaponModels[itemData.name] then
        Wait(100)
        SyncWeaponsWithInventory()
    end
end)

RegisterNetEvent('weaponholder:client:sync', function()
    SyncWeaponsWithInventory()
end)

AddEventHandler('playerSpawned', function()
    RemoveAllWeaponProps()
    currentWeaponHash = nil
    lastInventoryWeapons = {}
    isWearingBackpack = false
    Wait(2000)
    SyncWeaponsWithInventory()
end)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        RemoveAllWeaponProps()
    end
end)


---------------------------------------------------------------
-- QB-MENU Menu System
---------------------------------------------------------------

-- Menu principal
local function OpenMainMenu()
    local menuOptions = {
        {
            header = "🔫 Weapon Holder Menu",
            isMenuHeader = true
        },
        {
            header = "✏️ Éditer une arme",
            txt = "Modifier la position d'une arme sur votre personnage",
            params = {
                event = "weaponholder:client:openWeaponSelection"
            }
        },
        {
            header = "📋 Mes positions personnalisées",
            txt = "Voir et gérer vos positions sauvegardées",
            params = {
                event = "weaponholder:client:openCustomPositions"
            }
        },
        {
            header = "🔄 Recharger les armes",
            txt = "Resynchroniser toutes les armes",
            params = {
                event = "weaponholder:client:reloadWeapons"
            }
        },
        {
            header = "ℹ️ Aide",
            txt = "Afficher l'aide et les commandes",
            params = {
                event = "weaponholder:client:openHelp"
            }
        },
        {
            header = "❌ Fermer",
            params = {
                event = "qb-menu:client:closeMenu"
            }
        }
    }
    exports['qb-menu']:openMenu(menuOptions)
end

-- Menu de sélection d'armes
function OpenWeaponSelectionMenu()
    local menuOptions = {
        {
            header = "🔫 Sélectionner une arme",
            isMenuHeader = true
        }
    }

    -- Récupérer les armes dans l'inventaire
    local hasWeapons = false
    for weaponName in pairs(lastInventoryWeapons) do
        hasWeapons = true
        local displayName = weaponName:gsub('weapon_', ''):upper()
        local hasCustom = customPositions[weaponName] ~= nil

        table.insert(menuOptions, {
            header = displayName,
            txt = hasCustom and '✅ Position personnalisée' or '📍 Position par défaut',
            params = {
                event = "weaponholder:client:startEditing",
                args = {
                    weaponName = weaponName
                }
            }
        })
    end

    if not hasWeapons then
        table.insert(menuOptions, {
            header = "Aucune arme",
            txt = "Vous n'avez pas d'armes dans votre inventaire",
            disabled = true
        })
    end

    table.insert(menuOptions, {
        header = "🔙 Retour",
        params = {
            event = "weaponholder:client:openMainMenu"
        }
    })

    exports['qb-menu']:openMenu(menuOptions)
end

-- Menu d'édition
function OpenEditMenu()
    if not editorMode or not editingWeapon then
        QBCore.Functions.Notify('Erreur: Aucune arme en édition', 'error')
        return
    end

    local displayName = editingWeapon:gsub('weapon_', ''):upper()

    local menuOptions = {
        {
            header = "✏️ Édition: " .. displayName,
            isMenuHeader = true
        },
        {
            header = "📍 Position X: " .. string.format("%.3f", tempOffset.x),
            txt = "Gauche (-) / Droite (+)",
            params = {
                event = "weaponholder:client:openAdjustment",
                args = {
                    axis = 'x',
                    type = 'position'
                }
            }
        },
        {
            header = "📍 Position Y: " .. string.format("%.3f", tempOffset.y),
            txt = "Arrière (-) / Avant (+)",
            params = {
                event = "weaponholder:client:openAdjustment",
                args = {
                    axis = 'y',
                    type = 'position'
                }
            }
        },
        {
            header = "📍 Position Z: " .. string.format("%.3f", tempOffset.z),
            txt = "Bas (-) / Haut (+)",
            params = {
                event = "weaponholder:client:openAdjustment",
                args = {
                    axis = 'z',
                    type = 'position'
                }
            }
        },
        {
            header = "🔄 Rotation X: " .. string.format("%.1f°", tempRotation.x),
            txt = "Pitch (inclinaison avant/arrière)",
            params = {
                event = "weaponholder:client:openAdjustment",
                args = {
                    axis = 'x',
                    type = 'rotation'
                }
            }
        },
        {
            header = "🔄 Rotation Y: " .. string.format("%.1f°", tempRotation.y),
            txt = "Yaw (rotation gauche/droite)",
            params = {
                event = "weaponholder:client:openAdjustment",
                args = {
                    axis = 'y',
                    type = 'rotation'
                }
            }
        },
        {
            header = "🔄 Rotation Z: " .. string.format("%.1f°", tempRotation.z),
            txt = "Roll (roulis)",
            params = {
                event = "weaponholder:client:openAdjustment",
                args = {
                    axis = 'z',
                    type = 'rotation'
                }
            }
        },
        {
            header = "💾 Sauvegarder",
            txt = "Enregistrer les modifications",
            params = {
                event = "weaponholder:client:saveEditing"
            }
        },
        {
            header = "❌ Annuler",
            txt = "Annuler les modifications",
            params = {
                event = "weaponholder:client:cancelEditing"
            }
        }
    }

    exports['qb-menu']:openMenu(menuOptions)
end

-- Menu d'ajustement (position ou rotation)
function OpenAdjustmentMenu(axis, type)
    local axisUpper = axis:upper()
    local currentValue = 0

    if type == 'position' then
        if axis == 'x' then currentValue = tempOffset.x
        elseif axis == 'y' then currentValue = tempOffset.y
        else currentValue = tempOffset.z end
    else
        if axis == 'x' then currentValue = tempRotation.x
        elseif axis == 'y' then currentValue = tempRotation.y
        else currentValue = tempRotation.z end
    end

    local title = type == 'position' and '📍 Position ' or '🔄 Rotation '
    local unit = type == 'position' and '' or '°'

    local menuOptions = {
        {
            header = title .. axisUpper,
            isMenuHeader = true
        },
        {
            header = "📊 Valeur actuelle: " .. string.format(type == 'position' and "%.3f" or "%.1f", currentValue) .. unit,
            txt = "Information",
            disabled = true
        },
        {
            header = "➕➕ +10",
            txt = "Ajouter " .. (type == 'position' and '0.10' or '10°'),
            params = {
                event = "weaponholder:client:adjustValue",
                args = {
                    axis = axis,
                    type = type,
                    amount = 10
                }
            }
        },
        {
            header = "➕ +5",
            txt = "Ajouter " .. (type == 'position' and '0.05' or '5°'),
            params = {
                event = "weaponholder:client:adjustValue",
                args = {
                    axis = axis,
                    type = type,
                    amount = 5
                }
            }
        },
        {
            header = "+ +1",
            txt = "Ajouter " .. (type == 'position' and '0.01' or '1°'),
            params = {
                event = "weaponholder:client:adjustValue",
                args = {
                    axis = axis,
                    type = type,
                    amount = 1
                }
            }
        },
        {
            header = "- -1",
            txt = "Retirer " .. (type == 'position' and '0.01' or '1°'),
            params = {
                event = "weaponholder:client:adjustValue",
                args = {
                    axis = axis,
                    type = type,
                    amount = -1
                }
            }
        },
        {
            header = "➖ -5",
            txt = "Retirer " .. (type == 'position' and '0.05' or '5°'),
            params = {
                event = "weaponholder:client:adjustValue",
                args = {
                    axis = axis,
                    type = type,
                    amount = -5
                }
            }
        },
        {
            header = "➖➖ -10",
            txt = "Retirer " .. (type == 'position' and '0.10' or '10°'),
            params = {
                event = "weaponholder:client:adjustValue",
                args = {
                    axis = axis,
                    type = type,
                    amount = -10
                }
            }
        },
        {
            header = "🔙 Retour au menu édition",
            params = {
                event = "weaponholder:client:openEditMenu"
            }
        }
    }

    exports['qb-menu']:openMenu(menuOptions)
end

-- Fonction pour ajuster les valeurs
function AdjustValue(axis, type, amount)
    if type == 'position' then
        local value = amount * adjustmentStep
        if axis == 'x' then
            tempOffset.x = tempOffset.x + value
        elseif axis == 'y' then
            tempOffset.y = tempOffset.y + value
        else
            tempOffset.z = tempOffset.z + value
        end
    else
        local value = amount * rotationStep
        if axis == 'x' then
            tempRotation.x = tempRotation.x + value
        elseif axis == 'y' then
            tempRotation.y = tempRotation.y + value
        else
            tempRotation.z = tempRotation.z + value
        end
    end

    UpdateWeaponPosition()
end

-- Menu des positions personnalisées
function OpenCustomPositionsMenu()
    local menuOptions = {
        {
            header = "📋 Positions Personnalisées",
            isMenuHeader = true
        }
    }

    if GetTableSize(customPositions) == 0 then
        table.insert(menuOptions, {
            header = "Aucune position personnalisée",
            txt = "Vous n'avez pas encore sauvegardé de positions",
            disabled = true
        })
    else
        for weaponName in pairs(customPositions) do
            local displayName = weaponName:gsub('weapon_', ''):upper()
            table.insert(menuOptions, {
                header = displayName,
                txt = "Cliquer pour réinitialiser",
                params = {
                    event = "weaponholder:client:confirmReset",
                    args = {
                        weaponName = weaponName
                    }
                }
            })
        end
    end

    table.insert(menuOptions, {
        header = "🔙 Retour",
        params = {
            event = "weaponholder:client:openMainMenu"
        }
    })

    exports['qb-menu']:openMenu(menuOptions)
end

-- Menu de confirmation de réinitialisation
function OpenConfirmResetMenu(weaponName)
    local displayName = weaponName:gsub('weapon_', ''):upper()

    local menuOptions = {
        {
            header = "⚠️ Confirmation",
            txt = "Réinitialiser " .. displayName .. "?",
            isMenuHeader = true
        },
        {
            header = "✅ Oui, réinitialiser",
            txt = "Supprimer la position personnalisée",
            params = {
                event = "weaponholder:client:doReset",
                args = {
                    weaponName = weaponName
                }
            }
        },
        {
            header = "❌ Non, annuler",
            params = {
                event = "weaponholder:client:openCustomPositions"
            }
        }
    }

    exports['qb-menu']:openMenu(menuOptions)
end

-- Menu d'aide
function OpenHelpMenu()
    local menuOptions = {
        {
            header = "ℹ️ Aide",
            isMenuHeader = true
        },
        {
            header = "📖 Comment ça marche?",
            txt = "1. Sélectionnez une arme à éditer<br>2. Ajustez position et rotation<br>3. Sauvegardez vos modifications",
            disabled = true
        },
        {
            header = "💡 Axes de position",
            txt = "X = Gauche/Droite | Y = Avant/Arrière | Z = Haut/Bas",
            disabled = true
        },
        {
            header = "🔄 Axes de rotation",
            txt = "X = Pitch | Y = Yaw | Z = Roll",
            disabled = true
        },
        {
            header = "⌨️ Commande menu",
            txt = "/wpmenu - Ouvrir ce menu",
            disabled = true
        },
        {
            header = "🔙 Retour",
            params = {
                event = "weaponholder:client:openMainMenu"
            }
        }
    }

    exports['qb-menu']:openMenu(menuOptions)
end

---------------------------------------------------------------
-- Events pour les menus QB
---------------------------------------------------------------

RegisterNetEvent('weaponholder:client:openMainMenu', function()
    OpenMainMenu()
end)

RegisterNetEvent('weaponholder:client:openWeaponSelection', function()
    OpenWeaponSelectionMenu()
end)

RegisterNetEvent('weaponholder:client:openCustomPositions', function()
    OpenCustomPositionsMenu()
end)

RegisterNetEvent('weaponholder:client:openHelp', function()
    OpenHelpMenu()
end)

RegisterNetEvent('weaponholder:client:openEditMenu', function()
    OpenEditMenu()
end)

RegisterNetEvent('weaponholder:client:reloadWeapons', function()
    RemoveAllWeaponProps()
    currentWeaponHash = nil
    lastInventoryWeapons = {}
    isWearingBackpack = false
    LoadCustomPositions()
    Wait(500)
    SyncWeaponsWithInventory()
    QBCore.Functions.Notify('Armes rechargées avec succès', 'success')
end)

RegisterNetEvent('weaponholder:client:startEditing', function(data)
    StartEditingWeapon(data.weaponName)
    Wait(500)
    OpenEditMenu()
end)

RegisterNetEvent('weaponholder:client:openAdjustment', function(data)
    OpenAdjustmentMenu(data.axis, data.type)
end)

RegisterNetEvent('weaponholder:client:adjustValue', function(data)
    AdjustValue(data.axis, data.type, data.amount)
    -- Rester sur le menu d'ajustement au lieu de retourner au menu d'édition
    Wait(100)
    OpenAdjustmentMenu(data.axis, data.type)
end)

RegisterNetEvent('weaponholder:client:saveEditing', function()
    StopEditingWeapon(true)
    QBCore.Functions.Notify('Position sauvegardée!', 'success')
    OpenMainMenu()
end)

RegisterNetEvent('weaponholder:client:cancelEditing', function()
    if editingWeapon then
        RemoveWeaponProp(editingWeapon)
        Wait(100)
        AttachWeaponToBack(editingWeapon)
    end
    StopEditingWeapon(false)
    QBCore.Functions.Notify('Édition annulée', 'info')
    OpenMainMenu()
end)

RegisterNetEvent('weaponholder:client:confirmReset', function(data)
    OpenConfirmResetMenu(data.weaponName)
end)

RegisterNetEvent('weaponholder:client:doReset', function(data)
    local weaponName = data.weaponName
    local displayName = weaponName:gsub('weapon_', ''):upper()
    ResetWeaponPosition(weaponName)
    QBCore.Functions.Notify('Position réinitialisée: ' .. displayName, 'success')
    OpenCustomPositionsMenu()
end)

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
    if not editorMode then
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
    if not editorMode then
        TriggerEvent('chat:addMessage', {
            color = {255, 0, 0},
            multiline = false,
            args = {"Weapon Holder", "Vous n'êtes pas en mode édition!"}
        })
        return
    end

    -- Recharger l'arme avec sa position originale
    if editingWeapon then
        RemoveWeaponProp(editingWeapon)
        Wait(100)
        AttachWeaponToBack(editingWeapon)
    end

    StopEditingWeapon(false)
end, false)

-- Ajustements de position X, Y, Z
RegisterCommand('wpx', function(source, args)
    if not editorMode then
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
        tempOffset.x = tempOffset.x + (value * adjustmentStep)
        UpdateWeaponPosition()
    end
end, false)

RegisterCommand('wpy', function(source, args)
    if not editorMode then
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
        tempOffset.y = tempOffset.y + (value * adjustmentStep)
        UpdateWeaponPosition()
    end
end, false)

RegisterCommand('wpz', function(source, args)
    if not editorMode then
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
        tempOffset.z = tempOffset.z + (value * adjustmentStep)
        UpdateWeaponPosition()
    end
end, false)

-- Ajustements de rotation
RegisterCommand('wprx', function(source, args)
    if not editorMode then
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
        tempRotation.x = tempRotation.x + (value * rotationStep)
        UpdateWeaponPosition()
    end
end, false)

RegisterCommand('wpry', function(source, args)
    if not editorMode then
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
        tempRotation.y = tempRotation.y + (value * rotationStep)
        UpdateWeaponPosition()
    end
end, false)

RegisterCommand('wprz', function(source, args)
    if not editorMode then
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
        tempRotation.z = tempRotation.z + (value * rotationStep)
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
    if not editorMode then
        TriggerEvent('chat:addMessage', {
            color = {255, 0, 0},
            multiline = false,
            args = {"Weapon Holder", "Vous n'êtes pas en mode édition!"}
        })
        return
    end

    print('[^2Weapon Holder^7] ==================')
    print('^3Arme en édition:^7 ' .. editingWeapon)
    print('')
    print('^3Position (Offset):^7')
    print('  X: ^2' .. string.format("%.3f", tempOffset.x) .. '^7')
    print('  Y: ^2' .. string.format("%.3f", tempOffset.y) .. '^7')
    print('  Z: ^2' .. string.format("%.3f", tempOffset.z) .. '^7')
    print('')
    print('^3Rotation:^7')
    print('  X: ^2' .. string.format("%.1f", tempRotation.x) .. '°^7')
    print('  Y: ^2' .. string.format("%.1f", tempRotation.y) .. '°^7')
    print('  Z: ^2' .. string.format("%.1f", tempRotation.z) .. '°^7')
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
    if GetTableSize(customPositions) == 0 then
        TriggerEvent('chat:addMessage', {
            color = {255, 165, 0},
            multiline = false,
            args = {"Weapon Holder", "Aucune position personnalisée sauvegardée"}
        })
        return
    end

    print('[^2Weapon Holder^7] ^3Positions personnalisées:^7')
    for weaponName in pairs(customPositions) do
        print('  - ^2' .. weaponName .. '^7')
    end
end, false)

-- Commande principale pour ouvrir le menu OX_LIB
RegisterCommand('wpmenu', function()
    OpenMainMenu()
end, false)

---------------------------------------------------------------
-- Debug Commands
---------------------------------------------------------------

RegisterCommand('reloadweaponholder', function()
    RemoveAllWeaponProps()
    currentWeaponHash = nil
    lastInventoryWeapons = {}
    isWearingBackpack = false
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
    print('Arme en main: ' .. tostring(currentWeaponHash or 'aucune'))
    print('Props actifs:')
    for weaponName, propData in pairs(weaponProps) do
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
    print('  Sac détecté: ' .. (isWearingBackpack and '^2OUI^7' or '^1NON^7'))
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