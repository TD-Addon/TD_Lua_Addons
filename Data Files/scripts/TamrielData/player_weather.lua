local core = require('openmw.core')
local self = require('openmw.self')
local util = require('openmw.util')
local ambient = require('openmw.ambient')
local weatherData = require('MWSE.mods.TamrielData.weatherdata')
local version_check = require('scripts.TamrielData.utils.version_check')

if not version_check.isFeatureSupported("weatherChanges") then
    return
end

-- state nil: disabled, do not apply weather stuff in this gamesession
-- state 1: enabled, but cell was not changed recently
-- state 2: enabled and player has just changed a cell
local state = nil

local lastCell
local outside

local openmw_region_overrides = {
    ["othreleth woods region"] = function(gridX, gridY)
        local result = {
            ash = 5, sandstorm = 0,
            cloudy = 20, snow = 0, sporefall = 15
        }
        if gridY and gridY <= -39 then
            result.ash = 0
            result.sandstorm = 5
        end
        return result
    end,
    ["shipal-shin region"] = function(gridX, gridY)
        return { ash = 0, sandstorm = 15 }
    end,
    ["abecean sea region"] = function(gridX, gridY)
        return { ash = 0, tropicalstorm = 3 }
    end,
    ["stirk isle region"] = function(gridX, gridY)
        return { ash = 0, tropicalstorm = 3 }
    end,
    ["gilded hills region"] = function(gridX, gridY)
        return { ash = 0, tropicalstorm = 3 }
    end,
    ["gold coast region"] = function(gridX, gridY)
        return { ash = 0, tropicalstorm = 3 }
    end,
}

local function rn(weatherId)
    if weatherId == "ash" then
        return "ashstorm"
    elseif weatherId == "thunder" then
        return "thunderstorm"
    end
    return weatherId
end

local function setWeatherProbabilityForRegion(region, weatherName, chance)
    if not region or not chance or not weatherName then return end
    region:setProbability(rn(weatherName), chance)
end

local function overrideRegionWeatherProbabilitiesWithGivenUpdates(chanceOverrides, regionId)
    if chanceOverrides then
        local region = core.regions.records[regionId]
        if not region then return end
        for weatherId, chance in pairs(chanceOverrides) do
            setWeatherProbabilityForRegion(region, weatherId, chance)
        end
    end
end

local function setRegionCustomWeatherProbabilities()
	for regionId, chances in pairs(weatherData.region_weather_chances) do
        local region = core.regions.records[regionId:lower()]
        for weatherId, chance in pairs(chances) do
            setWeatherProbabilityForRegion(region, weatherId, chance)
        end
	end
    for regionId, getChanceOverrides in pairs(openmw_region_overrides) do
        local chanceOverrides = getChanceOverrides()
        overrideRegionWeatherProbabilitiesWithGivenUpdates(chanceOverrides, regionId:lower())
    end
end

local function updateStormDirection(extCell, weather)
    if not weather or not extCell or not extCell.region or not weatherData.region_storm_origins[weather.recordId] then return end
    local stormOrigin = weatherData.region_storm_origins[weather.recordId](extCell.region)
    if stormOrigin then
        local playerPos = util.vector3(self.position.x, self.position.y, 0)
        weather.stormDirection = (playerPos - util.vector3(stormOrigin[1], stormOrigin[2], 0)):normalize()
    end
    --ashstorms will autorevert to the Red Mountain direction by OpenMW if not set here
end

local function updateCustomWeatherProbabilities(extCell)
    if not (state == 2 and extCell and extCell.region and openmw_region_overrides[extCell.region]) then return end
    local chanceOverrides = openmw_region_overrides[extCell.region](extCell.gridX, extCell.gridY)
    overrideRegionWeatherProbabilitiesWithGivenUpdates(chanceOverrides, extCell.region)
end

local function initializePlayerSideWeather()
    if version_check.isFeatureEnabled('weatherChanges')
    and #core.weather.records > 10 then -- 10: number of vanilla weather types. If it's 10, the weathers weren't loaded properly
        state = 1
        setRegionCustomWeatherProbabilities()
    end
end

local function muteUnwantedSounds(weather)
    if not version_check.isFeatureEnabled('weatherMutedSounds') then return end
    local soundsForCurrentWeather = weatherData.weather_muted_sounds[weather.recordId]
    if soundsForCurrentWeather then
        for sound, _ in pairs(soundsForCurrentWeather) do
            if ambient.isSoundPlaying(sound) then
                ambient.stopSound(sound)
            end
        end
    end
end

return {
    engineHandlers = {
        onInit = function(initData)
            initializePlayerSideWeather()
        end,
        onLoad = function(loadedData)
            initializePlayerSideWeather()
        end,
        onUpdate = function(dt)
            if not state then return end
            local cell = self.cell
            if lastCell ~= cell.id then
                lastCell = cell.id
                outside = cell.isExterior or cell:hasTag('QuasiExterior')
                state = 2
            elseif dt == 0 then
                return
            end
            if outside then
                local currentWeather = core.weather.getCurrent(cell)
                updateStormDirection(cell, currentWeather)
                updateStormDirection(cell, core.weather.getNext(cell))
                updateCustomWeatherProbabilities(cell)
                muteUnwantedSounds(currentWeather)
            end
            state = 1
        end
    }
}
