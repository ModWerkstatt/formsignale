function data()

	-- je nach Spieljahr ist nur einer der drei Jahres-Parameter sichtbar, das Spiel liefert aber
	-- alle (unsichtbare mit defaultIndex). Daher alle mit defaultIndex = 1 -> der größte Wert zählt
	local YEAR = "mw_form_year_1915/mw_form_year_1930/mw_form_year"

	return {
		availability = {
		    yearFrom = 1915,
				yearTo = 2000,
				notifyWhenAvailable = false,
		},
		description = {
			attributes = {
				cost = { 25000, -1, },
				maintenanceCost = { 2500, -1, },
				noise = { 0, -1, },
				pollution = { 0, -1, },
			},
			name = _("Formsignale"),
			description = _("Formsignale Desc"),
			icon = "icons/formsignale_icon_small.tga",
			previewIcon = "icons/formsignale_assets_preview@2x.tga",
		},
		menuCategory = {
			categories = {
				{
					category = "rail_signals",
					order = 710,
				},
			},
		},
		soundConfig = {
			builderAudioRes = "::/gui/construction/sound/buildoze_construction_small.builder_audio",
			soundSet = {
				name = "",
			},
		},
		updateScript = {
			fileName = "formsignale.script@updateFn",
			params = { },
		},
		configureHudIconsScript = {
			fileName = "::/gui/construction/construction_desc_hud_icons.script@configureDepotHudIconsFn",
			params = {
				depotType = "RAIL",
			}
		},
		isEdgeObject = true,
		buildMode = "MULTI",
		skipCollision = true,
		autoRemovable = false,
		snapping = {
			rail = true,
			road = false,
			water = false
		},
		edgeObject = {
			snapToTrack = true,
		},
		order = 1,
		params = {
			{
				key = "mw_form_year_1915",
				name = _("Jahr"),
				values = { "1915", },
				defaultIndex = 1,
				tooltip = _("tooltip_year"),
				uiType = "Button",
				displayMode = "Horizontal",
				yearFrom = 1915,
				yearTo = 1930,
				postConstructionModifiable = true,
			},
			{
				key = "mw_form_year_1930",
				name = _("Jahr"),
				values = { "1915", "1930", },
				defaultIndex = 1,
				tooltip = _("tooltip_year"),
				uiType = "Button",
				displayMode = "Horizontal",
				yearFrom = 1930,
				yearTo = 1948,
				postConstructionModifiable = true,
			},
			{
				key = "mw_form_year",
				name = _("Jahr"),
				values = { "1915", "1930", "1948", },
				defaultIndex = 1,
				tooltip = _("tooltip_year"),
				uiType = "Button",
				displayMode = "Horizontal",
				yearFrom = 1948,
				yearTo = 0,
				postConstructionModifiable = true,
			},
			{
				key = "mw_form_type",
				name = _("Masttyp"),
				values = { _("Hauptsignal"), _("Hsig mit Vsig"), _("Vorsignal"),},
				defaultIndex = 1,
				tooltip = _("tooltip_type"),
				uiType = "ComboBox",
				displayMode = "Horizontal",
				postConstructionModifiable = true,
			},
			{
				key = "mw_form_height",
				name = _("Masthoehe"),
				values = { "4", "6", "8", "10", "12", },
				defaultIndex = 1,
				tooltip = _("tooltip_height_hs"),
				uiType = "Button",
				displayMode = "Horizontal",
				postConstructionModifiable = true,
				checkEnabledScript = {
					fileName = "mw_signalkomponenten::/infrastructure/signal/mw_signalkomponenten/script/signal_construction.script@checkEnabledFn",
					params = {
						key = "mw_form_type",
        		threshold = "<3",
					},
				},
			},
			{
				key = "mw_form_vs_height",
				name = _("Masthoehe"),
				values = { "3m", "5m", },
				defaultIndex = 1,
				tooltip = _("tooltip_height_vs"),
				uiType = "Button",
				displayMode = "Horizontal",
				postConstructionModifiable = true,
				checkEnabledScript = {
					fileName = "mw_signalkomponenten::/infrastructure/signal/mw_signalkomponenten/script/signal_construction.script@checkEnabledFn",
					params = {
						key = "mw_form_type",
						threshold = "==3",
					},
				},
			},
			{
				key = "mw_form_booms_3",
				name = _("BoomTypeHs"),
				values = { _("1 Flügel"), _("2 Flügel"), _("3 Flügel"), },
				defaultIndex = 1,
				tooltip = _("tooltip_booms"),
				uiType = "Button",
				displayMode = "Horizontal",
				postConstructionModifiable = true,
				checkEnabledScript = {
					fileName = "mw_signalkomponenten::/infrastructure/signal/mw_signalkomponenten/script/signal_construction.script@checkEnabledFn",
					params = {
						key = YEAR .. ";mw_form_type;mw_form_height",
						threshold = "==1;<3;>2",
					},
				},
			},
			{
				key = "mw_form_booms_2",
				name = _("BoomTypeHs"),
				values = { _("1 Flügel"), _("2 Flügel"), },
				defaultIndex = 1,
				tooltip = _("tooltip_booms"),
				uiType = "Button",
				displayMode = "Horizontal",
				postConstructionModifiable = true,
				checkEnabledScript = {
					fileName = "mw_signalkomponenten::/infrastructure/signal/mw_signalkomponenten/script/signal_construction.script@checkEnabledFn",
					params = {
						key = YEAR .. "|" .. YEAR .. ";mw_form_type;mw_form_height",
						threshold = ">1|==1;<3;<3",
					},
				},
			},
			{
				key = "mw_form_optik_1",
				name = _("OptikTypeHs"),
				values = { _("Hp0"), _("Hp1"), },
				defaultIndex = 2,
				tooltip = _("tooltip_optik_hs"),
				uiType = "Button",
				displayMode = "Horizontal",
				postConstructionModifiable = true,
				checkEnabledScript = {
					fileName = "mw_signalkomponenten::/infrastructure/signal/mw_signalkomponenten/script/signal_construction.script@checkEnabledFn",
					params = {
						key = YEAR .. ";mw_form_type;mw_form_height;mw_form_booms_3|" .. YEAR .. ";mw_form_type;mw_form_height;mw_form_booms_2|" .. YEAR .. ";mw_form_type;mw_form_booms_2",
						threshold = "==1;<3;>2;==1|==1;<3;<3;==1|>1;<3;==1",
					},
				},
			},
			{
				key = "mw_form_optik_3",
				name = _("OptikTypeHs"),
				values = { _("Hp0"), _("Hp1"), _("Hp2"), _("Hp3"), },
				defaultIndex = 2,
				tooltip = _("tooltip_optik_hs"),
				uiType = "Button",
				displayMode = "Horizontal",
				postConstructionModifiable = true,
				checkEnabledScript = {
					fileName = "mw_signalkomponenten::/infrastructure/signal/mw_signalkomponenten/script/signal_construction.script@checkEnabledFn",
					params = {
						key = YEAR .. ";mw_form_type;mw_form_height;mw_form_booms_3",
						threshold = "==1;<3;>2;==3",
					},
				},
			},
			{
				key = "mw_form_optik_2",
				name = _("OptikTypeHs"),
				values = { _("Hp0"), _("Hp1"), _("Hp2"), },
				defaultIndex = 2,
				tooltip = _("tooltip_optik_hs"),
				uiType = "Button",
				displayMode = "Horizontal",
				postConstructionModifiable = true,
				checkEnabledScript = {
					fileName = "mw_signalkomponenten::/infrastructure/signal/mw_signalkomponenten/script/signal_construction.script@checkEnabledFn",
					params = {
						key = YEAR .. ";mw_form_type;mw_form_height;mw_form_booms_3|" .. YEAR .. ";mw_form_type;mw_form_height;mw_form_booms_2|" .. YEAR .. ";mw_form_type;mw_form_booms_2",
						threshold = "==1;<3;>2;==2|==1;<3;<3;==2|>1;<3;==2",
					},
				},
			},
			{
				key = "mw_form_vs_optik_3",
				name = _("OptikTypeVs"),
				values = { _("Vr0"), _("Vr1"), _("Vr2"), },
				defaultIndex = 2,
				tooltip = _("tooltip_optik_vs"),
				uiType = "Button",
				displayMode = "Horizontal",
				postConstructionModifiable = true,
				checkEnabledScript = {
					fileName = "mw_signalkomponenten::/infrastructure/signal/mw_signalkomponenten/script/signal_construction.script@checkEnabledFn",
					params = {
						key = YEAR .. ";mw_form_type;mw_form_booms_2",
						threshold = ">1;==3;==2",
					},
				},
			},
			{
				key = "mw_form_vs_optik_2",
				name = _("OptikTypeVs"),
				values = { _("Vr0"), _("Vr1"), },
				defaultIndex = 2,
				tooltip = _("tooltip_optik_vs"),
				uiType = "Button",
				displayMode = "Horizontal",
				postConstructionModifiable = true,
				checkEnabledScript = {
					fileName = "mw_signalkomponenten::/infrastructure/signal/mw_signalkomponenten/script/signal_construction.script@checkEnabledFn",
					params = {
						key = YEAR .. ";mw_form_type|" .. YEAR .. ";mw_form_type;mw_form_booms_2",
						threshold = "==1;==3|>1;==3;==1",
					},
				},
			},
			{
				key = "mw_form_negative",
				name = _("BoomNegative"),
				values = { _("Yes"), _("No"), },
				defaultIndex = 2,
				tooltip = _("tooltip_negative"),
				uiType = "Button",
				displayMode = "Horizontal",
				checkEnabledScript = {
					fileName = "mw_signalkomponenten::/infrastructure/signal/mw_signalkomponenten/script/signal_construction.script@checkEnabledFn",
					params = {
						key = YEAR .. ";mw_form_type",
        		threshold = "<3;<3",
					},
				},
			},
			{
				key = "mw_form_zs1",
				name = _("Zs1"),
				values = { _("Yes"), _("No"), },
				defaultIndex = 2,
				tooltip = _("tooltip_zs1"),
				uiType = "Button",
				displayMode = "Horizontal",
				checkEnabledScript = {
					fileName = "mw_signalkomponenten::/infrastructure/signal/mw_signalkomponenten/script/signal_construction.script@checkEnabledFn",
					params = {
						key = YEAR .. ";mw_form_type",
						threshold = "==3;<3",
					},
				},
			},			
			{
				key = "mw_form_trackpos",
				name = _("TrackPos"),
				values = { _("left"), _("right") },
				tooltip = _("tooltip_trackpos"),
				defaultIndex = 2,
				uiType = "Button",
				postConstructionModifiable = true,
				displayMode = "Horizontal",
				group = "generalParams",  
			},
			{
				key = "mw_form_waypoint",
				name = _("Waypoint"),
				values = { _("Yes"), _("No") },
				defaultIndex = 2,
				tooltip = _("tooltip_waypoint"),
				postConstructionModifiable = true,
				displayMode = "Horizontal",
				group = "generalParams",  
			},
			{
				key = "mw_form_oneway",
				name = _("OneWay"),
				values = { _("Yes"), _("No") },
				defaultIndex = 2,
				tooltip = _("tooltip_oneway"),
				postConstructionModifiable = true,
				group = "generalParams",
				displayMode = "Horizontal",
				checkEnabledScript = {
					fileName = "mw_signalkomponenten::/infrastructure/signal/mw_signalkomponenten/script/signal_construction.script@checkEnabledFn",
					params = {
						key = "mw_form_waypoint",
						threshold = "==2",
					},
				},
			},
			{
				key = "mw_form_offset_x",
				name = _("Offset"),
				uiType = "Slider",
				values = { _("0m"), _("1m"), _("2m"), _("3m"), _("4m"), _("5m"), _("6m"), _("7m"), _("8m"), _("9m"), _("10m"), _("11m"), _("12m"), _("13m"), _("14m"), _("15m"), _("16m"), _("17m"), _("18m"), _("19m"), _("20m"), },
				defaultIndex = 9,
				tooltip = _("tooltip_offset"),
				postConstructionModifiable = true,
				group = "generalParams",  
			},
		},
	}
end
