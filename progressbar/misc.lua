CombatMetronome = CombatMetronome or {DEFAULT_SAVED_VARS = {Progressbar = {}}}
local cm = CombatMetronome

local defaults = {
	hideProgressbar = false,
	hideInPVP = false,
	hide = false,
	showOOC = true,
	xOffset = (GuiRoot:GetWidth() - 303) / 2,
	yOffset = (GuiRoot:GetHeight() - 30) / 2,
	width = 303,
	height = 30,
	dontHide = false,
	dontShowPing = false,
	lastBackgroundColor = { 0, 0, 0, 0.5 },
	backgroundColor = { 0, 0, 0, 0.5 },
	progressColor = { 1, 0.84, 0.24, 0.63 },
	pingColor = { 1, 0, 0, 0.63 },
	channelColor = { 1, 0, 1, 0.63},
	colorCache = { 1, 0.84, 0.24, 0.63},
	changeOnChanneled = false,
	gcdAdjust = 0,
	barAlign = "Center",
	trackGCD = false,
	alwaysShowSpell = true,
	alwaysShowTimeRemaining = true,
	showHeavyDetails = false,
	noTickOnHeavy = false,
	showSample = false,
	displayPingOnHeavy = true,
	showHeavyLabels = false,
	spellSize = 25,
	globalHeavyAdjust = 25,
	globalAbilityAdjust = 25,
	abilityAdjusts = { },
	showSpell = true,
	showTimeRemaining = true,
	soundTickEnabled = false,
	tickVolume = 5,
	soundTickEffect = "Justice_PickpocketFailed",
	soundTickOffset = 200,
	soundTickMidAbility = true,
	soundTockEnabled = false,
	soundTockEffect = "Dialog_Decline",
	soundTockOffset = 300,
	playSoundsOOC = false,
	forceSoundTock = true,
	stopHATracking = false,
	makeItFancy = false,
	maxLatency = 150,
	showPingOnGCD = true,
	expandDynamically = false,
	moveIconDynamically = true,
	dynamicExpansionMultiplyer = 1,
	forceTickMSBeforeEnd = false,
	forceTickTime = 500,
	noSoundOnLongAbilities = false,
	showMountNick = false,
	-- hardForceTickTock = false,
}

cm.GCD_CONTROLS = {
	{
		["Name"] = "Dodgeroll",
		["Icon"] = "/esoui/art/icons/ability_rogue_035.dds",
		["Dimensions"] = 35,
		["Offset"] = -25,
		["SavedVars"] = "trackRolldodge",
	},
	{
		["Name"] = "Mounting/Dismounting",
		["Dimensions"] = 45,
		["Offset"] = -20,
		["SavedVars"] = "trackMounting",
	},
	{
		["Name"] = "Assistants and companions",
		["Icon"] = "/esoui/art/icons/assistant_ezabibanker.dds",
		["Dimensions"] = 45,
		["Offset"] = -20,
		["SavedVars"] = "trackCollectibles",
	},
	{
		["Name"] = "Usage of items",
		["Icon"] = "/esoui/art/tribute/tributeendofgamereward_overflow.dds",
		["Dimensions"] = 35,
		["Offset"] = -25,
		["SavedVars"] = "trackItems",
	},
	{
		["Name"] = "Synergies",
		["Icon"] = "/esoui/art/icons/achievement_u23_skillmaster_darkbrotherhood.dds",
		["Dimensions"] = 35,
		["Offset"] = -25,
		["SavedVars"] = "trackSynergies",
	},
	{
		["Name"] = "Breaking free",
		["Icon"] = "/esoui/art/icons/ability_debuff_stun.dds",
		["Dimensions"] = 35,
		["Offset"] = -25,
		["SavedVars"] = "trackBreakingFree",
	},
}

do
	for var, entry in pairs(defaults) do
		cm.DEFAULT_SAVED_VARS.Progressbar[var] = entry
	end
	
	for _, entry in ipairs(GCDControls) do
		cm.DEFAULT_SAVED_VARS.Progressbar[entry.SavedVars] = false
	end
end