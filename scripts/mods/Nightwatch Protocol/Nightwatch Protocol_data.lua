local mod = get_mod("Nightwatch Protocol")
local function migrate_colour(id)
	if mod:get(id) ~= nil then
		return
	end

	local r = mod:get(id .. "_R")
	local g = mod:get(id .. "_G")
	local b = mod:get(id .. "_B")

	if type(r) == "number" and type(g) == "number" and type(b) == "number" then
		mod:set(id, { 255, r, g, b })
	end
end

migrate_colour("nwp_colour")



return {
	name = mod:localize("mod_name"),
	description = mod:localize("mod_description"),
	is_togglable = true,
	options = {
		widgets = {
			{
				setting_id = "nwp_general_group",
				type = "group",
				sub_widgets = {
					{ setting_id = "nwp_always_on",   type = "checkbox", default_value = false, title = "nwp_always_on", tooltip = "nwp_always_on_tooltip" },
					{ setting_id = "nwp_intensity",   type = "numeric", default_value = 12, range = { 1, 200 }, decimals_number = 0, title = "nwp_intensity",   tooltip = "nwp_intensity_tooltip" },
					{ setting_id = "nwp_spot_end",    type = "numeric", default_value = 26, range = { 5, 80 },  decimals_number = 0, title = "nwp_spot_end",    tooltip = "nwp_spot_end_tooltip" },
					{ setting_id = "nwp_falloff_end", type = "numeric", default_value = 30, range = { 5, 120 }, decimals_number = 0, title = "nwp_falloff_end", tooltip = "nwp_falloff_end_tooltip" },
					{ setting_id = "nwp_volumetric",  type = "numeric", default_value = 1,  range = { 0, 20 },  decimals_number = 1, title = "nwp_volumetric",  tooltip = "nwp_volumetric_tooltip" },
					{ setting_id = "nwp_colour",      type = "color",   default_value = { 255, 255, 255, 255 }, has_alpha = false, title = "nwp_colour" },
					{ setting_id = "nwp_debug",       type = "checkbox", default_value = false, title = "nwp_debug", tooltip = "nwp_debug_tooltip" },
				},
			},

			{
				setting_id = "nwp_mates_group",
				type = "group",
				sub_widgets = {
					{ setting_id = "nwp_teammates",       type = "checkbox", default_value = true, title = "nwp_teammates",       tooltip = "nwp_teammates_tooltip" },
					{ setting_id = "nwp_intensity_mates", type = "numeric",  default_value = 12, range = { 0, 200 }, decimals_number = 0, title = "nwp_intensity_mates", tooltip = "nwp_intensity_mates_tooltip" },
					{ setting_id = "nwp_mate_distance",   type = "numeric",  default_value = 25, range = { 5, 100 }, decimals_number = 0, title = "nwp_mate_distance",   tooltip = "nwp_mate_distance_tooltip" },
				},
			},
		},
	},
}
