--[[
	Name: Nightwatch Protocol
	Author: Wobin
	Date: 20/08/2026
]]--

local mod = get_mod("Nightwatch Protocol")

mod.colour_channel = function(id, index, default)
	local c = mod:get(id)

	if type(c) == "table" and #c >= 4 then
		return c[index + 1]
	end

	local suffix = (index == 1 and "_R") or (index == 2 and "_G") or "_B"
	local v = mod:get(id .. suffix)

	return type(v) == "number" and v or default
end

mod.version = mod.get_metadata and mod:get_metadata("version") or "unknown"

local Unit_alive = Unit.alive
local Unit_world_position = Unit.world_position
local Vector3_length = Vector3.length
local ScriptUnit_has_extension = ScriptUnit.has_extension
local ScriptUnit_extension = ScriptUnit.extension
local pairs = pairs
local next = next

local UPDATE_INTERVAL = 0.25

local MATE_REACH_SCALE = 0.5
local SPOT_START_DEG = 2
local CAST_SHADOWS = false
local RIGID_LINK = true

local SETTINGS_VERSION = 3

mod.log_debug = function(self, fmt, ...)
	if mod._debug then
		self:info(fmt, ...)
	end
end

local BASE = "Nightwatch Protocol/scripts/mods/Nightwatch Protocol/modules/"
local Shields = mod:io_dofile(BASE .. "shields")
local Lamp = mod:io_dofile(BASE .. "lamp")

local LIGHT_PACKAGE = Lamp.LIGHT_UNIT

local _accum = 0
local _states = {}
local _settings = nil
local _mutator_utility = nil
local _package_loaded = false

-- ─────────────────────────────────────────────────────────────────────

mod.ensure_package = function()
	if _package_loaded then
		return
	end

	_package_loaded = true

	mod:load_package(LIGHT_PACKAGE)
	mod:log_debug("ensure_package: requested %s", LIGHT_PACKAGE)
end

mod.package_ready = function()
	return mod:package_status(LIGHT_PACKAGE) == "loaded"
end

mod.release_package = function()
	if not _package_loaded then
		return
	end

	_package_loaded = false

	mod:unload_package(LIGHT_PACKAGE)
	mod:log_debug("release_package: released %s", LIGHT_PACKAGE)
end

local function level_is_dark()
	if _mutator_utility == nil then
		local ok, module = pcall(require, "scripts/utilities/mutator/mutator_utility")

		_mutator_utility = (ok and module) or false
	end

	if not _mutator_utility then
		return false
	end

	return _mutator_utility.is_current_level_dark() == true
end

local LEGACY_SUFFIXES = {
	"_off_x", "_off_y", "_off_z", "_aim_x", "_aim_y", "_aim_z", "_spread",
	"_ox", "_oy", "_oz", "_ax", "_ay", "_az", "_sep",
	"_px", "_py", "_pz", "_gap",
	"_tx", "_ty", "_tz", "_rx", "_ry", "_rz", "_tgap",
}

local LEGACY_KEYS = {
	"nwp_spot_start", "nwp_cast_shadows", "nwp_rigid_link", "nwp_tuning_group",
}

local function clear_legacy_settings()
	local n = 0

	for i = 1, #Shields.FAMILIES do
		local id = Shields.FAMILIES[i]

		for j = 1, #LEGACY_SUFFIXES do
			if mod:get("nwp_" .. id .. LEGACY_SUFFIXES[j]) ~= nil then
				pcall(mod.set, mod, "nwp_" .. id .. LEGACY_SUFFIXES[j], nil)
				n = n + 1
			end
		end
	end

	for i = 1, #LEGACY_KEYS do
		if mod:get(LEGACY_KEYS[i]) ~= nil then
			pcall(mod.set, mod, LEGACY_KEYS[i], nil)
			n = n + 1
		end
	end

	return n
end

mod.clear_legacy_settings = clear_legacy_settings

local function apply_settings_version()
	if mod:get("nwp_settings_version") == SETTINGS_VERSION then
		return
	end

	local n = clear_legacy_settings()

	mod:set("nwp_settings_version", SETTINGS_VERSION)
	mod:info("Nightwatch Protocol: cleared %d retired setting(s) (settings version %d)", n, SETTINGS_VERSION)
