CombatMetronome = CombatMetronome or {SV = {}}
local cm = CombatMetronome
local sv = cm.SV


function cm.createFontString(size)
	local str = zo_strformat("$(<<1>>)|<<2>>|<<3>>", sv.labelFont, size, sv.fontStyle)
	return str
end

function cm.formatZOSString(str, formatter)
	if formatter == "ability" then
		return zo_strformat(SI_ABILITY_NAME, str)
	elseif formatter == "name" then
		return zo_strformat(SI_TOOLTIP_UNIT_NAME, str)
	elseif formatter == "item" then
		return zo_strformat(SI_TOOLTIP_ITEM_NAME, str)
	elseif formatter == "collectible" then
		return zo_strformat(SI_COLLECTIBLE_NAME_FORMATTER, str)
	elseif formatter == "synergy" then
		return zo_strformat(SI_USE_SYNERGY, str)
	end
end