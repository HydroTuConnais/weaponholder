-- client/backpack.lua
-- Système de gestion des sacs à dos

-- Variables partagées (déclarées dans main.lua)
IsWearingBackpack = IsWearingBackpack or false

-- Vérifie si le joueur porte un sac à dos
function CheckBackpack()
    local ped = PlayerPedId()
    local drawable = GetPedDrawableVariation(ped, 5)

    if Config.BackpackDrawables[drawable] then
        return true, drawable
    end

    return false, drawable
end

-- Met à jour l'état du sac à dos
function UpdateBackpackState()
    local hasBackpack, drawable = CheckBackpack()

    if hasBackpack ~= IsWearingBackpack then
        IsWearingBackpack = hasBackpack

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
