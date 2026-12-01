local LAM = LibAddonMenu2

CombatMetronome = CombatMetronome or {LATracker = {}, SV = {LATracker = {}}}
local cm = CombatMetronome
local lat = cm.LATracker
local sv = cm.SV.LATracker

local choices = {
	"la/s",
	GetString(CM_LA_choice_timeBetweenLA),
	GetString(CM_LA_choice_nothing)
}

local metadata = {
	LATracker = {
		type = "panel",
		name = "Combat Metronome - LA Tracker",
		displayName = "|ce11212C|rombat |ce11212M|retronome - LA Tracker",
		author = cm.author,
		version = cm.versionString,
		website = cm.website,
		feedback = cm.feedback,
		donation = cm.donations,
		slashCommand = "/cmla",
		registerForRefresh = true,
		registerForDefaults = true,
	},
}

local options = {
	{	
		type = "header",
		name = GetString(CM_general_settings),
		tooltip = GetString(CM_LA_general_TT),
	},
	{
		type = "checkbox",
		name = GetString(CM_LA_hideInPVP),
		tooltip = GetString(CM_LA_hideInPVP_TT),
		default = true,
		disabled = function()
			return sv.choice == GetString(CM_LA_choice_nothing)
		end,
		getFunc = function() return sv.hideInPVP end,
		setFunc = function(value)
			sv.hideInPVP = value
			lat:DisplayText()
		end,
	},
	{	type = "checkbox",
		name = GetString(CM_LA_unlock),
		tooltip = GetString(CM_LA_unlock_TT),
		default = false,
		getFunc = function() return sv.isUnlocked end,
		setFunc = function(value)
			sv.isUnlocked = value
			lat.frame:SetUnlocked(value)
			if value then
				lat.frame:SetDrawTier(DT_HIGH)
				lat.frame:SetHidden(false)
				lat:DisplayText()
			else
				lat.frame:SetDrawTier(DT_LOW)
				lat.frame:SetHidden(true)
				lat.label:SetHidden(true)
			end
		end,
	},
	{	type = "dropdown",
		name = GetString(CM_LA_choice),
		tooltip = GetString(CM_LA_choice_TT),
		choices = choices,
		default = choices[3],
		getFunc = function() return sv.choice end,
		setFunc = function(value)
			sv.choice = value
			lat:DisplayText()
		end,					
	},
	{	type = "slider",
		name = GetString(CM_LA_timeTilHiding),
		tooltip = GetString(CM_LA_timeTilHiding_TT),
		default = 15,
		min = 0,
		max = 30,
		step = 1,
		decimals = 0,
		getFunc = function() return sv.timeTilHiding end,
		setFunc = function(value)
			sv.timeTilHiding = value
			lat:DisplayText()
		end,
	},
	{	type = "checkbox",
		name = GetString(CM_LA_record),
		tooltip = GetString(CM_LA_record_TT),
		default = false,
		getFunc = function() return sv.showLALogAfterFight end,
		setFunc = function(value)
			sv.showLALogAfterFight = value
		end,
	},
}

lat.panel = LAM:RegisterAddonPanel(cm.name.."LATrackerOptions", metadata)
LAM:RegisterOptionControls(self.name.."LATrackerOptions", options)