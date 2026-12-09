local mod = {}

-- Teil des Dateinamens der Formsignal-Construction (Format des fileName im Modifier kann variieren)
local CON_FILE_PART = "infrastructure/signal/formsignale/formsignale.con"

-- Entfernt nur das Endjahr der Construction. Startjahr (1915) und die zeitlich gestaffelten
-- Jahres-Parameter (1915 / 1930 / ab 1948 alle Bauformen) bleiben unverändert;
-- mw_form_year hat bereits yearTo = 0 und bleibt damit ab 1948 dauerhaft verfügbar.
local function constructionModifier(fileName : string, data : ConstructionDesc) : ConstructionDesc
	if data == nil or string.find(fileName, CON_FILE_PART, 1, true) == nil then
		return data
	end

	if data.availability then
		data.availability.yearTo = 0
	end

	return data
end

mod.runFn = function(captureParams : NativeLuaTable, configDict : {{string, string}}, allModParams : {string : {string : integer}})
	local p = allModParams[getCurrentModId()] or {}
	-- Werte sind 1-basiert: 1 = Aus (Standard), 2 = An
	if (p.mw_form_always_available or 1) ~= 2 then
		return
	end

	addModifier("loadConstruction", constructionModifier)
end

return mod
