local menu = require('openmw.menu')
if menu.getState() ~= menu.STATE.NoGame then
    return
end

local core = require('openmw.core')
local l10n = core.l10n("TamrielData")
local feature_data = require("scripts.TamrielData.utils.feature_data")
local version_check = require("scripts.TamrielData.utils.version_check")
local menu_popup = require('scripts.TamrielData.utils.menu_popup')

local POPUP_DELAY =  60

local function listEnabledButUnsupportedFeatures()
    local result = {}
    for featureName, _ in pairs(feature_data) do
        if version_check.isFeatureEnabled(featureName) and not version_check.isFeatureSupported(featureName) then
            table.insert(result, featureName)
        end
    end
    return result
end

local popups = {}
local countUntilPopups = 0

local handlers = menu_popup.getKeyEventHandlersForClosingPopups(popups)
handlers.onFrame = function(dt)
    if countUntilPopups > POPUP_DELAY then return end
    if countUntilPopups == POPUP_DELAY then
        if core.contentFiles and not core.contentFiles.has("Tamriel_Data.esm") then
            table.insert(popups, menu_popup.popup(
                l10n("TamrielData_main_modName"),
                l10n("TamrielData_main_noEsmLoaded")))
        end

        local mwseLoadSucceeded, _ = pcall(
            function()
                require('MWSE.mods.TamrielData.magicdata')
                require('MWSE.mods.TamrielData.weatherdata')
            end)
        if not mwseLoadSucceeded then
            table.insert(popups, menu_popup.popup(
                l10n("TamrielData_main_mwseLuaMissing_Header"),
                l10n("TamrielData_main_mwseLuaMissing_Description")))
        end

        local wrongFeatures = listEnabledButUnsupportedFeatures()
        if #wrongFeatures > 0 then
            local featuresWithApiMissing = ""
            for _, name in pairs(wrongFeatures) do
                featuresWithApiMissing = featuresWithApiMissing .. string.format(
                    "\n- %s (%s)",
                    name,
                    feature_data[name].requiredLuaApi)
            end
            table.insert(
                popups,
                menu_popup.popup(
                    l10n("TamrielData_main_luaVersionMismatch_Header"),
                    l10n("TamrielData_main_luaVersionMismatch_Description",
                    { currentRevision = core.API_REVISION, features = featuresWithApiMissing })))
        end
    end
    countUntilPopups = countUntilPopups + 1
end

return {
    engineHandlers = handlers
}