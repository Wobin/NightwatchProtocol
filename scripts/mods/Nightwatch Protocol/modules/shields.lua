local mod = get_mod("Nightwatch Protocol")

local Unit_has_node = Unit.has_node
local Unit_node = Unit.node
local Unit_alive = Unit.alive
local Unit_box = Unit.box
local Unit_get_data = Unit.get_data
local Unit_world_position = Unit.world_position
local Unit_world_rotation = Unit.world_rotation

local Quaternion_inverse = Quaternion.inverse
local Quaternion_rotate = Quaternion.rotate
local Matrix4x4_translation = Matrix4x4.translation

local Vector3_x = Vector3.x
local Vector3_y = Vector3.y
local Vector3_z = Vector3.z

local string_sub = string.sub

local Shields = {}

local SHIELD_WEAPONS = {
	powermaul_shield_p1_m1 = true,
	powermaul_shield_p1_m2 = true,
	shotpistol_shield_p1_m1 = true,
	shotpistol_shield_p1_m2 = true,
	shotpistol_shield_p1_m3 = true,
	ogryn_powermaul_slabshield_p1_m1 = true,
}

local SHIELD_ATTACHMENT_ID = "left"

local FAMILY_ARBITRATOR = "arbitrator"
local FAMILY_OGRYN = "ogryn"

local FACE_NORMAL = { 1, 0, 0 }
local FACE_UP = { 0, 0, 1 }

local FACE_OFFSET = 0.02

local DEFAULT_SIDE = 0.2913
local DEFAULT_TOP = 0.1083
local DEFAULT_CENTRE_DROP = 0.104

local MOUNTS = {
	{
		node = "fx_display", family = FAMILY_ARBITRATOR, lamps = 1, h_centred = false,
		side = 0.2592, top = 0.1880,
		normal = FACE_NORMAL, up = FACE_UP,
	},
	{
		node = "fx_shield", family = FAMILY_OGRYN, lamps = 1, h_centred = true,
		centre_drop = 0.104,
		normal = FACE_NORMAL, up = FACE_UP,
	},
	{
		node = "fx_shield_special_active", family = FAMILY_ARBITRATOR, lamps = 1, h_centred = true,
		centre_drop = 0.104,
		normal = FACE_NORMAL, up = FACE_UP,
	},
}

local SKIN_OVERRIDES = {
	["content/weapons/player/shields/ogryn_slab_shield/wpn_ogryn_slab_shield_chained_rig_04"] = {
		lamps = 2, h_centred = false, side = 0.2913, top = 0.1083,
	},
}

Shields.SKIN_OVERRIDES = SKIN_OVERRIDES

Shields.FACE_NORMAL = FACE_NORMAL
Shields.FACE_UP = FACE_UP
Shields.FAMILIES = { FAMILY_ARBITRATOR, FAMILY_OGRYN }
Shields.SHIELD_WEAPONS = SHIELD_WEAPONS
Shields.MOUNTS = MOUNTS
Shields.INSETS = {
	side = DEFAULT_SIDE, top = DEFAULT_TOP, centre_drop = DEFAULT_CENTRE_DROP,
	face_offset = FACE_OFFSET,
}

local SHIELD_BRANCH_PREFIX = SHIELD_ATTACHMENT_ID .. "."
local SHIELD_BRANCH_LENGTH = #SHIELD_BRANCH_PREFIX

local function is_shield_branch(id)
	if id == SHIELD_ATTACHMENT_ID then
		return true
	end

	return type(id) == "string"
		and string_sub(id, 1, SHIELD_BRANCH_LENGTH) == SHIELD_BRANCH_PREFIX
end

local function mount_for(attachment_unit)
	for m = 1, #MOUNTS do
		local mount = MOUNTS[m]

		if Unit_has_node(attachment_unit, mount.node) then
			return mount
		end
	end

	return nil
end

