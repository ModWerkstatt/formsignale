local mod = {}

-- Teil des Dateinamens der Formsignal-Construction (Format des fileName im Modifier kann variieren)
local CON_FILE_PART = "infrastructure/signal/formsignale/formsignale.con"

-- Jahres-Parameter, die nur in bestimmten Zeiträumen sichtbar sind. Bei "immer verfügbar"
-- werden sie entfernt; mw_form_year (alle drei Bauformen) ist dann dauerhaft sichtbar.
local LIMITED_YEAR_PARAMS : {string : boolean} = {
	["mw_form_year_1915"] = true,
	["mw_form_year_1930"] = true,
}

local function constructionModifier(fileName : string, data : ConstructionDesc) : ConstructionDesc
	if data == nil or string.find(fileName, CON_FILE_PART, 1, true) == nil then
		return data
	end

	data.availability = data.availability or {}
	data.availability.yearFrom = 0
	data.availability.yearTo = 0

	local newParams : {ScriptParam} = {}
	for _, param in ipairs(data.params or {}) do
		if not LIMITED_YEAR_PARAMS[param.key] then
			if param.key == "mw_form_year" then
				param.yearFrom = 0
				param.yearTo = 0
			end
			table.insert(newParams, param)
		end
	end
	data.params = newParams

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
