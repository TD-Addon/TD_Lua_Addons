local ui = require('openmw.ui')
local util = require('openmw.util')
local I = require('openmw.interfaces')
local core = require('openmw.core')
local openmwConstants = require('scripts.omw.mwui.constants')
local self = require('openmw.self')
local calendar = require('openmw_aux.calendar')
local weatherData = require('MWSE.mods.TamrielData.weatherdata')
local input = require('openmw.input')

local function getColorFromGameSettings(colorTag)
    local result = core.getGMST(colorTag)
    local rgb = {}
    for color in string.gmatch(result, '(%d+)') do
        table.insert(rgb, tonumber(color))
    end
    if #rgb ~= 3 then
        print("UNEXPECTED COLOR: rgb of size=", #rgb)
        return util.color.rgb(1, 1, 1)
    end
    return util.color.rgb(rgb[1] / 255, rgb[2] / 255, rgb[3] / 255)
end

local C = {
    textSizeDebug = openmwConstants.textNormalSize * 0.95,
    fontColorJournalNormalText = getColorFromGameSettings("FontColor_color_background"),
    fontColorJournalButtonIdle = util.color.rgb(60 / 255, 24 / 255, 4 / 255),
    fontColorJournalButtonOver = util.color.rgb(127 / 255, 52 / 255, 8 / 255),
    fontColorJournalButtonShadow = util.color.rgb(234 / 255, 210 / 255, 175 / 255),
    fontColorJournalButtonPressed = util.color.rgb(255 / 255, 255 / 255, 189 / 255),
    fontColorJournalEntryHeader = util.color.rgb(153 / 255, 0 / 255, 0 / 255),
    fontColorJournalLinkIdle = getColorFromGameSettings("FontColor_color_journal_link"),
    fontColorJournalLinkOver = getColorFromGameSettings("FontColor_color_journal_link_over"),
    fontColorJournalLinkPressed = getColorFromGameSettings("FontColor_color_journal_link_pressed"),
    fontColorInactiveIdle = util.color.rgb(51 / 255, 51 / 255, 51 / 255),
    fontColorInactiveOver = util.color.rgb(102 / 255, 102 / 255, 102 / 255),
    fontColorInactivePressed = util.color.rgb(127 / 255, 127 / 255, 127 / 255),
    fontColorActor = util.color.rgb(0 / 255, 51 / 255, 0 / 255),
    paperLikeColor = getColorFromGameSettings("FontColor_color_normal"),
    paperLikeColorLighter = getColorFromGameSettings("FontColor_color_normal_over"),
    paperLikeColorPressed = getColorFromGameSettings("FontColor_color_normal_pressed"),
    whiteTexture = ui.texture { path = 'white' },
}

local debugWindow = nil
local textLinesToDisplay = {}

local function createDebugWindow()
    return ui.create(
        {
            layer = 'Windows',
            template = I.MWUI.templates.boxTransparent,
            props = {
                relativePosition = util.vector2(0.995,0.87),
                anchor = util.vector2(1.0, 1.0),
            },
            content = ui.content {
                {
                    name = "tooltipPaddingContainer",
                    template = I.MWUI.templates.padding,
                    content = ui.content {
                        {
                            name = "tooltipLineArranger",
                            type = ui.TYPE.Flex,
                            props = {
                                autoSize = true,
                                horizontal = false,
                            },
                        },
                    },
                },
            },
        })
end

local function updateDebugWindow()
    if debugWindow == nil then
        debugWindow = createDebugWindow()
    end

    local lines = {}
    for _, line in pairs(textLinesToDisplay) do
        table.insert(
            lines,
            {
                name = "tooltipPrimaryLine",
                type = ui.TYPE.Text,
                props = {
                    textSize = C.textSizeDebug,
                    textColor = C.paperLikeColor,
                    text = line,
                    visible = true,
                },
            })
    end
    debugWindow.layout.content.tooltipPaddingContainer.content.tooltipLineArranger.content = ui.content(lines)

    debugWindow:update()
end

local function getWeatherProbabilitiesLines()
    local currentRegionName = self.cell.region
    local region = core.regions.records[currentRegionName]

    local sortedProbs = {}

    for weatherId, value in pairs(region.weatherProbabilities) do
        table.insert(sortedProbs, weatherId .. ":" .. value)--string.sub(weatherId, 1, 1) .. ":" .. value)
    end
    table.sort(sortedProbs)
    return sortedProbs
end

local function getStormDirectionRounded(weatherRecord)
    if not weatherRecord then return "nil" end
    return "(" .. string.sub(tostring(weatherRecord.stormDirection.x), 1, 5) .. ", " .. string.sub(tostring(weatherRecord.stormDirection.y), 1, 5) .. ")"
end

