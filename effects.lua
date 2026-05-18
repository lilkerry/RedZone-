-- Radiation Screen Effects
function ApplyRadiationScreenEffect()
    if not Config.RadiationEffects.screenEffect then return end
    
    -- Screen distortion effect
    if Config.Advanced.enableRadiationBlur then
        local blurIntensity = Config.Advanced.blurIntensity * 100
        SetBlurPtFx(blurIntensity)
    end
    
    -- Red vignette effect
    RequestScaleformMovie("DRUGS_DEAL_AMBER")
    local scaleformId = GetScaleformMovieMethCounter(1)
    
    if scaleformId ~= 0 then
        PushScaleformMovieFunctionVoid(scaleformId, "SET_SPEED")
        PushScaleformMovieFunctionFloat(1.0)
        PopScaleformMovieFunctionVoid()
        
        DrawScaleformMovieFullscreen(scaleformId, 255, 255, 255, 100, 0)
    end
end

-- Geiger Counter Sound
function PlayGeigerCounterSound()
    if not Config.RadiationEffects.geiger then return end
    
    -- Play radiation/geiger counter sound
    PlaySoundFrontend(-1, "CONFIRM_BEEP", "HUD_MINI_GAME_SOUNDSET", true)
end

-- Radiation Particle Effect
function ApplyRadiationParticle()
    if not Config.RadiationEffects.particleEffect then return end
    
    local playerCoords = GetEntityCoords(PlayerPedId())
    
    -- Use GTA particle effects for radiation
    RequestNamedPtfxAsset("core")
    UseParticleFxAssetNextCall("core")
    
    StartParticleFxNonLoopedAtCoord(
        GetHashKey("cs_proc_arrest_distress"),
        playerCoords.x,
        playerCoords.y,
        playerCoords.z,
        0.0, 0.0, 0.0,
        1.0,
        false, false, false
    )
end

-- Screen Blur Effect
function SetBlurPtFx(intensity)
    RequestNamedPtfxAsset("core")
    UseParticleFxAssetNextCall("core")
    
    BeginNamedScriptEventQueuedCall(3)
    AddNamedScriptEventQueuedCall()
    -- Blur implementation
end

-- Health Warning Overlay
function DrawRadiationWarning()
    if not Config.Warning.enabled then return end
    
    local playerCoords = GetEntityCoords(PlayerPedId())
    
    for _, zone in ipairs(Config.RedZones) do
        local dist = #(playerCoords - zone.coords)
        
        if dist < Config.Warning.warningDistance and dist > zone.radius then
            -- Warning text
            BeginTextCommandDisplayText('STRING')
            AddTextComponentString("~r~WARNING~s~: Red Zone Approaching!")
            SetTextScale(0.7, 0.7)
            SetTextColour(255, 0, 0, 255)
            DrawRect(0.5, 0.1, 0.3, 0.05, 0, 0, 0, 200)
            EndTextCommandDisplayText(0.5, 0.08)
            
            -- Pulse effect
            local pulse = math.sin(GetGameTimer() / Config.Warning.pulseFrequency) * 0.5 + 0.5
            local alpha = math.floor(Config.Warning.minAlpha + (Config.Warning.maxAlpha - Config.Warning.minAlpha) * pulse)
            DrawRect(0.5, 0.1, 0.3, 0.05, 255, 0, 0, alpha)
        end
    end
end

-- Draw Radiation UI
Citizen.CreateThread(function()
    while true do
        Wait(100)
        DrawRadiationWarning()
    end
end)

-- Screen effect for high radiation
local radiationScreenEffect = false

function StartRadiationScreenEffect()
    if radiationScreenEffect then return end
    radiationScreenEffect = true
    
    Citizen.CreateThread(function()
        while radiationScreenEffect do
            -- Apply red screen tint
            local alpha = math.sin(GetGameTimer() / 500) * 50 + 50
            DrawRect(0.5, 0.5, 2.0, 2.0, 255, 0, 0, alpha)
            
            Wait(0)
        end
    end)
end

function StopRadiationScreenEffect()
    radiationScreenEffect = false
end

-- Radiation sound effect loop
local geigerSoundActive = false

function StartGeigerSound()
    if geigerSoundActive then return end
    geigerSoundActive = true
    
    Citizen.CreateThread(function()
        while geigerSoundActive do
            PlaySoundFrontend(-1, "CONFIRM_BEEP", "HUD_MINI_GAME_SOUNDSET", true)
            Wait(Config.RadiationEffects.geigerVolume * 1000)
        end
    end)
end

function StopGeigerSound()
    geigerSoundActive = false
end

-- Player damage screen effect
function ShowDamageEffect()
    local r, g, b, a = 255, 0, 0, 100
    DrawRect(0.5, 0.5, 2.0, 2.0, r, g, b, a)
end

-- Radiation fog effect
function ApplyRadiationFog(zone)
    -- Add fog effect
    SetFocusArea(zone.coords.x, zone.coords.y, zone.coords.z, 20.0, 20.0, 20.0)
end

function RemoveRadiationFog()
    ClearFocus()
end

exports('StartRadiationScreenEffect', StartRadiationScreenEffect)
exports('StopRadiationScreenEffect', StopRadiationScreenEffect)
exports('StartGeigerSound', StartGeigerSound)
exports('StopGeigerSound', StopGeigerSound)
exports('ShowDamageEffect', ShowDamageEffect)
