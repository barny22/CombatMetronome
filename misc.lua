CombatMetronome = CombatMetronome or {menu = {}, Progressbar = {}, DEFAULT_SAVED_VARS = {}}
local cm = CombatMetronome

do
	if not cm.menu then cm.menu = {} end
	if not cm.Progressbar then cm.Progressbar end
	if not cm.DEFAULT_SAVED_VARS then cm.DEFAULT_SAVED_VARS = {} end
end

cm.menu.warningSounds = {
	"Ability_Companion_Ultimate_Ready",
    "Ability_Ultimate_Ready_Sound",
	"Ability_Weapon_Swap_Fail",
	"Antiquities_Diggin_Dig_Power_Refund",
	"Battleground_Capture_Area_Captured_Other_Team",
	"Battleground_Countdown_Finish",
    "Champion_PointsCommitted",
    "Dialog_Decline",
    "Duel_Boundary_Warning",
    "GroupElection_Requested",
    "Justice_PickpocketFailed",
    "Quest_Shared",
}

cm.Progressbar.FESTIVAL_IDS = {
	[242982] = {
		["name"] = Util.Text.CropZOSString(GetAbilityName(242982), "ability"),
		["icon"] = "/art/fx/texture/snowball.dds",
	},
	[84330] = {
		["name"] = Util.Text.CropZOSString(GetAbilityName(84330), "ability"),
		["icon"] = "/esoui/art/icons/quest_mudball.dds",
	},
	[87474] = {
		["name"] = Util.Text.CropZOSString(GetAbilityName(87474), "ability"),
		["icon"] = "/esoui/art/icons/event_jestersfestival_2016_cherry_blossom_branch.dds",
	},
}

local defaults = {
	version = 2,
	lastAddOnVersion = 0,
	showBetaMessage = true,
	automaticSVCleanup = {
		enabled = false,
		lastCleanup = {
			year = 0,
			month = 0,
			day = 0,
		},
	},
	global = true,
	labelFont = "CHAT_FONT",
	fontStyle = "outline",
}

local debugs = {
	enabled = false,
	printTimestamps = false,
	triggers = false,
	triggerTimer = 170,
	currentEvent = false,
	eventCancel = false,
	abilityUsed = false,
	abilityWhitelist = {
		list = {},
		ids = {},
	},
	tickTock = false,
}

cm.DEFAULT_SAVED_VARS.debug = debugs

do
	for var, entry in pairs(defaults) do
		cm.DEFAULT_SAVED_VARS[var] = entry
	end
end