end

local function refresh_settings()
	_settings = {
		always_on = mod:get("nwp_always_on") == true,
		teammates = mod:get("nwp_teammates") == true,
		intensity = mod:get("nwp_intensity") or 12,
		intensity_mates = mod:get("nwp_intensity_mates") or 12,
		mate_distance = mod:get("nwp_mate_distance") or 25,
		spot_start_deg = SPOT_START_DEG,
		spot_end_deg = mod:get("nwp_spot_end") or 26,
		falloff_end = mod:get("nwp_falloff_end") or 30,
		volumetric = mod:get("nwp_volumetric") or 1,
		cast_shadows = CAST_SHADOWS,
		rigid_link = RIGID_LINK,
		colour = {
			mod.colour_channel("nwp_colour", 1, 255) / 255,
			mod.colour_channel("nwp_colour", 2, 255) / 255,
			mod.colour_channel("nwp_colour", 3, 255) / 255,
		},
	}

	mod._debug = mod:get("nwp_debug") == true
end

local function settings_for(computed, is_local)
	local s = _settings
	local intensity = s.intensity
	local falloff_end = s.falloff_end

	if is_local == false then
		intensity = s.intensity_mates
		falloff_end = falloff_end * MATE_REACH_SCALE
	end

	return {
		offset = computed,
		intensity = intensity,
		colour = s.colour,
		spot_start_deg = s.spot_start_deg,
		spot_end_deg = s.spot_end_deg,
		falloff_end = falloff_end,
		volumetric = s.volumetric,
		cast_shadows = s.cast_shadows,
		rigid_link = s.rigid_link,
	}
end

-- ─────────────────────────────────────────────────────────────────────

local function wielded_slot_name(extension)
	local inventory = extension._inventory_component

	if inventory and inventory.wielded_slot then
		return inventory.wielded_slot
	end

	return extension._wielded_slot
end

local function wants_first_person(player_unit, is_local)
	if not is_local then
		return false
	end

	if not ScriptUnit_has_extension(player_unit, "first_person_system") then
		return false
	end

	local first_person = ScriptUnit_extension(player_unit, "first_person_system")

	if not first_person or not first_person.is_in_first_person_mode then
		return false
	end

	return first_person:is_in_first_person_mode() == true
end

local function drop_state(unique_id)
	local state = _states[unique_id]

	if not state then
		return
	end

	if state.lamps then
		for i = 1, #state.lamps do
			state.lamps[i]:destroy()
		end
	end

	_states[unique_id] = nil
end

local function destroy_all()
	for unique_id, _ in pairs(_states) do
		drop_state(unique_id)
	end

	_accum = 0
end

mod.destroy_all = destroy_all

