return {
	run = function()
		fassert(rawget(_G, "new_mod"), "`Nightwatch Protocol` encountered an error loading the Darktide Mod Framework.")

		new_mod("Nightwatch Protocol", {
			mod_script       = "Nightwatch Protocol/scripts/mods/Nightwatch Protocol/Nightwatch Protocol",
			mod_data         = "Nightwatch Protocol/scripts/mods/Nightwatch Protocol/Nightwatch Protocol_data",
			mod_localization = "Nightwatch Protocol/scripts/mods/Nightwatch Protocol/Nightwatch Protocol_localization",
		})
	end,
	version = "1.0.0",
	packages = {},
}
