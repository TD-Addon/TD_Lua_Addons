-- NB: This file is shared between the MWSE and OpenMW implementations

local region_weather_chances = {
    ["Othreleth Woods Region"] = {
		clear = 25, cloudy = 25, foggy = 5, overcast = 10, rain = 15, -- Ash chance is set to 0 to prevent interference with sandstorms in SH
		thunder = 5, ash = 0, blight = 0, snow = 15, blizzard = 0,
	},
    ["Shipal-Shin Region"] = {
		clear = 50, cloudy = 15, foggy = 10, overcast = 5, rain = 3,
		thunder = 2, ash = 15, blight = 0, snow = 0, blizzard = 0,
	},
    ["Abecean Sea Region"] = {
		clear = 72, cloudy = 10, foggy = 5, overcast = 0, rain = 0,
		thunder = 10, ash = 3, blight = 0, snow = 0, blizzard = 0,
	},
    ["Stirk Isle Region"] = {
		clear = 72, cloudy = 10, foggy = 5, overcast = 0, rain = 0,
		thunder = 10, ash = 3, blight = 0, snow = 0, blizzard = 0,
	},
    ["Gilded Hills Region"] = {
		clear = 55, cloudy = 20, foggy = 0, overcast = 4, rain = 10,
		thunder = 8, ash = 3, blight = 0, snow = 0, blizzard = 0,
	},
    ["Gold Coast Region"] = {
		clear = 67, cloudy = 15, foggy = 0, overcast = 0, rain = 5,
		thunder = 10, ash = 3, blight = 0, snow = 0, blizzard = 0,
	},
}

local tropicalStorm = {
    fog = { landFogDayDepth = 1.7, landFogNightDepth = 1.9 },
    distantFog = { distance = .13, offset = 100 },
    sky = { cloudsMaxPercent = 1, cloudsSpeed = 10, cloudTexture = "Textures\\tx_sky_ashstorm.tga" },
    wind = 2,
    sound = "T_SndEnv_TropicalStorm",
	ambientSunriseColor = { r = 0.19833926856518, g = 0.19834020733833, b = 0.19834034144878 },
	ambientDayColor = { r = 0.26627615094185, g = 0.266282081604, b = 0.26628294587135 },
	ambientSunsetColor = { r = 0.21176472306252, g = 0.21176472306252, b = 0.21176472306252 },
	ambientNightColor = { r = 0.1051777228713, g = 0.11253328621387, b = 0.12334341555834 },
	skySunriseColor = { r = 0.3021180331707, g = 0.30640208721161, b = 0.31970238685608 },
	skyDayColor = { r = 0.43943184614182, g = 0.46728873252869, b = 0.51149290800095 },
	skySunsetColor = { r = 0.3021180331707, g = 0.30640208721161, b = 0.31970238685608 },
	skyNightColor = { r = 0.087008163332939, g = 0.090532593429089, b = 0.097644492983818 },
	fogSunriseColor = { r = 0.2162476927042, g = 0.23177614808083, b = 0.27332815527916 },	-- Should be changed to 10
	fogDayColor = { r = 0.32280033826828, g = 0.34984081983566, b = 0.39182490110397 },		-- 12
	fogSunsetColor = { r = 0.20606455206871, g = 0.21729429066181, b = 0.24860291182995 },	-- 9
	fogNightColor = { r = 0.07522377371788, g = 0.07911616563797, b = 0.086906954646111 },
	sunSunriseColor = { r = 0.10468751192093, g = 0.13780814409256, b = 0.21113251149654 },
	sunDayColor = { r = 0.19020310044289, g = 0.21166664361954, b = 0.24804016947746 },
	sunSunsetColor = { r = 0.10052275657654, g = 0.14052282273769, b = 0.19936349987984 },
	sunNightColor = { r = 0.038123168051243, g = 0.063679918646812, b = 0.11018896102905 },
	sundiscSunsetColor = { r = 0.50196081399918, g = 0.50196081399918, b = 0.50196081399918 },
}

