local content = require('openmw.content')
local core = require('openmw.core')
local util = require('openmw.util')
local weatherData = require('MWSE.mods.TamrielData.weatherdata')
local version_check = require('scripts.TamrielData.utils.version_check')

if not version_check.isFeatureSupported("weatherChanges") then
    return
end

local function makeCustomWeatherRecordFromSharedEngineData(templateName, sourceWeatherData)
    local result = {
        template = content.weathers.records[templateName],
        landFogDepth = {},
        ambientColor = {},
        fogColor = {},
        skyColor = {},
        sunColor = {}
    }
    result.landFogDepth.day = sourceWeatherData.fog.landFogDayDepth
    result.landFogDepth.night = sourceWeatherData.fog.landFogNightDepth
    result.landFogDepth.sunrise = sourceWeatherData.fog.landFogDayDepth
    result.landFogDepth.sunset = sourceWeatherData.fog.landFogDayDepth
    result.distantLandFogFactor = sourceWeatherData.distantFog.distance
    result.distantLandFogOffset = sourceWeatherData.distantFog.offset
    result.cloudsMaximumPercent = sourceWeatherData.sky.cloudsMaxPercent
    result.cloudSpeed = sourceWeatherData.sky.cloudsSpeed
    result.windSpeed = sourceWeatherData.wind
    result.ambientLoopSoundID = sourceWeatherData.sound
    result.ambientColor.day = util.color.rgb(sourceWeatherData.ambientDayColor.r, sourceWeatherData.ambientDayColor.g, sourceWeatherData.ambientDayColor.b)
    result.ambientColor.night = util.color.rgb(sourceWeatherData.ambientNightColor.r, sourceWeatherData.ambientNightColor.g, sourceWeatherData.ambientNightColor.b)
    result.ambientColor.sunrise = util.color.rgb(sourceWeatherData.ambientSunriseColor.r, sourceWeatherData.ambientSunriseColor.g, sourceWeatherData.ambientSunriseColor.b)
    result.ambientColor.sunset = util.color.rgb(sourceWeatherData.ambientSunsetColor.r, sourceWeatherData.ambientSunsetColor.g, sourceWeatherData.ambientSunsetColor.b)
    result.fogColor.day = util.color.rgb(sourceWeatherData.fogDayColor.r, sourceWeatherData.fogDayColor.g, sourceWeatherData.fogDayColor.b)
    result.fogColor.night = util.color.rgb(sourceWeatherData.fogNightColor.r, sourceWeatherData.fogNightColor.g, sourceWeatherData.fogNightColor.b)
    result.fogColor.sunrise = util.color.rgb(sourceWeatherData.fogSunriseColor.r, sourceWeatherData.fogSunriseColor.g, sourceWeatherData.fogSunriseColor.b)
    result.fogColor.sunset = util.color.rgb(sourceWeatherData.fogSunsetColor.r, sourceWeatherData.fogSunsetColor.g, sourceWeatherData.fogSunsetColor.b)
    result.skyColor.day = util.color.rgb(sourceWeatherData.skyDayColor.r, sourceWeatherData.skyDayColor.g, sourceWeatherData.skyDayColor.b)
    result.skyColor.night = util.color.rgb(sourceWeatherData.skyNightColor.r, sourceWeatherData.skyNightColor.g, sourceWeatherData.skyNightColor.b)
    result.skyColor.sunrise = util.color.rgb(sourceWeatherData.skySunriseColor.r, sourceWeatherData.skySunriseColor.g, sourceWeatherData.skySunriseColor.b)
    result.skyColor.sunset = util.color.rgb(sourceWeatherData.skySunsetColor.r, sourceWeatherData.skySunsetColor.g, sourceWeatherData.skySunsetColor.b)
    result.sunColor.day = util.color.rgb(sourceWeatherData.sunDayColor.r, sourceWeatherData.sunDayColor.g, sourceWeatherData.sunDayColor.b)
    result.sunColor.night = util.color.rgb(sourceWeatherData.sunNightColor.r, sourceWeatherData.sunNightColor.g, sourceWeatherData.sunNightColor.b)
    result.sunColor.sunrise = util.color.rgb(sourceWeatherData.sunSunriseColor.r, sourceWeatherData.sunSunriseColor.g, sourceWeatherData.sunSunriseColor.b)
    result.sunColor.sunset = util.color.rgb(sourceWeatherData.sunSunsetColor.r, sourceWeatherData.sunSunsetColor.g, sourceWeatherData.sunSunsetColor.b)
    result.sunDiscSunsetColor = util.color.rgb(sourceWeatherData.sundiscSunsetColor.r, sourceWeatherData.sundiscSunsetColor.g, sourceWeatherData.sundiscSunsetColor.b)
    return result
end

local function createTropicalStorm()
    local newWeatherRecord = makeCustomWeatherRecordFromSharedEngineData('ashstorm', weatherData.tropicalStorm)
    newWeatherRecord.cloudTexture = "textures/Tx_Sky_Rainy.tga"
    newWeatherRecord.particleEffect = "meshes/td/td_tropical_cloud.nif"
    return newWeatherRecord
end

local function createSandstorm()
    local newWeatherRecord = makeCustomWeatherRecordFromSharedEngineData('ashstorm', weatherData.sandstorm)
    newWeatherRecord.cloudTexture = "textures/tx_sky_ashstorm.tga"
    newWeatherRecord.particleEffect = "meshes/td/td_sh_sand_cloud.nif"
    return newWeatherRecord
end

local function createSporefall()
    local newWeatherRecord = makeCustomWeatherRecordFromSharedEngineData('snow', weatherData.sporefall)
    newWeatherRecord.cloudTexture = "textures/tx_sky_foggy.tga"
    newWeatherRecord.particleEffect = "meshes/td/td_weather_ow_spores.nif"
    newWeatherRecord.canUseTorches = true
    return newWeatherRecord
end

local function addWeathers()
    local weathers = content.magicEffects.weathers
    content.weathers.records.tropicalStorm = createTropicalStorm()
    content.weathers.records.sandstorm = createSandstorm()
    content.weathers.records.sporefall = createSporefall()
end

return {
    engineHandlers = {
        onContentFilesLoaded = function()
            if version_check.isFeatureEnabled('weatherChanges') then
                addWeathers()
            end
        end
    }
}
