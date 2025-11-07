-- client/events.lua
-- Gestion des events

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
    CurrentWeaponHash = nil
    LastInventoryWeapons = {}
    IsWearingBackpack = false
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
    CurrentWeaponHash = nil
    LastInventoryWeapons = {}
    IsWearingBackpack = false
    Wait(2000)
    SyncWeaponsWithInventory()
end)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        RemoveAllWeaponProps()
    end
end)