local function find_shield_unit(attachments, ids)
	if not attachments or not ids then
		return nil
	end

	for i = 1, #attachments do
		local attachment_unit = attachments[i]

		if is_shield_branch(ids[attachment_unit]) and Unit_alive(attachment_unit) then
			local mount = mount_for(attachment_unit)

			if mount then
				return attachment_unit, mount
			end
		end
	end

	for i = 1, #attachments do
		local attachment_unit = attachments[i]

		if Unit_alive(attachment_unit) then
			local mount = mount_for(attachment_unit)

			if mount then
				return attachment_unit, mount
			end
		end
	end

	return nil
end

Shields.weapon_template_name = function(extension, slot_name)
	if not extension.weapon_template_from_slot then
		return nil
	end

	local equipment = extension._equipment

	if not equipment or not equipment[slot_name] then
		return nil
	end

	local template = extension:weapon_template_from_slot(slot_name)

	return template and template.name or nil
end

Shields.is_shield_slot = function(extension, slot_name)
	local name = Shields.weapon_template_name(extension, slot_name)

	return name ~= nil and SHIELD_WEAPONS[name] == true
end

Shields.lamp_offsets = function(shield_unit, node_index, skin)
	local count = (skin and skin.lamps) or 1

	if not shield_unit or not Unit_alive(shield_unit) then
		return nil
	end

	local tm, half_extents = Unit_box(shield_unit)

	if not tm or not half_extents then
		return nil
	end

	local node_rotation = Unit_world_rotation(shield_unit, node_index)
	local centre = Quaternion_rotate(Quaternion_inverse(node_rotation),
		Matrix4x4_translation(tm) - Unit_world_position(shield_unit, node_index))

	local thickness = Vector3_x(half_extents)
	local width = Vector3_y(half_extents)
	local height = Vector3_z(half_extents)

	local left_edge = Vector3_y(centre) - width
	local right_edge = Vector3_y(centre) + width

	local h_centred = skin ~= nil and skin.h_centred == true
	local inset_side = (skin and skin.side) or DEFAULT_SIDE
	local inset_top = (skin and skin.top) or DEFAULT_TOP
	local drop = (skin and skin.centre_drop) or DEFAULT_CENTRE_DROP

	local x = (Vector3_x(centre) + thickness) + FACE_OFFSET
	local z = h_centred and (Vector3_z(centre) - height * drop)
		or ((Vector3_z(centre) + height) - height * inset_top)
	local side = width * inset_side

	local offsets = {}

	for i = 1, count do
		local y

		if h_centred then
			y = Vector3_y(centre)
		elseif count > 1 then
			y = (i == 1) and (left_edge + side) or (right_edge - side)
		else
			y = left_edge + side
		end

		offsets[i] = { x, y, z }
	end

	return offsets
end

Shields.resolve = function(extension, slot_name, want_1p)
	if not Shields.is_shield_slot(extension, slot_name) then
		return nil
	end

	local equipment = extension._equipment
	local slot = equipment and equipment[slot_name]

	if not slot then
		return nil
	end

	local root = want_1p and slot.unit_1p or slot.unit_3p

	if not root or not Unit_alive(root) then
		return nil
	end

	local attachments_by_unit = want_1p and slot.attachments_by_unit_1p or slot.attachments_by_unit_3p
	local ids = want_1p and slot.attachment_id_lookup_1p or slot.attachment_id_lookup_3p

	if not attachments_by_unit or not ids then
		return nil
	end

	local shield_unit, mount = find_shield_unit(attachments_by_unit[root], ids)

	if not shield_unit or not mount then
		return nil
	end

	local names = want_1p and slot.item_name_by_unit_1p or slot.item_name_by_unit_3p
	local item_name = names and names[shield_unit] or nil
	local unit_name = Unit_get_data(shield_unit, "unit_name")

	local override = unit_name and SKIN_OVERRIDES[unit_name] or nil
	local skin = mount

	if override then
		skin = {}

		for key, value in pairs(mount) do
			skin[key] = value
		end

		for key, value in pairs(override) do
			skin[key] = value
		end
	end

	return shield_unit, skin, Unit_node(shield_unit, mount.node), unit_name or item_name
end

return Shields