local shipalSandstorm = {
    fog = { landFogDayDepth = 1.2, landFogNightDepth = 1.2 },
    distantFog = { distance = .14, offset = 85 },
    sky = { cloudsMaxPercent = 1, cloudsSpeed = 7, cloudTexture = "Textures\\tx_sky_ashstorm.tga" },
    wind = 0.8,
    sound = "T_SndEnv_SandStorm",
	ambientSunriseColor = { r = 0.21530009806156, g = 0.14550277590752, b = 0.11051461100578 },
	ambientDayColor = { r = 0.29153820872307, g = 0.19568987190723, b = 0.12980020046234 },
	ambientSunsetColor = { r = 0.15863129496574, g = 0.13118956983089, b = 0.10972380638123 },
	ambientNightColor = { r = 0.1754819303751, g = 0.14343112707138, b = 0.12481042742729 },
	skySunriseColor = { r = 0.37871468067169, g = 0.21166057884693, b = 0.14759901165962 },
	skyDayColor = { r = 0.50329428911209, g = 0.24587486684322, b = 0.064963988959789 },
	skySunsetColor = { r = 0.38184657692909, g = 0.22245298326015, b = 0.11584800481796 },
	skyNightColor = { r = 0.10468325763941, g = 0.076288469135761, b = 0.056556653231382 },
	fogSunriseColor = { r = 0.37871468067169, g = 0.21166057884693, b = 0.14759904146194 },
	fogDayColor = { r = 0.47953671216965, g = 0.25145751237869, b = 0.098600476980209 },
	fogSunsetColor = { r = 0.38184657692909, g = 0.22245298326015, b = 0.11584800481796 },
	fogNightColor = { r = 0.10807107388973, g = 0.075333394110203, b = 0.051505777984858 },
	sunSunriseColor = { r = 0.6495099067688, g = 0.31365808844566, b = 0.20876568555832 },
	sunDayColor = { r = 0.83064413070679, g = 0.50800108909607, b = 0.33096680045128 },
	sunSunsetColor = { r = 0.66355347633362, g = 0.34237751364708, b = 0.1470145881176 },
	sunNightColor = { r = 0.25221019983292, g = 0.20912343263626, b = 0.18309138715267 },
	sundiscSunsetColor = { r = 0.50196081399918, g = 0.50196081399918, b = 0.50196081399918 },
}

local region_storm_origins = {
	["ashstorm"] = function(regionID, cellGridX, cellGridY)
		local regionLow = regionID:lower()
		if regionLow == "armun ashlands region"
		or regionLow == "velothi mountains region" -- Should be changed to 'kragen moor region' in WBM
		or regionLow == "aanthirin region"
		or regionLow == "roth roryn region"
		or (regionLow == "othreleth woods region" and cellGridY <= -29 and cellGridY >= -38) then
			return {-132386.328, -200454.234} -- Should eventually be set to the large volcano west of Armun once it is made
		end
		return nil
	end,
	["shipalsandstorm"] = function(regionID, cellGridX, cellGridY)
		local regionLow = regionID:lower()
		if regionLow == "shipal-shin region"
		or ((regionLow == "othreleth woods region" or regionLow == "thirr valley region") and cellGridY <= -39 and cellGridY >= -50) then
			-- perhaps these should actually be tied to a function that effectively plots a circle a curve?
			return {-18932, -448768}
		end
		return nil
	end,
	["tropicalstorm"] = function(regionID, cellGridX, cellGridY)
		local regionLow = regionID:lower()
		if regionLow == "abecean sea region"
		or regionLow == "colovian highlands region"
		or regionLow == "dasek marsh region"
		or regionLow == "gilded hills region"
		or regionLow == "gold coast region"
		or regionLow == "kvetchi pass region"
		or regionLow == "stirk isle region" then
			return {-1347424.000, -490135.000}
		end
		return nil
	end
}

return {
    tropicalStorm = tropicalStorm,
    shipalSandstorm = shipalSandstorm,
	region_storm_origins = region_storm_origins,
	region_weather_chances = region_weather_chances,
}