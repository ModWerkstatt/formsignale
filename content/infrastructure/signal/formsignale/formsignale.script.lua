function data()

    local function pickParam(params, keyA, keyB, fallback)
        if type(params) == "table" then
            if params[keyA] ~= nil then
                return params[keyA]
            end
            if params[keyB] ~= nil then
                return params[keyB]
            end
        end
        return fallback
    end

	return {
		updateFn = function(captureParams, params)

		local isLeft = params.mw_form_trackpos == 1
        local sideSuffix = isLeft and "left" or "right"
        local offset_x = params.mw_form_offset_x or 0
        local offset_y = isLeft and 2.15 or -2.15
        local paramYear = params.mw_form_year or 1
        local paramForm = params.mw_form_type or 1
        local paramHeight
        if paramForm == 3 then -- Vsig
            paramHeight = params.mw_form_vs_height or 1
        else -- Hsig
            paramHeight = params.mw_form_height or 1
        end
        local paramOptik = (paramYear == 1)
            and pickParam(params, "mw_form_optik_3", "mw_form_optik_2", 1)
            or pickParam(params, "mw_form_optik_2", "mw_form_optik_3", 1)

        local paramBooms = (paramYear == 1)
            and pickParam(params, "mw_form_booms_3", "mw_form_booms_2", 1)
            or pickParam(params, "mw_form_booms_2", "mw_form_booms_3", 1)
        local paramVsOptik = params.mw_form_vs_optik or 1
        local isNegative = params.mw_form_negative == 1 or false
        local hasZs1 = params.mw_form_zs1 == 2 and paramForm ~= 3 or false
        local poleHeight
        local year
        local type
        local signage
        local negative = "" -- default empty
        local booms
        local zs1Offset_z
        local signalType = params.mw_form_waypoint == 1 and "WAYPOINT" or "PATH_SIGNAL"
        if paramForm == 3 then
            signalType = "WAYPOINT"
        end

        -- year
        if paramYear == 1 then
            year = "1915"
        elseif paramYear == 2 then
            year = "1930"
        elseif paramYear == 3 then
            year = "1948"
        end 

        -- type
        if paramForm == 1 then
            type = "_hsig"
        elseif paramForm == 2 then
            type = "_hsig_vsig"
        elseif paramForm == 3 then
            type = "_vsig"
        end

        -- height
        if paramForm == 1 then -- Hsig
            if paramHeight == 1 then
                poleHeight = "_4m"
            elseif paramHeight == 2 then
                poleHeight = "_6m"
            elseif paramHeight == 3 then
                poleHeight = "_8m"
            elseif paramHeight == 4 then
                poleHeight = "_10m"
            elseif paramHeight == 5 then
                poleHeight = "_12m"    
            end
        elseif paramForm == 2 then -- Hsig+Vsig
            poleHeight = "_12m" -- dummy
        elseif paramForm == 3 then -- Vsig
            if paramHeight == 1 then
                poleHeight = "_3m"
            elseif paramHeight == 2 then
                poleHeight = "_5m"
            end
        end

        -- signage
        if paramForm == 1 then -- Hsig
            if paramOptik == 1 then -- Hp0
                signage = "_hp0"
            elseif paramOptik == 2 then -- Hp1
                signage = "_hp1"
            elseif paramOptik == 3 then -- Hp2 
                if paramHeight < 3 then
                    signage = "_hp1"    
                else
                    signage = "_hp2"
                end
            elseif paramOptik == 4 then
                if paramHeight < 3 then
                    signage = "_hp1"
                else
                    signage = "_hp3"
                end

                if paramBooms < 2 then
                    signage = "_hp1"
                elseif paramBooms < 3 then
                    signage = "_hp2"
                end
            end
        elseif paramForm == 2 then -- Hsig+Vsig
            if paramOptik == 1 then
                signage = "_vr0"
            elseif paramOptik == 2 then
                signage = "_vr1"
            elseif paramOptik >= 3 then
                if paramYear == 1 then
                    signage = "_vr1"
                else
                    signage = "_vr2"
                end
            end
        elseif paramForm == 3 then -- Vsig
            if paramVsOptik == 1 then
                signage = "_vr0"
            elseif paramVsOptik == 2 then
                signage = "_vr1"
            elseif paramVsOptik >= 3 then
                if paramYear == 1 then
                    signage = "_vr1"
                else
                    signage = "_vr2"
                end
            end
        end

        -- negative boom
        if isNegative and paramForm ~= 3 then
            negative = "_nf"            
        end

        -- booms
        if paramBooms == 2 and paramForm ~= 3 then
            booms = "_2fl"
        elseif paramBooms == 3 and paramForm ~= 3 then
            booms = "_3fl"
            if paramHeight < 3 then -- for 4 or 6m we only have two booms
                booms = "_2fl"
            end
        else
            booms = ""
        end
        
        if hasZs1 then
            if paramHeight == 1 then
                zs1Offset_z = 1.3
            elseif paramHeight == 2 then
                zs1Offset_z = 2.6
            elseif paramHeight == 3 then
                zs1Offset_z = 4
            elseif paramHeight == 4 then
                zs1Offset_z = 6
            elseif paramHeight == 5 then
                zs1Offset_z = 8
            end
        end

        -- specials and exceptions
        if paramBooms == 1 and paramOptik == 3 then -- 1 boom but Hp2 - reset to Hp1
            signage = "_hp1"
        end


        -- concatenate model
        local resultingMesh = year .. type .. poleHeight .. signage .. negative .. booms

        -- BOC only fallback
        local modelPath = resultingMesh .. ".mdl"   -- ggf. mit Ordner-Präfix, wie es vorher war
        local resolvedId = modelPath
        if api and api.res and api.res.modelRep and api.res.modelRep.find(modelPath) == -1 then
            print("WARNUNG: Modell nicht gefunden: " .. modelPath)
        end
        -- EOC only fallback

		-- build it
		local edgeModels = {}
        table.insert(edgeModels, {
            edgeOffset = -offset_x,
            model = {
               id = resolvedId,
            	transf = { 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, offset_y, 0, 1 }
            }
        })

        -- Zs1 - only from 1948
        if hasZs1 then
            table.insert(edgeModels, {
                edgeOffset = -offset_x,
                model = {
                id = "optik_zs1.mdl",
                    transf = { 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, -0.35, offset_y, zs1Offset_z, 1 }
                }
            })
        end
        

        -- result
        local result = {}
        result.signal = {
		    soundevent = "",
			type = signalType,
	    }
        result.edgeModels = edgeModels
		result.cost = 20000
		result.maintenanceCost = 5000

		return result

	end
	}

end
