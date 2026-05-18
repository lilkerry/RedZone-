-- Utility Functions

-- Get distance to nearest red zone
function GetDistanceToNearestZone()
    local playerCoords = GetEntityCoords(PlayerPedId())
    local minDist = math.huge
    
    for _, zone in ipairs(Config.RedZones) do
        local dist = #(playerCoords - zone.coords)
        if dist < minDist then
            minDist = dist
        end
    end
    
    return minDist
end

-- Get current red zone info
function GetCurrentZoneInfo()
    if not currentZone then return nil end
    return {
        id = currentZone.id,
        name = currentZone.name,
        danger = currentZone.danger,
        level = currentZone.level,
        coords = currentZone.coords,
        radius = currentZone.radius,
    }
end

-- Check if in red zone
function IsInRedZone()
    return inRedZone
end

-- Get hazmat status
function GetHazmatStatus()
    return {
        equipped = hasHazmat,
        timeRemaining = math.max(0, hazmatExpireTime - GetGameTimer()),
        active = hasHazmat and hazmatExpireTime > GetGameTimer(),
    }
end

-- Format time in ms to readable format
function FormatTime(ms)
    local seconds = math.floor(ms / 1000)
    local minutes = math.floor(seconds / 60)
    local remainingSeconds = seconds % 60
    
    if minutes > 0 then
        return string.format("%d:%02d", minutes, remainingSeconds)
    else
        return string.format("%ds", remainingSeconds)
    end
end

-- Get zone by ID
function GetZoneById(zoneId)
    for _, zone in ipairs(Config.RedZones) do
        if zone.id == zoneId then
            return zone
        end
    end
    return nil
end

-- Get zone by name
function GetZoneByName(zoneName)
    for _, zone in ipairs(Config.RedZones) do
        if zone.name == zoneName then
            return zone
        end
    end
    return nil
end

-- Calculate radiation damage
function CalculateRadiationDamage(baseHealth)
    local difficulty = Config.DifficultyLevels[Config.CurrentDifficulty] or Config.DifficultyLevels.normal
    local damage = Config.RadiationDamage.baseDamage * difficulty.damageMultiplier
    
    if hasHazmat and hazmatExpireTime > GetGameTimer() then
        damage = damage * (1 - Config.HazmatSuit.radiationReduction)
    end
    
    return math.ceil(damage)
end

-- Debug function
function DebugZones()
    for _, zone in ipairs(Config.RedZones) do
        print("Zone: " .. zone.name .. " ID: " .. zone.id)
        print("  Coords: " .. zone.coords.x .. ", " .. zone.coords.y .. ", " .. zone.coords.z)
        print("  Radius: " .. zone.radius)
        print("  Danger: " .. zone.danger)
        print("  Enemies: " .. zone.enemySpawns)
    end
end

-- Teleport to zone (admin)
function TeleportToZone(zoneId)
    local zone = GetZoneById(zoneId)
    if zone then
        SetEntityCoords(PlayerPedId(), zone.coords.x, zone.coords.y, zone.coords.z + 1.0, false, false, false, true)
        return true
    end
    return false
end

-- Get all zones
function GetAllZones()
    return Config.RedZones
end

-- Get radiation level (0-100)
function GetRadiationLevel()
    if not inRedZone then return 0 end
    
    local playerCoords = GetEntityCoords(PlayerPedId())
    local distToCenter = #(playerCoords - currentZone.coords)
    local radiationLevel = 100 - ((distToCenter / currentZone.radius) * 100)
    
    return math.max(0, math.min(100, radiationLevel))
end

-- Convert difficulty
function SetDifficulty(difficulty)
    if Config.DifficultyLevels[difficulty] then
        Config.CurrentDifficulty = difficulty
        return true
    end
    return false
end

-- Get player radiation protection
function GetRadiationProtection()
    if hasHazmat and hazmatExpireTime > GetGameTimer() then
        return Config.HazmatSuit.radiationReduction * 100
    elseif GetPedArmour(PlayerPedId()) > 0 then
        return Config.RadiationDamage.armorReduction * 100
    end
    return 0
end

exports('GetDistanceToNearestZone', GetDistanceToNearestZone)
exports('GetCurrentZoneInfo', GetCurrentZoneInfo)
exports('IsInRedZone', IsInRedZone)
exports('GetHazmatStatus', GetHazmatStatus)
exports('FormatTime', FormatTime)
exports('GetZoneById', GetZoneById)
exports('GetZoneByName', GetZoneByName)
exports('CalculateRadiationDamage', CalculateRadiationDamage)
exports('DebugZones', DebugZones)
exports('TeleportToZone', TeleportToZone)
exports('GetAllZones', GetAllZones)
exports('GetRadiationLevel', GetRadiationLevel)
exports('SetDifficulty', SetDifficulty)
exports('GetRadiationProtection', GetRadiationProtection)
