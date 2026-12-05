function data()

    -- Abstand Vorsignal vor dem Hauptsignal bei "Hsig mit Vsig" (in Fahrtrichtung, m)
    -- falls das Vsig hinter dem Hsig steht: Vorzeichen umdrehen
    local VS_DISTANCE = -2.5

    local YEARS = { "1915", "1930", "1948" }
    local HS_HEIGHTS = { "_4m", "_6m", "_8m", "_10m", "_12m" }
    local VS_HEIGHTS = { "_3m", "_5m" }
    local ZS1_OFFSET_Z = { 1.3, 2.6, 4, 6, 8 }

    -- Hauptsignal: Modellname + Höhenindex (für Zs1)
    local function hsigModel(params, paramYear)
        local height = params.mw_form_height or 1

        local booms
        if paramYear == 1 and height > 2 then -- 1915 ab 8m: bis 3 Flügel
            booms = params.mw_form_booms_3 or 1
        else
            booms = params.mw_form_booms_2 or 1
        end

        local optik
        if booms == 1 then -- 1 Flügel: Hp0/Hp1
            optik = params.mw_form_optik_1 or 1
        elseif booms == 2 then -- 2 Flügel: Hp0/Hp1/Hp2
            optik = params.mw_form_optik_2 or 1
        else -- 3 Flügel: Hp0/Hp1/Hp2/Hp3
            optik = params.mw_form_optik_3 or 1
        end

        local signage
        if optik == 1 then
            signage = "_hp0"
        elseif optik == 2 or booms == 1 then -- Hp2 mit 1 Flügel gibt es nicht
            signage = "_hp1"
        elseif optik == 3 or booms == 2 then
            signage = "_hp2"
        else
            signage = "_hp3"
        end

        local negative = ""
        if params.mw_form_negative == 1 then
            negative = "_nf"
        end

        local boomSuffix = ""
        if booms == 2 then
            boomSuffix = "_2fl"
        elseif booms == 3 then
            boomSuffix = height < 3 and "_2fl" or "_3fl" -- bei 4/6m gibt es nur zwei Ausleger
        end

        return YEARS[paramYear] .. "_hsig" .. (HS_HEIGHTS[height] or HS_HEIGHTS[1]) .. signage .. negative .. boomSuffix, height
    end

    -- Vorsignal: Modellname
    local function vsigModel(params, paramYear)
        local height = params.mw_form_vs_height or 1
        local booms = paramYear > 1 and (params.mw_form_vs_booms or 1) or 1

        local optik
        if paramYear == 1 or booms == 1 then -- 1915 oder 1 Flügel: nur Vr0/Vr1
            optik = params.mw_form_vs_optik_2 or 1
        else
            optik = params.mw_form_vs_optik_3 or 1
        end

        local signage
        if optik == 1 then
            signage = "_vr0"
        elseif optik == 2 then
            signage = "_vr1"
        else
            signage = "_vr2"
        end

        -- _2fl erst ab 1930, und nur wenn gewählt oder durch _vr2 erzwungen
        local boomSuffix = ""
        if paramYear > 1 and (booms == 2 or signage == "_vr2") then
            boomSuffix = "_2fl"
        end

        return YEARS[paramYear] .. "_vsig" .. (VS_HEIGHTS[height] or VS_HEIGHTS[1]) .. signage .. boomSuffix
    end

    return {
        updateFn = function(captureParams, params)

            local isLeft = params.mw_form_trackpos == 1
            local offset_x = params.mw_form_offset_x or 0
            local offset_y = isLeft and 2.15 or -2.15
            -- Jahres-Varianten (yearFrom/yearTo): unsichtbare kommen mit defaultIndex = 1,
            -- der größte Wert ist der ausgewählte
            local paramYear = math.max(params.mw_form_year_1915 or 1, params.mw_form_year_1930 or 1, params.mw_form_year or 1)
            local paramForm = params.mw_form_type or 1 -- 1 Hsig, 2 Hsig mit Vsig, 3 Vsig

            local signalType = params.mw_form_waypoint == 1 and "WAYPOINT" or "PATH_SIGNAL"
            if params.mw_form_waypoint == 2 and params.mw_form_oneway == 1 then
                signalType = "ONE_WAY_PATH_SIGNAL"
            end

            local edgeModels = {}
            local function place(id, x, z)
                table.insert(edgeModels, {
                    edgeOffset = -offset_x,
                    model = {
                        id = id,
                        transf = { 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, x or 0, offset_y, z or 0, 1 }
                    }
                })
            end

            -- Hauptsignal (Typ 1 und 2)
            if paramForm ~= 3 then
                local hsMesh, height = hsigModel(params, paramYear)
                place(resolve(hsMesh .. ".mdl"))

                -- Zs1 - only from 1948
                if params.mw_form_zs1 == 2 then
                    place("optik_zs1.mdl", -0.35, ZS1_OFFSET_Z[height])
                end
            end

            -- Vorsignal (Typ 2: vor dem Hsig, Typ 3: allein)
            if paramForm ~= 1 then
                local vsMesh = vsigModel(params, paramYear)
                place(resolve(vsMesh .. ".mdl"), paramForm == 2 and VS_DISTANCE or 0)
            end

            if paramForm == 3 then
                signalType = "WAYPOINT"
            end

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
