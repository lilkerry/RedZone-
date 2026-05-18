-- Logging System

local logFile = nil
local logBuffer = {}

-- Initialize logging
function InitializeLogging()
    if Config.Logging.enabled then
        logFile = '^2[RED_ZONE]^7 - ' .. os.date("%Y-%m-%d %H:%M:%S") .. '.log'
        Log("=== Red Zone System Started ===")
        Log("Configuration Loaded: " .. json.encode(Config))
    end
end

-- Main logging function
function Log(message)
    if not Config.Logging.enabled then return end
    
    local timestamp = os.date("%Y-%m-%d %H:%M:%S")
    local logMessage = "[" .. timestamp .. "] " .. message
    
    table.insert(logBuffer, logMessage)
    
    if Config.Logging.logConsole then
        print("^2[RED_ZONE]^7 " .. message)
    end
end

-- Log player action
function LogPlayerAction(playerId, action, data1, data2, data3)
    if not Config.Logging.enabled then return end
    
    local Player = exports['qb-core']:GetCoreObject().Functions.GetPlayer(playerId)
    local playerName = Player and Player.PlayerData.charinfo.firstname .. " " .. Player.PlayerData.charinfo.lastname or "Unknown"
    
    local message = string.format("Player: %s (ID: %d) | Action: %s | Data: %s %s %s",
        playerName, playerId, action, data1 or "", data2 or "", data3 or "")
    
    Log(message)
end

-- Event listener
RegisterNetEvent('RedZone:Log', function(playerId, action, ...)
    local args = {...}
    LogPlayerAction(playerId, action, args[1], args[2], args[3])
end)

-- Write logs to file periodically
Citizen.CreateThread(function()
    while true do
        Wait(30000) -- Every 30 seconds
        
        if Config.Logging.enabled and #logBuffer > 0 then
            WriteLogsToFile()
        end
    end
end)

-- Write buffered logs to file
function WriteLogsToFile()
    -- This would write to a file in a real scenario
    -- For now, we'll just clear the buffer
    Log("Flushing " .. #logBuffer .. " log entries to disk")
    logBuffer = {}
end

-- Get zone statistics
function GetZoneStatistics()
    local stats = {
        totalZones = #Config.RedZones,
        zonesActive = 0,
        totalPlayers = 0,
        playersInZones = 0,
    }
    
    for _, zone in ipairs(Config.RedZones) do
        stats.zonesActive = stats.zonesActive + 1
    end
    
    return stats
end

-- Log zone creation
function LogZoneCreation(zoneData)
    Log("Zone Created: " .. zoneData.name .. " (ID: " .. zoneData.id .. ") at " ..
        zoneData.coords.x .. ", " .. zoneData.coords.y .. ", " .. zoneData.coords.z)
end

-- Log enemy spawn
function LogEnemySpawn(zoneId, enemyCount)
    Log("Enemies spawned in Zone " .. zoneId .. ": " .. enemyCount .. " peds")
end

-- Log loot collection
function LogLootCollection(playerId, itemName, amount)
    LogPlayerAction(playerId, "LOOT_COLLECTED", itemName, amount)
end

-- Initialize on resource start
Citizen.CreateThread(function()
    Wait(500)
    InitializeLogging()
    Log("Red Zone system initialized with " .. #Config.RedZones .. " zones")
    
    -- Log all zones
    for _, zone in ipairs(Config.RedZones) do
        LogZoneCreation(zone)
    end
end)

-- Cleanup on resource stop
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        Log("=== Red Zone System Stopped ===")
        WriteLogsToFile()
    end
end)

exports('Log', Log)
exports('LogPlayerAction', LogPlayerAction)
exports('GetZoneStatistics', GetZoneStatistics)
