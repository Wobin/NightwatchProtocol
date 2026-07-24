return {
	mod_name = {
		en = "Nightwatch Protocol",
	},
	mod_description = {
		en = "Lights the shield lamps. The Arbitrator riot shield and the Ogryn slab shield both carry lamp housings that the game never switches on - this brings them up automatically in Lights Out and Ventilation Purge missions, or all the time if you prefer.",
	},

	nwp_always_on = {
		en = "Always on",
	},
	nwp_always_on_tooltip = {
		en = "Keep the lamps lit in every mission instead of only in darkness conditions.",
	},
	nwp_teammates = {
		en = "Light teammates' shields",
	},
	nwp_teammates_tooltip = {
		en = "Also light shields carried by other players. Entirely local - they do not need the mod.",
	},

	nwp_intensity = {
		en = "Brightness",
	},
	nwp_intensity_tooltip = {
		en = "Light output in lumens. The vanilla weapon flashlight sits at 12.",
	},
	nwp_intensity_mates = {
		en = "Brightness, teammates",
	},
	nwp_intensity_mates_tooltip = {
		en = "Separate brightness for shields carried by other players, so a squadmate's lamp swinging past does not dazzle you. Set to 0 to leave their shields lit but effectively invisible. Only applies while 'Light teammates' shields' is on.",
	},

	nwp_spot_end = {
		en = "Beam width",
	},
	nwp_spot_end_tooltip = {
		en = "Outer cone angle in degrees. Lower is a tighter, further-reaching beam.",
	},

	nwp_colour_R = {
		en = "Lamp colour red",
	},
	nwp_colour_G = {
		en = "Lamp colour green",
	},
	nwp_colour_B = {
		en = "Lamp colour blue",
	},

	nwp_general_group = {
		en = "General",
	},
	nwp_mates_group = {
		en = "Other players' shields",
	},
	nwp_mate_distance = {
		en = "Range (metres)",
	},
	nwp_mate_distance_tooltip = {
		en = "Stop lighting another player's shield once they are further away than this. A lamp across the map contributes nothing you can use and still costs to render, so keeping this modest is the cheapest setting here.",
	},

	nwp_falloff_end = {
		en = "Reach (metres)",
	},
	nwp_falloff_end_tooltip = {
		en = "How far your own beam throws. Other players' shields are always given half this reach, since a distant beam is light pollution rather than illumination.",
	},
	nwp_volumetric = {
		en = "Beam haze",
	},
	nwp_volumetric_tooltip = {
		en = "How strongly the beam lights up airborne haze. Needs Volumetric Fog Quality set to Medium or higher in the game's graphics options - on Low the game excludes lamps like these from fog entirely, and this slider will do nothing. It also only shows where a level actually has fog.",
	},
	nwp_debug = {
		en = "Debug logging",
	},
	nwp_debug_tooltip = {
		en = "Logs what the mod resolves for each shield. Turn on before reporting a problem, then use the /nwp_probe chat command and include what it prints.",
	},
}
