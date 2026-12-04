function data()

	return {
		updateFn = function(captureParams, params)

		local isLeft = params.mw_form_trackpos == 1
        local sideSuffix = isLeft and "left" or "right"
        local offset_x = params.mw_form_offset_x or 0
        local offset_y = isLeft and 2.15 or -2.15
        local function validYear(v, max) -- depends on game year, might be only one value
            v = tonumber(v)
            if v and v >= 1 and v <= max and v == math.floor(v) then return v end
            return nil
        end
        local paramYear
        local gameYear = tonumber(params.year)
        if gameYear then -- Spieljahr bekannt: passenden Parameter nehmen
            if gameYear < 1930 then
                paramYear = validYear(params.mw_form_year_1915, 1)
            elseif gameYear < 1948 then
                paramYear = validYear(params.mw_form_year_1930, 2)
            else
                paramYear = validYear(params.mw_form_year, 3)
            end
        end
        paramYear = paramYear
            or validYear(params.mw_form_year_1915, 1)
            or validYear(params.mw_form_year_1930, 2)
            or validYear(params.mw_form_year, 3)
            or 3
        local paramForm = params.mw_form_type or 1
        local paramHeight
        if paramForm == 3 then -- Vsig
            paramHeight = params.mw_form_vs_height or 1
        else -- Hsig
            paramHeight = params.mw_form_height or 1
        end
        local paramBooms
        if paramYear == 1 and paramForm ~= 3 and paramHeight > 2 then -- 1915 ab 8m: bis 3 Flügel
            paramBooms = params.mw_form_booms_3 or 1
        else
            paramBooms = params.mw_form_booms_2 or 1
        end

        local paramOptik
        if paramBooms == 1 then -- 1 Flügel: Hp0/Hp1
            paramOptik = params.mw_form_optik_1 or 1
        elseif paramBooms == 2 then -- 2 Flügel: Hp0/Hp1/Hp2
            paramOptik = params.mw_form_optik_2 or 1
        else -- 3 Flügel: Hp0/Hp1/Hp2/Hp3
            paramOptik = params.mw_form_optik_3 or 1
        end

        local paramVsOptik
        if paramYear == 1 or paramBooms == 1 then -- 1915 oder 1 Flügel: nur Vr0/Vr1
            paramVsOptik = params.mw_form_vs_optik_2 or 1
        else
            paramVsOptik = params.mw_form_vs_optik_3 or 1
        end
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
        if params.mw_form_waypoint == 2 and params.mw_form_oneway == 1 then
            signalType = "ONE_WAY_PATH_SIGNAL"
        end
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
                signage = "_hp2"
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
            else
                signage = "_vr2"
            end
        end

        -- negative boom
        if isNegative and paramForm ~= 3 then
            negative = "_nf"            
        end

        -- booms
        if paramForm == 3 then
            -- Vorsignal: _2fl erst ab 1930, und nur wenn gewählt oder durch _vr2 erzwungen
            if paramYear > 1 and (paramBooms == 2 or signage == "_vr2") then
                booms = "_2fl"
            else
                booms = ""
            end
        elseif paramBooms == 2 then
            booms = "_2fl"
        elseif paramBooms == 3 then
            booms = "_3fl"
            if paramHeight < 3 then -- bei 4/6m gibt es nur zwei Ausleger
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
        if paramForm ~= 3 and paramBooms == 1 and paramOptik == 3 then
            if paramForm == 1 then
                signage = "_hp1" -- Hp2 - reset to Hp1
            else
                signage = "_vr1" -- Vr2 - reset to Vr1
            end
        end


        -- concatenate model
        local resultingMesh = year .. type .. poleHeight .. signage .. negative .. booms
debugPrint(resultingMesh)
		-- build it
		local edgeModels = {}
        table.insert(edgeModels, {
            edgeOffset = -offset_x,
            model = {
               id = resolve(resultingMesh .. ".mdl"),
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
