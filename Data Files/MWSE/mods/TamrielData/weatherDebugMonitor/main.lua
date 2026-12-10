local weatherMonitorMenuTag = "weatherMonitor:Menu"

local function getNewWeatherData()
    local result = {}

    local region = tes3.getRegion()
    local cell = tes3.getPlayerCell()

    table.insert(result, "Region: " .. tostring(region.id))

    table.insert(result, "Cell: " .. tostring(cell.name))
    if not cell.isInterior then
        table.insert(result, "      [" .. tostring(cell.gridX) .. ", " .. tostring(cell.gridY) .. "]")
    end

    table.insert(result, "probabilities:")
    table.insert(result, "      Ash: " .. tostring(region.weatherChanceAsh))
    table.insert(result, "      Blight: " .. tostring(region.weatherChanceBlight))
    table.insert(result, "      Blizzard: " .. tostring(region.weatherChanceBlizzard))
    table.insert(result, "      Clear: " .. tostring(region.weatherChanceClear))
    table.insert(result, "      Cloudy: " .. tostring(region.weatherChanceCloudy))
    table.insert(result, "      Foggy: " .. tostring(region.weatherChanceFoggy))
    table.insert(result, "      Overcast: " .. tostring(region.weatherChanceOvercast))
    table.insert(result, "      Rain: " .. tostring(region.weatherChanceRain))
    table.insert(result, "      Snow: " .. tostring(region.weatherChanceSnow))
    table.insert(result, "      Thunder: " .. tostring(region.weatherChanceThunder))

    local currentWeather = region.weather
    table.insert(result, "current weather:")
    table.insert(result, "      " .. tostring(currentWeather.name))
    table.insert(result, "          storm origin: " .. tostring(currentWeather.stormOrigin))
    local currentController = currentWeather.controller
    local nextWeather = currentController.nextWeather
    if nextWeather then
        table.insert(result, "next weather:")
        table.insert(result, "      " .. tostring(nextWeather.name))
        table.insert(result, "          storm origin: " .. tostring(nextWeather.stormOrigin))
    else
        table.insert(result, "next weather: nil")
    end
    table.insert(result, "transition: " .. tostring(currentController.transitionScalar))
    table.insert(result, "hoursBetweenWeatherChanges: " .. tostring(currentController.hoursBetweenWeatherChanges))
    table.insert(result, "daysRemaining: " .. tostring(currentController.daysRemaining) .. ", hoursRemaining: " .. tostring(currentController.hoursRemaining))

    return result
end

local function getWeatherDataText()
    local textLinesToDisplay = getNewWeatherData()
    local result = ""
    for _, line in pairs(textLinesToDisplay) do
        result = result .. line .. "\n"
    end
    return result
end

local function createMenu()
    local menu = tes3ui.findHelpLayerMenu(weatherMonitorMenuTag)

    if not menu then
        menu = tes3ui.createHelpLayerMenu{id=weatherMonitorMenuTag}
        menu:destroyChildren()
        menu:createLabel()
        menu.absolutePosAlignX = 0.98
        menu.absolutePosAlignY = 0.04
        menu.autoWidth = false
        menu.autoHeight = false
        menu.width = 450
        menu.height = 400
        menu.paddingLeft = 8
        menu.paddingRight = 8
        menu.paddingTop = 8
        menu.paddingBottom = 8
        menu.alpha = 0.8
        menu.visible = false
    end

    return menu
end

local lastUpdate = 0
local function updateMenu()
    if (os.clock() - lastUpdate) >= 0.5 then

        local menu = createMenu()
        menu.children[1].text = getWeatherDataText()
        menu:updateLayout()
        menu.visible = true

        lastUpdate = os.clock()
    end
end

local function destroyMenu()
    local menu = tes3ui.findHelpLayerMenu(weatherMonitorMenuTag)
    if menu then
        menu:destroy()
    end
end

local weatherMonitorEnabled = false
local function onKeyDownY()
    if tes3ui.menuMode() then return end

    event.unregister("simulate", updateMenu)

    weatherMonitorEnabled = (not weatherMonitorEnabled)

    if not weatherMonitorEnabled then
        destroyMenu()
        return
    end

    event.register("simulate", updateMenu)
end
event.register("keyDown", onKeyDownY, { filter = tes3.scanCode.y })