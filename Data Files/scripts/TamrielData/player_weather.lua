local core = require('openmw.core')
local self = require('openmw.self')
local util = require('openmw.util')
local weatherData = require('MWSE.mods.TamrielData.weatherdata')

--TODO proper version check
if core.API_REVISION < 166 then
    return
end

local openmw_region_overrides = {
    ["othreleth woods region"] = function(gridX, gridY)
        local result = {
            ash = 5, shipalsandstorm = 0,
            cloudy = 35, snow = 0 -- workaround until the OpenMW implementation of snow changes to allow for sporefall
        }
        if gridY and gridY <= -39 then
            result.ash = 0
            result.shipalsandstorm = 5
        end
        return result
    end,
    ["shipal-shin region"] = function(gridX, gridY)
        return { ash = 0, shipalsandstorm = 15 }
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
    --TODO Empty{} error?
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

local lastCell
local outside

local function updateStormDirection(extCell, weather)
    if not weather or not extCell or not extCell.region or not weatherData.region_storm_origins[weather.recordId] then return end
    local stormOrigin = weatherData.region_storm_origins[weather.recordId](extCell.region, extCell.gridX, extCell.gridY)
    if stormOrigin then
        local playerPos = util.vector3(self.position.x, self.position.y, 0)
        weather.stormDirection = (playerPos - util.vector3(stormOrigin[1], stormOrigin[2], 0)):normalize()
    end
    --ashstorms will autorevert to the Red Mountain direction by OpenMW if not set here
end

local function updateCustomWeatherProbabilities(extCell)
    if not extCell or not extCell.region or not openmw_region_overrides[extCell.region] then return end
    --or lastCell == extCell.id ? TODO
    local chanceOverrides = openmw_region_overrides[extCell.region](extCell.gridX, extCell.gridY)
    overrideRegionWeatherProbabilitiesWithGivenUpdates(chanceOverrides, extCell.region)
end

return {
    engineHandlers = {
        onInit = function(initData)
            setRegionCustomWeatherProbabilities()
        end,
        onUpdate = function(dt)
            local cell = self.cell
            if lastCell ~= cell.id then
                lastCell = cell.id
                outside = cell.isExterior or cell:hasTag('QuasiExterior')
            elseif dt == 0 then
                return
            end
            if outside then
                updateStormDirection(cell, core.weather.getCurrent(cell))
                updateStormDirection(cell, core.weather.getNext(cell))
                updateCustomWeatherProbabilities(cell)
            end
        end
    }
}
