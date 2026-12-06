CombatMetronome = CombatMetronome or {DEFAULT_SAVED_VARS = {Resources = {}}, Resources = {}}
local cm = CombatMetronome
local res = cm.Resources

local defaults = {
	anchorResourcesToProgressbar = true,
	hideInPVP = false,
	xOffset = (GuiRoot:GetWidth() - 303) / 2,
	yOffset = (GuiRoot:GetHeight() - 80) / 2,
	width = 303,
	height = 50,
	showResources = false,
	coralBahsei = false,
	showUltimate = true,
	showStamina = true,
	showMagicka = true,
	showHealth = true,
	highlightMag = false,
	highlightStam = false,
	magHighlightThreshold = 0,
	stamHighlightThreshold = 0,
	ultColor = {1, 1, 1, 1},
	magColor = {0, 0.5, 1, 1},
	stamColor = {0, 0.8, 0.3, 1},
	healthColor = {0.8, 0, 0, 1},
	healthHighligtColor = {1, 1, 1, 1},
	magHighligtColor = {1, 1, 1, 1},
	stamHighligtColor = {1, 1, 1, 1},
	stamSize = 21,
	magSize = 21,
	ultSize = 40,
	healthSize = 35,
	showResourcesForGuard = false,
	hpHighlightThreshold = 25,
	reticleHp = false,
	reticleMagStam = false,
	unlockExecuteReminder = false,
	showExecuteReminder = false,
	executeDifficulty = 1,
	executeColor = {0.8, 0, 0, 1},
	executeX = (GuiRoot:GetWidth() - 250) / 2,
	executeY = (GuiRoot:GetHeight() - 50) / 2,
	executeWidth = 303,
	executeHeight = 50,
	inUse = true,
}

do
	for var, entry in pairs(defaults) do
		cm.DEFAULT_SAVED_VARS.Resources[var] = entry
	end
end

res.EXECUTE_ABILITIES = {
	[85990] = 25, --wild guardian
	[238043] = 25, --wild guardian (vengeance)
	[85982] = 25, --feral guardian
	[85986] = 25, --eternal guardian
	[34851] = 25, --impale
	[34843] = 50, --killer's blade
	[33386] = 25, --assassin's blade
	[237603] = 25, --assassin's blade (vengeance)
	[63029] = 33, --radiant destrucion
	[237974] = 33, --radiant destrucion (vengeance)
	[63046] = 40, --radiant oppression
	[63044] = 33, --radiant glory
	[19123] = 20, --mages' wrath
	[18718] = 20, --mages' fury
	[237948] = 20, --mages' fury (vengeance)
	[19109] = 20, --endless fury
}