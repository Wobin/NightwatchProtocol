local mod = get_mod("Nightwatch Protocol")

local Unit_alive = Unit.alive
local Unit_light = Unit.light
local Unit_num_lights = Unit.num_lights
local Unit_world_pose = Unit.world_pose
local Unit_set_local_position = Unit.set_local_position
local Unit_set_local_rotation = Unit.set_local_rotation
local Unit_set_local_scale = Unit.set_local_scale

local World_spawn_unit_ex = World.spawn_unit_ex
local World_link_unit = World.link_unit
local World_unlink_unit = World.unlink_unit
local World_destroy_unit = World.destroy_unit
local World_update_unit = World.update_unit

local Light_set_enabled = Light.set_enabled
local Light_set_intensity = Light.set_intensity
local Light_set_color_filter = Light.set_color_filter
local Light_set_ies_profile = Light.set_ies_profile
local Light_set_casts_shadows = Light.set_casts_shadows
local Light_set_spot_reflector = Light.set_spot_reflector
local Light_set_spot_angle_start = Light.set_spot_angle_start
local Light_set_spot_angle_end = Light.set_spot_angle_end
local Light_set_falloff_start = Light.set_falloff_start
local Light_set_falloff_end = Light.set_falloff_end
local Light_set_volumetric_intensity = Light.set_volumetric_intensity

local Quaternion_look = Quaternion.look

local math_pi = math.pi

local DEFAULT_NORMAL = { 1, 0, 0 }
local DEFAULT_UP = { 0, 0, 1 }

local LIGHT_UNIT = "content/weapons/player/attachments/flashlights/flashlight_01/flashlight_01"
local IES_PROFILE = "content/environment/ies_profiles/narrow/flashlight_custom_03"

local INVISIBLE_SCALE = 0.001

local Lamp = class("NightwatchLamp")

Lamp.LIGHT_UNIT = LIGHT_UNIT

Lamp.init = function(self, world)
	self.world = world
	self.unit = nil
	self.light = nil
	self.enabled = false
	self.shield_unit = nil
	self.node_index = nil
	self.family = nil
	self.normal = DEFAULT_NORMAL
	self.up = DEFAULT_UP
end

Lamp.alive = function(self)
	return self.unit ~= nil and Unit_alive(self.unit)
end

Lamp.spawn = function(self, shield_unit, node_index, mount, settings)
	if self.unit then
		return true
	end

	if not shield_unit or not Unit_alive(shield_unit) or not node_index then
		return false
	end

	if mod:package_status(LIGHT_UNIT) ~= "loaded" then
		return false
	end

	local light_unit = World_spawn_unit_ex(self.world, LIGHT_UNIT, nil, Unit_world_pose(shield_unit, node_index))

	if not light_unit then
		mod:log_debug("spawn: World.spawn_unit_ex returned nil")

		return false
	end

	local link_mode = settings.rigid_link and World.LINK_MODE_NONE or World.LINK_MODE_NODE_NAME

	World_link_unit(self.world, light_unit, 1, shield_unit, node_index, link_mode)
	Unit_set_local_scale(light_unit, 1, Vector3(INVISIBLE_SCALE, INVISIBLE_SCALE, INVISIBLE_SCALE))

	if Unit_num_lights(light_unit) < 1 then
		mod:log_debug("spawn: spawned unit has NO lights, aborting")

		World_unlink_unit(self.world, light_unit)
		World_destroy_unit(self.world, light_unit)

		return false
	end

	self.unit = light_unit
	self.light = Unit_light(light_unit, 1)
	self.shield_unit = shield_unit
	self.node_index = node_index
	self.family = mount and mount.family or nil
	self.normal = (mount and mount.normal) or DEFAULT_NORMAL
	self.up = (mount and mount.up) or DEFAULT_UP
	self.enabled = false

	self:place(settings)
	self:apply(settings)
	self:set_enabled(false)

	mod:log_debug("spawn: lamp up on %s node %s", tostring(self.family), tostring(node_index))

	return true
end

Lamp.place = function(self, settings)
	if not self:alive() then
		return
	end

	local offset = settings.offset

	if offset then
		Unit_set_local_position(self.unit, 1, Vector3(offset[1], offset[2], offset[3]))
	end

	local normal = self.normal
	local up = self.up

	Unit_set_local_rotation(self.unit, 1, Quaternion_look(
		Vector3(normal[1], normal[2], normal[3]),
		Vector3(up[1], up[2], up[3])))

	World_update_unit(self.world, self.unit)
end

Lamp.apply = function(self, settings)
	if not self.light or not self:alive() then
		return
	end

	local light = self.light

	Light_set_ies_profile(light, IES_PROFILE)
	Light_set_casts_shadows(light, settings.cast_shadows == true)
	Light_set_spot_reflector(light, true)
	Light_set_spot_angle_start(light, settings.spot_start_deg / 180 * math_pi)
	Light_set_spot_angle_end(light, settings.spot_end_deg / 180 * math_pi)
	Light_set_falloff_start(light, 0)
	Light_set_falloff_end(light, settings.falloff_end)
	Light_set_volumetric_intensity(light, settings.volumetric)
	Light_set_intensity(light, settings.intensity)
	Light_set_color_filter(light, Vector3(settings.colour[1], settings.colour[2], settings.colour[3]))
end

Lamp.set_enabled = function(self, enabled)
	if not self.light or not self:alive() then
		return
	end

	if self.enabled == enabled then
		return
	end

	self.enabled = enabled

	Light_set_enabled(self.light, enabled)
end

Lamp.destroy = function(self)
	local light_unit = self.unit

	self.unit = nil
	self.light = nil
	self.shield_unit = nil
	self.node_index = nil
	self.enabled = false

	if not light_unit or not Unit_alive(light_unit) then
		return
	end

	World_unlink_unit(self.world, light_unit)
	World_destroy_unit(self.world, light_unit)
end

return Lamp
