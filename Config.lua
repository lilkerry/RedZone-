Config = {}

-- Red Zone Configuration
Config.RedZones = {
    -- Downtown Red Zone
    {
        id = 1,
        name = "Downtown Red Zone",
        coords = vector3(425.5, -979.2, 29.4),
        radius = 150.0,
        level = 1,
        danger = "Medium",
        lootChance = 35,
        enemySpawns = 4,
        rewards = {
            cash = {min = 500, max = 2000},
            items = {
                {item = 'weapon_pistol', chance = 15},
                {item = 'ammo', chance = 30, amount = {min = 20, max = 50}},
                {item = 'medkit', chance = 20},
                {item = 'cash', chance = 40, amount = {min = 100, max = 500}},
            }
        }
    },
    
    -- Warehouse District Red Zone
    {
        id = 2,
        name = "Warehouse Red Zone",
        coords = vector3(1124.5, -1542.1, 34.2),
        radius = 200.0,
        level = 2,
        danger = "High",
        lootChance = 50,
        enemySpawns = 6,
        rewards = {
            cash = {min = 1500, max = 4000},
            items = {
                {item = 'weapon_smg', chance = 20},
                {item = 'ammo', chance = 50, amount = {min = 50, max = 100}},
                {item = 'medkit', chance = 35},
                {item = 'armor', chance = 25},
                {item = 'cash', chance = 60, amount = {min = 500, max = 1500}},
            }
        }
    },
    
    -- Industrial Red Zone
    {
        id = 3,
        name = "Industrial Red Zone",
        coords = vector3(-425.8, -1234.5, 26.3),
        radius = 180.0,
        level = 2,
        danger = "High",
        lootChance = 45,
        enemySpawns = 5,
        rewards = {
            cash = {min = 2000, max = 5000},
            items = {
                {item = 'weapon_carbinerifle', chance = 15},
                {item = 'ammo', chance = 55, amount = {min = 60, max = 120}},
                {item = 'medkit', chance = 40},
                {item = 'armor', chance = 30},
                {item = 'cash', chance = 70, amount = {min = 800, max = 2500}},
            }
        }
    },
    
    -- Docks Red Zone
    {
        id = 4,
        name = "Docks Red Zone",
        coords = vector3(376.2, -1805.8, 29.1),
        radius = 220.0,
        level = 3,
        danger = "Extreme",
        lootChance = 60,
        enemySpawns = 8,
        rewards = {
            cash = {min = 3000, max = 8000},
            items = {
                {item = 'weapon_assaultrifle', chance = 25},
                {item = 'ammo', chance = 70, amount = {min = 100, max = 200}},
                {item = 'medkit', chance = 50},
                {item = 'armor', chance = 40},
                {item = 'cash', chance = 80, amount = {min = 1500, max = 4000}},
                {item = 'weapon_heavysniper', chance = 5},
            }
        }
    },
}

-- Radiation Damage Configuration
Config.RadiationDamage = {
    enabled = true,
    damageInterval = 2000, -- ms between damage ticks
    baseDamage = 5,
    maxDamage = 25,
    armorReduction = 0.4, -- 40% reduction with armor
}

-- Radiation Effects
Config.RadiationEffects = {
    enabled = true,
    screenEffect = true,
    soundEffect = true,
    particleEffect = true,
    geiger = true, -- Geiger counter sound
    geigerVolume = 0.3,
}

-- Enemy Configuration
Config.Enemies = {
    {
        model = 'a_m_m_business_1',
        weapon = 'WEAPON_PISTOL',
        health = 100,
        armor = 20,
        accuracy = 70,
        aggressiveness = 0.8,
    },
    {
        model = 'a_m_m_business_2',
        weapon = 'WEAPON_SMG',
        health = 120,
        armor = 40,
        accuracy = 75,
        aggressiveness = 0.9,
    },
    {
        model = 'a_m_m_business_3',
        weapon = 'WEAPON_CARBINERIFLE',
        health = 150,
        armor = 60,
        accuracy = 80,
        aggressiveness = 0.95,
    },
}

-- Hazmat Suit Configuration
Config.HazmatSuit = {
    enabled = true,
    radiationReduction = 0.7, -- 70% radiation reduction
    duration = 600000, -- 10 minutes in ms
    model = 'a_m_m_business_1', -- Placeholder
    texture = 0,
    drawableId = 3, -- Torso
    -- Item name for inventory
    itemName = 'hazmat_suit',
}

-- Safe Zone Buffers
Config.SafeZoneBuffer = 50.0 -- Distance from edge before radiation starts

-- Warning System
Config.Warning = {
    enabled = true,
    warningDistance = 200.0, -- Distance to show warning
    pulseFrequency = 1000, -- ms - pulse effect frequency
    maxAlpha = 255,
    minAlpha = 100,
}

-- Notifications
Config.Notifications = {
    enterZone = 'You are entering a Red Zone - Radiation detected!',
    exitZone = 'You have left the Red Zone.',
    radiationDamage = 'You are taking radiation damage!',
    hazmatEquipped = 'Hazmat suit equipped - Radiation protection activated.',
    hazmatExpired = 'Hazmat suit protection has expired!',
    noHazmat = 'You need a hazmat suit to survive long in this zone!',
    foundLoot = 'You found valuable loot!',
    enemySpawned = 'Hostile forces detected!',
}

-- Blip Configuration
Config.BlipConfig = {
    sprite = 227, -- Hazard blip
    color = 1, -- Red
    scale = 1.0,
    display = 4,
    route = false,
}

-- Loot Boxes Configuration
Config.LootBoxes = {
    enabled = true,
    model = 'prop_box_wood05a',
    openChance = 0.6, -- 60% chance box is lootable
    respawnTime = 120000, -- 2 minutes
}

-- Radiation Zones (nested danger areas within red zones)
Config.RadiationHotspots = {
    enabled = true,
    maxRadiation = 3, -- Maximum radiation level (1-3)
    hotspotRadius = 50.0,
}

-- PvP Configuration
Config.PvP = {
    enabled = true,
    friendlyFire = false,
    gang = false, -- Gang-based PvP only
}

-- Logging
Config.Logging = {
    enabled = true,
    logFile = 'RedZone.log',
    logConsole = true,
}

-- Commands
Config.Commands = {
    enterRedZone = 'enterzonetest', -- Teleport to zone (admin)
    giveHazmat = 'givehazmat', -- Give hazmat suit (admin)
    killEnemies = 'killenemies', -- Kill all enemies (admin)
    radiationTest = 'radiationtest', -- Test radiation damage (admin)
}

-- Text UI / Notifications
Config.UseTextUI = true -- Use native GTA notifications or custom UI

-- Advanced Settings
Config.Advanced = {
    enableSurvivalMode = true,
    foodWaterDepletionRate = 0.5, -- How fast hunger/thirst depletes
    enableStaminaDepletion = true,
    staminaDepletionRate = 0.3,
    enableRadiationBlur = true,
    blurIntensity = 0.5,
}

-- Difficulty Levels
Config.DifficultyLevels = {
    easy = {damageMultiplier = 0.5, enemyDamageMultiplier = 0.7},
    normal = {damageMultiplier = 1.0, enemyDamageMultiplier = 1.0},
    hard = {damageMultiplier = 1.5, enemyDamageMultiplier = 1.3},
    extreme = {damageMultiplier = 2.0, enemyDamageMultiplier = 1.8},
}

Config.CurrentDifficulty = 'normal'
