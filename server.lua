local QBCore = exports['qb-core']:GetCoreObject()
local playersInZones = {}

-- Register callback for client data
RegisterNetEvent('RedZone:RequestData', function()
    TriggerClientEvent('RedZone:LoadConfig', source, Config)
end)

-- Player enters zone
RegisterNetEvent('RedZone:PlayerEnterZone', function(zoneId)
    local src = source
    if not playersInZones[src] then
        playersInZones[src] = {}
    end
    playersInZones[src].currentZone = zoneId
    playersInZones[src].enterTime = GetGameTimer()
    
    TriggerEvent('RedZone:Log', src, 'ENTER', zoneId)
end)

-- Player exits zone
RegisterNetEvent('RedZone:PlayerExitZone', function(zoneId)
    local src = source
    if playersInZones[src] then
        local timeInZone = GetGameTimer() - (playersInZones[src].enterTime or GetGameTimer())
        playersInZones[src].currentZone = nil
        TriggerEvent('RedZone:Log', src, 'EXIT', zoneId, timeInZone)
    end
end)

-- Give item to player
RegisterNetEvent('RedZone:GiveItem', function(itemName, amount)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    
    if Player then
        Player.Functions.AddItem(itemName, amount)
        TriggerClientEvent('inventory:client:ItemBox', src, 
            QBCore.Shared.Items[itemName], "add", amount)
        TriggerEvent('RedZone:Log', src, 'LOOT', itemName, amount)
    end
end)

-- Money reward
RegisterNetEvent('RedZone:GiveMoney', function(amount, type)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    
    if Player then
        Player.Functions.AddMoney(type or 'cash', amount)
        TriggerEvent('RedZone:Log', src, 'MONEY', type, amount)
    end
end)

-- Complete zone
RegisterNetEvent('RedZone:CompleteZone', function(zoneId)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    local zone = FindZoneById(zoneId)
    
    if Player and zone then
        local reward = math.random(zone.rewards.cash.min, zone.rewards.cash.max)
        Player.Functions.AddMoney('cash', reward)
        
        TriggerClientEvent('inventory:client:ItemBox', src, 
            QBCore.Shared.Items['cash'], "add", reward)
        
        TriggerEvent('RedZone:Log', src, 'COMPLETE', zoneId, reward)
    end
end)

-- Find zone by ID
function FindZoneById(zoneId)
    for _, zone in ipairs(Config.RedZones) do
        if zone.id == zoneId then
            return zone
        end
    end
    return nil
end

-- Get player zone info
function GetPlayerZoneInfo(playerId)
    if playersInZones[playerId] then
        return playersInZones[playerId]
    end
    return nil
end

-- Cleanup on player logout
RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    local src = source
    if playersInZones[src] then
        TriggerEvent('RedZone:Log', src, 'LOGOUT', playersInZones[src].currentZone or 'none')
        playersInZones[src] = nil
    end
end)

-- Admin command: Give hazmat
RegisterCommand('givehazmat', function(source, args, rawCommand)
    local Player = QBCore.Functions.GetPlayer(source)
    
    if Player then
        Player.Functions.AddItem(Config.HazmatSuit.itemName, 1)
        TriggerClientEvent('chat:addMessage', source, {
            args = {"Red Zone Admin", "Hazmat suit given"},
            color = {0, 255, 0}
        })
    end
end)

-- Admin command: Zone info
RegisterCommand('zoneinfo', function(source, args, rawCommand)
    local zoneId = tonumber(args[1])
    local zone = FindZoneById(zoneId)
    
    if zone then
        TriggerClientEvent('chat:addMessage', source, {
            args = {"Red Zone", json.encode(zone)},
            color = {0, 255, 255}
        })
    else
        TriggerClientEvent('chat:addMessage', source, {
            args = {"Red Zone", "Zone not found"},
            color = {255, 0, 0}
        })
    end
end)

-- Print player info
RegisterCommand('playersInZones', function(source, args, rawCommand)
    print("^2--- Players in Red Zones ---^7")
    for playerId, data in pairs(playersInZones) do
        if data.currentZone then
            print("^3Player ID: ^7" .. playerId .. " | ^3Zone: ^7" .. data.currentZone)
        end
    end
    print("^2--- End ---^7")
end)

-- Scheduled cleanup of old player data
Citizen.CreateThread(function()
    while true do
        Wait(60000) -- 1 minute
        
        for playerId, data in pairs(playersInZones) do
            if data.currentZone == nil and data.enterTime then
                if GetGameTimer() - data.enterTime > 300000 then -- 5 minutes
                    playersInZones[playerId] = nil
                end
            end
        end
    end
end)

exports('GetPlayerZoneInfo', GetPlayerZoneInfo)
exports('FindZoneById', FindZoneById)
