local mod = get_mod("Nightwatch Protocol")

local Unit_alive = Unit.alive
local Unit_has_node = Unit.has_node
local Unit_node = Unit.node
local Unit_num_lights = Unit.num_lights
local Unit_num_meshes = Unit.num_meshes

local BASE = "Nightwatch Protocol/scripts/mods/Nightwatch Protocol/modules/"
local Shields = mod:io_dofile(BASE .. "shields")

local CANDIDATE_NODES = {
	"fx_display", "fx_shield", "fx_shield_special_active", "fx_special_active",
	"fx_block", "fx_sweep", "ap_flashlight_01", "ap_light", "j_light", "light", "lamp",
}

local function echo(fmt, ...)
	mod:echo(select("#", ...) > 0 and string.format(fmt, ...) or fmt)
end

mod:command("nwp_relight", "Rebuild the shield lamps from current settings", function()
	if not mod.relight then
		echo("Nightwatch: mod not fully loaded.")

		return
	end

	echo("Nightwatch: dropped %d lamp(s), rebuilding.", mod.relight())
end)

mod:command("nwp_probe", "Dump the wielded weapon's attachment units, nodes and light counts", function()
	local player = Managers.player and Managers.player:local_player_safe(1)
	local player_unit = player and player.player_unit

	if not player_unit or not Unit_alive(player_unit) then
		echo("Nightwatch: no player unit.")

		return
	end

	if not ScriptUnit.has_extension(player_unit, "visual_loadout_system") then
		echo("Nightwatch: no visual_loadout_system extension.")

		return
	end

	local extension = ScriptUnit.extension(player_unit, "visual_loadout_system")
	local inventory = extension._inventory_component
	local slot_name = (inventory and inventory.wielded_slot) or extension._wielded_slot

	if not slot_name then
		echo("Nightwatch: no wielded slot.")

		return
	end

	echo("Nightwatch probe: slot=%s template=%s shield=%s",
		tostring(slot_name),
		tostring(Shields.weapon_template_name(extension, slot_name)),
		tostring(Shields.is_shield_slot(extension, slot_name)))

	local slot = extension._equipment and extension._equipment[slot_name]

	if not slot then
		echo("Nightwatch: no equipment entry for that slot.")

		return
	end

	for _, want_1p in ipairs({ true, false }) do
		local label = want_1p and "1P" or "3P"
		local root = want_1p and slot.unit_1p or slot.unit_3p
		local by_unit = want_1p and slot.attachments_by_unit_1p or slot.attachments_by_unit_3p
		local ids = (want_1p and slot.attachment_id_lookup_1p or slot.attachment_id_lookup_3p) or {}

		if root and Unit_alive(root) and by_unit then
			local attachments = by_unit[root] or {}

			echo("  %s root: %d attachment(s)", label, #attachments)

			for i = 1, #attachments do
				local attachment_unit = attachments[i]

				if Unit_alive(attachment_unit) then
					local nodes = {}

					for j = 1, #CANDIDATE_NODES do
						local node_name = CANDIDATE_NODES[j]

						if Unit_has_node(attachment_unit, node_name) then
							nodes[#nodes + 1] = string.format("%s=%d", node_name, Unit_node(attachment_unit, node_name))
						end
					end

					echo("    [%s] lights=%d meshes=%d %s",
						tostring(ids[attachment_unit]),
						Unit_num_lights(attachment_unit),
						Unit_num_meshes(attachment_unit),
						#nodes > 0 and table.concat(nodes, " ") or "")
				end
			end

			local _, skin, node_index, item_name = Shields.resolve(extension, slot_name, want_1p)

			echo("  %s resolve -> family=%s node=%s idx=%s lamps=%s%s",
				label,
				tostring(skin and skin.family),
				tostring(skin and skin.node),
				tostring(node_index),
				tostring(skin and skin.lamps),
				skin and skin.fallback and " (FALLBACK - skin not in table)" or "")
			echo("     skin item: %s", tostring(item_name))
		else
			echo("  %s root: none", label)
		end
	end
end)

return true
