local QBCore = exports['qb-core']:GetCoreObject()
local inRedZone = false
local currentZone = nil
local radiationLevel = 0
local hasHazmat = false
local hazmatExpireTime = 0
local enemyPeds = {}
local lootBoxes = {}
local radiationTick = 0

-- Initialize
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    TriggerServerEvent('RedZone:RequestData')
end)

-- Main loop
Citizen.CreateThread(function()
    while true do
        local playerCoords = GetEntityCoords(PlayerPedId())
        local playerHealth = GetEntityHealth(PlayerPedId())
        
        -- Check red zones
        for _, zone in ipairs(Config.RedZones) do
            local dist = #(playerCoords - zone.coords)
            
            if dist < zone.radius then
                if not inRedZone or currentZone.id ~= zone.id then
                    inRedZone = true
                    currentZone = zone
                    TriggerEvent('RedZone:EnterZone', zone)
                end
            elseif inRedZone and currentZone.id == zone.id and dist > zone.radius + Config.SafeZoneBuffer then
                inRedZone = false
                currentZone = nil
                TriggerEvent('RedZone:ExitZone', zone)
            end
        end
        
        -- Apply radiation damage
        if inRedZone and Config.RadiationDamage.enabled then
            radiationTick = radiationTick + 1
            if radiationTick >= Config.RadiationDamage.damageInterval / 100 then
                radiationTick = 0
                local damage = Config.RadiationDamage.baseDamage
                
                -- Reduce damage if wearing hazmat
                if hasHazmat and hazmatExpireTime > GetGameTimer() then
                    damage = damage * (1 - Config.HazmatSuit.radiationReduction)
                else
                    if hasHazmat then
                        hasHazmat = false
                        TriggerEvent('chat:addMessage', {
                            args = {"Red Zone", Config.Notifications.hazmatExpired},
                            color = {255, 0, 0}
                        })
                    end
                    
                    -- Check armor
                    local armor = GetPedArmour(PlayerPedId())
                    if armor > 0 then
                        damage = damage * (1 - Config.RadiationDamage.armorReduction)
                    end
                end
                
                ApplyDamageToPed(PlayerPedId(), math.ceil(damage))
                
                -- Trigger effects
                if Config.RadiationEffects.enabled then
                    TriggerEvent('RedZone:RadiationEffect')
                end
            end
        end
        
        Citizen.Wait(100)
    end
end)

-- Draw zone blips
Citizen.CreateThread(function()
    Wait(500)
    for _, zone in ipairs(Config.RedZones) do
        local blip = AddBlipForCoord(zone.coords.x, zone.coords.y, zone.coords.z)
        SetBlipSprite(blip, Config.BlipConfig.sprite)
        SetBlipColour(blip, Config.BlipConfig.color)
        SetBlipScale(blip, Config.BlipConfig.scale)
        SetBlipAsShortRange(blip, false)
        AddTextComponentString("Red Zone - " .. zone.name)
        SetBlipRoute(blip, Config.BlipConfig.route)
        BeginTextCommandCreateComponent(3)
        AddTextComponentString(zone.name)
        EndTextCommandCreateComponent(3)
    end
end)

-- Enter Zone Event
RegisterNetEvent('RedZone:EnterZone', function(zone)
    TriggerEvent('chat:addMessage', {
        args = {"Red Zone", Config.Notifications.enterZone},
        color = {255, 165, 0}
    })
    TriggerServerEvent('RedZone:PlayerEnterZone', zone.id)
    SpawnEnemies(zone)
    SpawnLootBoxes(zone)
end)

-- Exit Zone Event
RegisterNetEvent('RedZone:ExitZone', function(zone)
    TriggerEvent('chat:addMessage', {
        args = {"Red Zone", Config.Notifications.exitZone},
        color = {0, 255, 0}
    })
    TriggerServerEvent('RedZone:PlayerExitZone', zone.id)
    ClearEnemies()
    ClearLootBoxes()
end)

-- Radiation Effect
RegisterNetEvent('RedZone:RadiationEffect', function()
    if Config.RadiationEffects.screenEffect then
        ApplyRadiationScreenEffect()
    end
    
    if Config.RadiationEffects.soundEffect then
        PlayGeigerCounterSound()
    end
    
    if Config.RadiationEffects.particleEffect then
        ApplyRadiationParticle()
    end
end)

