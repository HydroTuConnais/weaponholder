-- client/weapons.lua
-- Système de gestion des armes (attacher, supprimer, synchroniser)

-- Variables partagées (déclarées dans main.lua)
WeaponProps = WeaponProps or {}
CurrentWeaponHash = CurrentWeaponHash or nil
LastInventoryWeapons = LastInventoryWeapons or {}

-- Supprime tous les props d'armes
function RemoveAllWeaponProps()
    for weaponName, propData in pairs(WeaponProps) do
        if propData.entity and DoesEntityExist(propData.entity) then
            DebugPrint('Suppression du prop: ' .. weaponName)
            DeleteObject(propData.entity)
        end
    end
    WeaponProps = {}
end

-- Supprime un prop d'arme spécifique
function RemoveWeaponProp(weaponName)
    if WeaponProps[weaponName] and WeaponProps[weaponName].entity then
        if DoesEntityExist(WeaponProps[weaponName].entity) then
            DebugPrint('Suppression du prop: ' .. weaponName)
            DeleteObject(WeaponProps[weaponName].entity)
        end
        WeaponProps[weaponName] = nil
    end
end

-- Attache une arme au dos du joueur
function AttachWeaponToBack(weaponName)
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

        if WeaponProps[weaponName] and DoesEntityExist(WeaponProps[weaponName].entity) then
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

        WeaponProps[weaponName] = {
            entity = weaponProp,
            data = weaponData
        }

        DebugPrint('^2Arme attachée: ' .. weaponName .. '^7')

        SetModelAsNoLongerNeeded(weaponModel)
    end)
end

-- Synchronise les armes avec l'inventaire
function SyncWeaponsWithInventory()
    Wait(100)

    local PlayerData = QBCore.Functions.GetPlayerData()
    if not PlayerData or not PlayerData.items then return end

    local hasBackpack = CheckBackpack()

    if hasBackpack ~= IsWearingBackpack then
        IsWearingBackpack = hasBackpack
        if hasBackpack then
            DebugPrint('^3Sac à dos équipé - Masquage des armes^7')
            RemoveAllWeaponProps()
            return
        else
            DebugPrint('^3Sac à dos retiré - Synchronisation des armes^7')
        end
    end

    if IsWearingBackpack then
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

    for weaponName in pairs(WeaponProps) do
        if not inventoryWeapons[weaponName] then
            RemoveWeaponProp(weaponName)
        end
    end

    for weaponName in pairs(inventoryWeapons) do
        if not WeaponProps[weaponName] and weaponName ~= CurrentWeaponHash then
            AttachWeaponToBack(weaponName)
        end
    end

    LastInventoryWeapons = {}
    for k, v in pairs(inventoryWeapons) do
        LastInventoryWeapons[k] = v
    end
end