mod.relight = function()
	local n = 0

	for _, state in pairs(_states) do
		n = n + (state.lamps and #state.lamps or 0)
	end

	destroy_all()

	return n
end

-- ─────────────────────────────────────────────────────────────────────

local function update_player(unique_id, player, is_local, world, want_light, local_position)
	local player_unit = player.player_unit

	if not player_unit or not Unit_alive(player_unit) then
		drop_state(unique_id)

		return
	end

	if not is_local and not _settings.teammates then
		drop_state(unique_id)

		return
	end

	if not is_local and local_position then
		local offset = Unit_world_position(player_unit, 1) - local_position

		if Vector3_length(offset) > _settings.mate_distance then
			local far_state = _states[unique_id]

			if far_state and far_state.lamps then
				for i = 1, #far_state.lamps do
					local lamp = far_state.lamps[i]

					if not lamp:alive() then
						drop_state(unique_id)

						return
					end

					lamp:set_enabled(false)
				end
			end

			return
		end
	end

	if not ScriptUnit_has_extension(player_unit, "visual_loadout_system") then
		drop_state(unique_id)

		return
	end

	local extension = ScriptUnit_extension(player_unit, "visual_loadout_system")
	local slot_name = wielded_slot_name(extension)

	if not slot_name then
		drop_state(unique_id)

		return
	end

	local want_1p = wants_first_person(player_unit, is_local)
	local shield_unit, skin, node_index, item_name = Shields.resolve(extension, slot_name, want_1p)

	if not shield_unit then
		drop_state(unique_id)

		return
	end

	local state = _states[unique_id]

	if state and (state.shield_unit ~= shield_unit
		or state.node_index ~= node_index
		or state.want_1p ~= want_1p
		or state.item_name ~= item_name) then
		drop_state(unique_id)

		state = nil
	end

	if not state then
		mod.ensure_package()

		if not mod.package_ready() then
			return
		end

		local count = skin.lamps or 1
		local lamps = {}
		local computed = Shields.lamp_offsets(shield_unit, node_index, skin)

		for i = 1, count do
			local lamp = Lamp:new(world)

			if lamp:spawn(shield_unit, node_index, skin,
				settings_for(computed and computed[i], is_local)) then
				lamps[#lamps + 1] = lamp
			else
				lamp:destroy()
			end
		end

		if #lamps == 0 then
			return
		end

		state = {
			lamps = lamps,
			shield_unit = shield_unit,
			node_index = node_index,
			want_1p = want_1p,
			is_local = is_local,
			family = skin.family,
			skin = skin,
			item_name = item_name,
		}

		_states[unique_id] = state

		mod:log_debug("lit %d lamp(s) on %s (%s, %s)",
			#lamps, tostring(item_name), tostring(skin.family), want_1p and "1p" or "3p")
	end

	for i = 1, #state.lamps do
		local lamp = state.lamps[i]

		if not lamp:alive() then
			drop_state(unique_id)

			return
		end

		lamp:set_enabled(want_light)
	end
end

local function tick(dt)
	if not _settings then
		refresh_settings()
	end

	if not mod:is_enabled() then
		if next(_states) then
			destroy_all()
		end

		return
	end

	_accum = _accum + dt

	if _accum < UPDATE_INTERVAL then
		return
	end

	_accum = 0

	local player_manager = Managers.player
	local world = Managers.world and Managers.world:world("level_world")

	if not player_manager or not world then
		if next(_states) then
			destroy_all()
		end

		return
	end

	local players = player_manager:players()

	if not players then
		return
	end

	local local_player = player_manager:local_player_safe(1)
	local want_light = _settings.always_on or level_is_dark()

	local local_unit = local_player and local_player.player_unit
	local local_position = nil

	if local_unit and Unit_alive(local_unit) then
		local_position = Unit_world_position(local_unit, 1)
	end

	for unique_id, player in pairs(players) do
		update_player(unique_id, player, player == local_player, world, want_light, local_position)
	end

	for unique_id, _ in pairs(_states) do
		if not players[unique_id] then
			drop_state(unique_id)
		end
	end
end

mod.update = function(dt)
	local ok, err = pcall(tick, dt)

	if not ok then
		mod:error("update failed, dropping all lamps: %s", tostring(err))
		destroy_all()
	end
end

-- ─────────────────────────────────────────────────────────────────────

mod.on_setting_changed = function()
	refresh_settings()

	for _, state in pairs(_states) do
		if state.lamps then
			local computed = Shields.lamp_offsets(state.shield_unit, state.node_index, state.skin)

			for i = 1, #state.lamps do
				local lamp = state.lamps[i]

				if lamp:alive() then
					local settings = settings_for(computed and computed[i], state.is_local)

					lamp:place(settings)
					lamp:apply(settings)
				end
			end
		end
	end
end


mod.on_settings_reset = function()
	mod.on_setting_changed()
end
mod.on_unload = function()
	destroy_all()
	mod.release_package()
end

mod.on_game_state_changed = function(status, state_name)
	if status == "enter" and state_name ~= "StateGameplay" then
		destroy_all()
	end
end

mod.on_all_mods_loaded = function()
	apply_settings_version()
	refresh_settings()

	mod:io_dofile(BASE .. "probe")

	mod:info("Nightwatch Protocol " .. tostring(mod.version) .. " loaded")
end
