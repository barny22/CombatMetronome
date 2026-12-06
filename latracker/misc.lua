CombatMetronome = CombatMetronome or {DEFAULT_SAVED_VARS = {LATracker = {}}}

local defaults = {
	xOffset = GuiRoot:GetWidth()/2,
	yOffset = GuiRoot:GetHeight()/2,
	width = 200,
	height = 50,
	choice = GetString(CM_LA_choice_nothing),
	timeTilHiding = 15,
	showLALogAfterFight = false,
	hideInPVP = true,
	isUnlocked = false,
	inUse = false,
}

do
	for var, entry in pairs(defaults) do
		cm.DEFAULT_SAVED_VARS.LATracker[var] = entry
	end
end