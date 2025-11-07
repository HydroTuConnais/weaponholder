-- client/main.lua
-- Point d'entrée principal - Variables globales et threads

---------------------------------------------------------------
-- Variables globales
---------------------------------------------------------------
QBCore = exports['qb-core']:GetCoreObject()

-- Variables d'état des armes
WeaponProps = {}
CurrentWeaponHash = nil
LastInventoryWeapons = {}
IsWearingBackpack = false

-- Variables de l'éditeur
EditorMode = false
EditingWeapon = nil
CustomPositions = {}
TempOffset = {x = 0.0, y = 0.0, z = 0.0}
TempRotation = {x = 0.0, y = 0.0, z = 0.0}
AdjustmentStep = 0.01
RotationStep = 1.0

---------------------------------------------------------------
-- Threads
---------------------------------------------------------------

-- Thread de vérification du sac à dos
local lastDrawable = -1
CreateThread(function()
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

-- Thread de synchronisation des armes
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
            if weaponName and WeaponProps[weaponName] then
                RemoveWeaponProp(weaponName)
            elseif not weaponName then
                for invWeapon in pairs(LastInventoryWeapons) do
                    if not WeaponProps[invWeapon] then
                        AttachWeaponToBack(invWeapon)
                    end
                end
            end
            lastWeapon = weaponName
            CurrentWeaponHash = weaponName
        end
    end
end)