-- Spawn Enemies
function SpawnEnemies(zone)
    local playerCoords = GetEntityCoords(PlayerPedId())
    
    for i = 1, zone.enemySpawns do
        local enemyType = Config.Enemies[math.random(1, #Config.Enemies)]
        local angle = (360 / zone.enemySpawns) * i
        local spawnCoords = GetOffsetFromEntityInWorldCoords(
            PlayerPedId(),
            math.cos(math.rad(angle)) * 50,
            math.sin(math.rad(angle)) * 50,
            0
        )
        
        RequestModel(GetHashKey(enemyType.model))
        while not HasModelLoaded(GetHashKey(enemyType.model)) do
            Wait(10)
        end
        
        local ped = CreatePed(4, GetHashKey(enemyType.model), spawnCoords.x, spawnCoords.y, spawnCoords.z, 0.0, true, false)
        SetBlockingOfNonTemporaryEvents(ped, true)
        
        -- Give weapon
        GiveWeaponToPed(ped, GetHashKey(enemyType.weapon), 250, false, true)
        SetPedCanRagdoll(ped, false)
        
        -- Set relationships
        if Config.PvP.friendlyFire then
            SetRelationshipBetweenGroups(5, GetHashKey('PLAYER'), GetHashKey('GANG_1'))
        end
        
        table.insert(enemyPeds, ped)
        TriggerEvent('chat:addMessage', {
            args = {"Red Zone", Config.Notifications.enemySpawned},
            color = {255, 0, 0}
        })
    end
end

-- Clear Enemies
function ClearEnemies()
    for _, ped in ipairs(enemyPeds) do
        if DoesEntityExist(ped) then
            DeleteEntity(ped)
        end
    end
    enemyPeds = {}
end

-- Spawn Loot Boxes
function SpawnLootBoxes(zone)
    if not Config.LootBoxes.enabled then return end
    
    for i = 1, math.random(2, 5) do
        local angle = math.random() * 360
        local spawnCoords = GetOffsetFromEntityInWorldCoords(
            PlayerPedId(),
            math.cos(math.rad(angle)) * math.random(30, 100),
            math.sin(math.rad(angle)) * math.random(30, 100),
            0
        )
        
        RequestModel(GetHashKey(Config.LootBoxes.model))
        while not HasModelLoaded(GetHashKey(Config.LootBoxes.model)) do
            Wait(10)
        end
        
        local box = CreateObject(GetHashKey(Config.LootBoxes.model), spawnCoords.x, spawnCoords.y, spawnCoords.z, true, true, true)
        PlaceObjectOnGroundProperly(box)
        
        table.insert(lootBoxes, {
            object = box,
            looted = math.random() > Config.LootBoxes.openChance,
            zone = zone
        })
    end
end

-- Clear Loot Boxes
function ClearLootBoxes()
    for _, box in ipairs(lootBoxes) do
        if DoesEntityExist(box.object) then
            DeleteEntity(box.object)
        end
    end
    lootBoxes = {}
end

-- Loot Box Interaction
Citizen.CreateThread(function()
    while true do
        Wait(100)
        
        for idx, box in ipairs(lootBoxes) do
            if DoesEntityExist(box.object) then
                local playerCoords = GetEntityCoords(PlayerPedId())
                local boxCoords = GetEntityCoords(box.object)
                local dist = #(playerCoords - boxCoords)
                
                if dist < 5.0 then
                    DrawText3D(boxCoords.x, boxCoords.y, boxCoords.z + 1.0, "[E] Loot Box")
                    
                    if IsControlJustPressed(0, 38) then -- E key
                        if not box.looted then
                            LootBox(box, idx)
                        else
                            TriggerEvent('chat:addMessage', {
                                args = {"Red Zone", "This box has already been looted"},
                                color = {255, 165, 0}
                            })
                        end
                    end
                end
            end
        end
    end
end)

-- Loot Box Function
function LootBox(box, idx)
    local playerPed = PlayerPedId()
    local loadAnim = "combat@damage@rb_writhe"
    
    RequestAnimDict(loadAnim)
    while not HasAnimDictLoaded(loadAnim) do
        Wait(10)
    end
    
    TaskPlayAnim(playerPed, loadAnim, "rb_writhe_loop", 8.0, -8.0, -1, 1, 0, false, false, false)
    
    Wait(3000)
    
    ClearPedTasks(playerPed)
    lootBoxes[idx].looted = true
    
    -- Give random loot
    if currentZone.rewards then
        for _, item in ipairs(currentZone.rewards.items) do
            if math.random(100) < item.chance then
                if item.amount then
                    local amount = math.random(item.amount.min, item.amount.max)
                    TriggerServerEvent('RedZone:GiveItem', item.item, amount)
                else
                    TriggerServerEvent('RedZone:GiveItem', item.item, 1)
                end
            end
        end
    end
    
    TriggerEvent('chat:addMessage', {
        args = {"Red Zone", Config.Notifications.foundLoot},
        color = {0, 255, 0}
    })
end

-- Draw 3D Text
function DrawText3D(x, y, z, text)
    local camCoords = GetGameplayCamCoord()
    local dist = #(vec3(x, y, z) - camCoords)
    local scale = (1 / dist) * 2
    local fov = (1 / GetGameplayCamFov()) * 100
    local scale = scale * fov
    
    BeginTextCommandDisplayText('STRING')
    AddTextComponentString(text)
    SetTextScale(0.0 * scale, 0.55 * scale)
    SetTextColour(255, 255, 255, 215)
    SetTextCentre(true)
    EndTextCommandDisplayText(x - GetOffsetFromEntityInWorldCoords(PlayerPedId(), 0, 0, 0).x, y - GetOffsetFromEntityInWorldCoords(PlayerPedId(), 0, 0, 0).y, z)
end

-- Equip Hazmat Suit
function EquipHazmatSuit()
    if not Config.HazmatSuit.enabled then return end
    
    hasHazmat = true
    hazmatExpireTime = GetGameTimer() + Config.HazmatSuit.duration
    
    TriggerEvent('chat:addMessage', {
        args = {"Red Zone", Config.Notifications.hazmatEquipped},
        color = {0, 255, 0}
    })
end

-- Admin Commands
RegisterCommand(Config.Commands.enterRedZone, function()
    if Config.RedZones[1] then
        SetEntityCoords(PlayerPedId(), Config.RedZones[1].coords.x, Config.RedZones[1].coords.y, Config.RedZones[1].coords.z + 1.0, false, false, false, true)
    end
end)

RegisterCommand(Config.Commands.giveHazmat, function()
    EquipHazmatSuit()
end)

RegisterCommand(Config.Commands.killEnemies, function()
    ClearEnemies()
end)

exports('HasHazmat', function()
    return hasHazmat and hazmatExpireTime > GetGameTimer()
end)

exports('GetRadiationLevel', function()
    return radiationLevel
end)

exports('EquipHazmat', function()
    EquipHazmatSuit()
end)