local function updateDebugDataToDisplay()
    local currentRegionName = self.cell.region
    textLinesToDisplay = {}
    table.insert(textLinesToDisplay, "Region: " .. tostring(currentRegionName) .. "    Time: " .. calendar.formatGameTime('%H:%M'))
    table.insert(textLinesToDisplay, "Cell: " .. tostring(self.cell.name))
    table.insert(textLinesToDisplay, "      " .. tostring(self.cell))

    table.insert(textLinesToDisplay, "probabilities:")
    for _, line in pairs(getWeatherProbabilitiesLines()) do
        table.insert(textLinesToDisplay, "      " .. line)
    end

    local currentWeather = core.weather.getCurrent(self.cell)
    table.insert(textLinesToDisplay, "current weather: " .. tostring(currentWeather) .. " stormDirection: " .. tostring(getStormDirectionRounded(currentWeather)))
    table.insert(textLinesToDisplay, "weather transition: " ..  tostring(core.weather.getTransition(self.cell)))
    local nextWeather = core.weather.getNext(self.cell)
    table.insert(textLinesToDisplay, "next weather: " .. tostring(nextWeather) .. " stormDirection: " .. tostring(getStormDirectionRounded(nextWeather)))
    table.insert(textLinesToDisplay, "")
    table.insert(textLinesToDisplay, "[M]:switch probabilities, [K]:switch ashstorm")
end



local weatherProbabilitiesToggled = true


local function adjustWeatherChancesForNoSnowReplacementSupport(chanceData)
    --spread the probabilities of Snow weather among other non-zero chances until OpenMW supports snow modifications
    while chanceData[10] > 0 do
        for i = 2, #chanceData, 1 do
            if chanceData[i] > 0 and chanceData[10] > 0 then
                chanceData[10] = chanceData[10] - 1
                chanceData[i] = chanceData[i] + 1
            end
        end
    end
end

local function changeRegionWeatherChances()
    local region = core.regions.records["shipal-shin region"]
    if region then
        region:setProbability("ashstorm", 0)
        region:setProbability("blight", 0)
        region:setProbability("blizzard", 0)
        region:setProbability("clear", 0)
        region:setProbability("cloudy", 0)
        region:setProbability("foggy", 0)
        region:setProbability("overcast", 0)
        region:setProbability("rain", 0)
        region:setProbability("snow", 0)
        region:setProbability("thunderstorm", 0)
        region:setProbability("tropicalstorm", 0)
        region:setProbability("shipalsandstorm", 100)
    end
    region = core.regions.records["armun ashlands region"]
    if region then
        region:setProbability("ashstorm", 100)
        region:setProbability("blight", 0)
        region:setProbability("blizzard", 0)
        region:setProbability("clear", 0)
        region:setProbability("cloudy", 0)
        region:setProbability("foggy", 0)
        region:setProbability("overcast", 0)
        region:setProbability("rain", 0)
        region:setProbability("snow", 0)
        region:setProbability("thunderstorm", 0)
        region:setProbability("tropicalstorm", 0)
        region:setProbability("shipalsandstorm", 0)
    end
    region = core.regions.records["gold coast region"]
    if region then
        region:setProbability("ashstorm", 0)
        region:setProbability("blight", 0)
        region:setProbability("blizzard", 0)
        region:setProbability("clear", 0)
        region:setProbability("cloudy", 0)
        region:setProbability("foggy", 0)
        region:setProbability("overcast", 0)
        region:setProbability("rain", 0)
        region:setProbability("snow", 0)
        region:setProbability("thunderstorm", 0)
        region:setProbability("tropicalstorm", 100)
        region:setProbability("shipalsandstorm", 0)
    end
end

local function restoreDefaultWeatherChances()
	for v, _ in pairs(weatherData.region_weather_chances) do
        local regionID = string.lower(v)
        local region = core.regions.records[regionID]
        if region then
            region:resetProbability()
        end
    end
    local region = core.regions.records["armun ashlands region"]
    if region then
        region:resetProbability()
    end
    region = core.regions.records["shipal-shin region"]
    if region then
        region:resetProbability()
    end
    region = core.regions.records["gilded hills region"]
    if region then
        region:resetProbability()
    end
end

local function changeRegionWeatherProbabilities()
    local currentRegionName = self.cell.region
    local region = core.regions.records[currentRegionName]

    weatherProbabilitiesToggled = not weatherProbabilitiesToggled
    if weatherProbabilitiesToggled then
        print("reset weather in", currentRegionName)
        restoreDefaultWeatherChances()
    else
        print("set weather in", currentRegionName)
        changeRegionWeatherChances()
    end
end

local function testWeatherRecord()
    core.weather.changeWeather(self.cell.region, core.weather.records['ashstorm'])
end



return {
    engineHandlers = {
        onUpdate = function()
            if not(self.cell.isExterior or self.cell:hasTag('QuasiExterior')) then
                return
            end
            updateDebugDataToDisplay()
            updateDebugWindow()
        end,
        onKeyPress = function(key)
            if key.code == input.KEY.M then
                changeRegionWeatherProbabilities()
            elseif key.code == input.KEY.K then
                testWeatherRecord()
            end
        end
    }
}