local LAM = LibAddonMenu2

CombatMetronome = CombatMetronome or {StackTracker = {}, SV = {StackTracker = {}}}
local cm = CombatMetronome
local stack = cm.StackTracker
local sv = cm.SV.StackTracker

local fullStackSounds = {
	"ABILITY_COMPANION_ULTIMATE_READY",
	"ABILITY_WEAPON_SWAP_FAIL",
	"ANTIQUITIES_DIGGING_DIG_POWER_REFUND",
	"BATTLEGROUND_CAPTURE_AREA_CAPTURED_OTHER_TEAM",
	"BATTLEGROUND_COUNTDOWN_FINISH",
}

local metadata = {
	type = "panel",
	name = "Combat Metronome - StackTracker",
	displayName = "|ce11212C|rombat |ce11212M|retronome - StackTracker",
	author = "|c2a52beb|rarny",
	version = self.versionString,
	website = websiteString,
	feedback = "https://www.esoui.com/portal.php?&id=386",
	donation = "https://buymeacoffee.com/barnyteso",
	slashCommand = "/cmstacks",
	registerForRefresh = true,
	registerForDefaults = true,
}

local options {
	------------------
	---- Position ----
	------------------
	{
		type = "header",
		name = "Position",
	},
	{	type = "checkbox",
		name = "Unlock Trackers",
		tooltip = "Move stack trackers",
		warning = "Resets on combat initiation or end",
		disabled = function() return not StackTracker:TrackerIsActive() end,
		getFunc = function() return CombatMetronome.SV.StackTracker.isUnlocked end,
		setFunc = function(value)
			CombatMetronome.SV.StackTracker.isUnlocked = value
			for skill, _ in pairs(StackTracker.SKILL_ATTRIBUTES) do
				if StackTracker.UI[skill] then 
					StackTracker.UI[skill].stacksWindow:SetMovable(value)
					StackTracker.UI[skill].stacksWindow:SetHidden(not value)
					StackTracker.UI[skill].Hide(not value)
					if value then
						StackTracker.UI[skill].FadeScenes("Sample")
						if StackTracker.UI[skill].indicator.timer then
							StackTracker.UI[skill].indicator.timer:SetText("2.5")
						end
						if StackTracker.UI[skill].indicator.timerBarBackdrop then
							StackTracker.UI[skill].indicator.timerBar:SetValue(0.5)
							StackTracker.UI[skill].indicator.timerBarTimer:SetText("2.5")
						end
					else
						StackTracker.UI[skill].FadeScenes("NoSample")
					end
				end
			end
		end,
	},
	{
		type = "checkbox",
		name = "Show only in combat",
		tooltip = "Only shows the trackers when in combat or stacks are unequal to 0",
		default = false,
		getFunc = function() return CombatMetronome.SV.StackTracker.onlyInCombat end,
		setFunc = function(value)
			CombatMetronome.SV.StackTracker.onlyInCombat = value
			for skill, stacks in pairs(CombatMetronome.StackTracker.stacks) do
				CombatMetronome.StackTracker:ChangeStackCount(skill, stacks)
			end
		end,
	},
	-------------------------
	---- Stacks to track ----
	-------------------------
	{
		type = "header",
		name = "Stacks to track",
	},
},

stack.panel = LAM:RegisterAddonPanel(self.name.."StackTrackerOptions", metadata)
LAM:RegisterOptionControls(self.name.."StackTrackerOptions", options)