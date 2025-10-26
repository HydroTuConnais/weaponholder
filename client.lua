-- client.lua
local QBCore = exports['qb-core']:GetCoreObject()
local weaponProps = {} 
local currentWeaponHash = nil
local lastInventoryWeapons = {}
local isWearingBackpack = false

-- Fonction de débogage
local function DebugPrint(message)
    if Config.Debug then
        print('[^2Weapon Holder^7] ' .. message)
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
        local weaponData = Config.WeaponModels[weaponName]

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
    Wait(2000)

    while true do
        Wait(Config.BackCheckDelay)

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
-- Debug Commands
---------------------------------------------------------------

RegisterCommand('reloadweaponholder', function()
    RemoveAllWeaponProps()
    currentWeaponHash = nil
    lastInventoryWeapons = {}
    isWearingBackpack = false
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