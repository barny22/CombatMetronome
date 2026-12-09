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

--------------
---- menu ----
--------------

function cm.findMenuPosition(mod, reference)
	if cm[mod].panel then
		local panelControls = cm[mod].panel.controlsToRefresh
		for i = 1, #panelControls do
			local control = panelControls[i]
			if (control.data and control.data.reference == reference) then
				return control
			end
		end
	elseif mod == "General" and cm.panel then
		local panelControls = cm.panel.controlsToRefresh
		for i = 1, #panelControls do
			local control = panelControls[i]
			if (control.data and control.data.reference == reference) then
				return control
			end
		end
	end
	return
end

function cm.generateAbilityListName(id, name)
	local str
	if name then
		str = "|t20:20:"..GetAbilityIcon(id).."|t "..name
	else
		str = "|t20:20:"..GetAbilityIcon(id).."|t "..cm.formatZOSString(GetAbilityName(id), "ability")
	end
	return str
end