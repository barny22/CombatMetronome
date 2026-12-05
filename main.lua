local beta = true

CombatMetronome = CombatMetronome or {}
local cm = CombatMetronome
local em = EVENT_MANAGER

cm.name = "CombatMetronome"
cm.displayName = "|ce11212C|rombat |ce11212M|retronome"
cm.version = {
	["patch"] = 2,
	["major"] = 0,
	["minor"] = 0,
}
cm.API = GetAPIVersion()
cm.beta = beta,
cm.donations = "https://buymeacoffee.com/barnyteso"
cm.feedback = "https://www.esoui.com/portal.php?&id=386"
cm.author = "|c2a52beb|rarny"
cm.versionString = string.format("%s.%s.%s", cm.version.patch, cm.version.major, cm.version.minor)
cm.versionCheck = tonumber(string.format("%s%02d%02d", cm.version.patch, cm.version.major, cm.version.minor))

if beta then
	cm.website = "https://www.esoui.com/downloads/info3987-CombatMetronomeGCDTracker-beta.html"
else
	cm.website = "https://www.esoui.com/downloads/info2373-CombatMetronomeGCDTracker.html"
end

local function Register()
	if cm.SV.Progressbar.inUse then cm.RegisterFunctions.RegisterProgressbar() end
	if cm.SV.Resources.inUse then cm.RegisterFunctions.RegisterResources() end
	if cm.SV.LATracker.inUse then cm.RegisterFunctions.RegisterLATracker() end
	cm.RegisterFunctions.RegisterStackTracker()
end

local function BuildMenus()
	cm.BuildMenu()
	cm.Progressbar.BuildMenu()
	cm.Resources.BuildMenu()
	cm.StackTracker.BuildMenu()
	cm.LATracker.BuildMenu()
end

local function InitializeModules()
	if cm.SV.Progressbar.isOnline then
		-- if not cm.Progressbar then cm.Progressbar = {} end
		cm.Progressbar.BuildUI()
	end
	if cm.SV.Resources.isOnline then
		-- if not cm.Resources then cm.Resources = {} end
		cm.Resources.BuildUI()
	end
	if cm.SV.LATracker.isOnline then
		-- if not cm.StackTracker then cm.StackTracker = {} end
		cm.LATracker.BuildUI()
	end
end

local function Init()
	
	cm.CheckSavedVariables()
	
	cm.SV = ZO_SavedVars:NewCharacterIdSettings("CombatMetronomeSavedVars", 3, nil, cm.DEFAULT_SAVED_VARS)
	if cm.SV.global then
		cm.SV = ZO_SavedVars:NewAccountWide("CombatMetronomeSavedVars", 3, nil, cm.DEFAULT_SAVED_VARS)
		cm.SV.global = true
	end
	
	cm.debug = LibChatMessage("|ce11212C|rombat |ce11212M|retronome", "|ce11212CM|r")
	cm.debug:SetEnabled(true)
	
	cm.msg = LibNotification
	
	if cm.SV.automaticSVCleanup.enabled then
		cm.AutomaticSVCleanup()
	end
		
	if LibSetDetection and LibSetDetection.RegisterEvent then
		cm.LSD = LibSetDetection
	else
		cm.SV.Resources.coralBahsei = false
	end
	
	if not cm.inUse then return end
	
	InitializeModules()
	BuildMenus()
	Register()
	
	if not cm.metadata then cm.metadata = {} end
	
	cm.metadata.currentCharacterName = cm.formatZOSString(GetUnitName("player"), "name")
    cm.metadata.inCombat = IsUnitInCombat("player")
	
	cm.Abilities.currentlyEquippedAbilities = {}
		
	-- StackTracker.classId = GetUnitClassId("player")
	-- StackTracker.class = StackTracker.CLASS[StackTracker.classId]

    cm.Progressbar.currentEvent = nil
	cm.Progressbar.gcdEvent = {finished = 0}

    -- cm.gcd = 1000

	-- cm.Progressbar = {}
	cm.Progressbar.activeMount = {}
	cm.Progressbar.activeMount.name = Util.Text.CropZOSString(GetCollectibleNickname(GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_MOUNT,GAMEPLAY_ACTOR_CATEGORY_PLAYER)), "collectible")
	cm.Progressbar.activeMount.icon = GetCollectibleIcon(GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_MOUNT,GAMEPLAY_ACTOR_CATEGORY_PLAYER))
	cm.Progressbar.activeMount.action = ""
	cm.Progressbar.itemUsed = nil
	cm.Progressbar.collectibleInUse = nil
	cm.Progressbar.synergy = {}
    cm.Progressbar.UI = cm:BuildUI()
	
	
	-- to prevent triggering on initial load
	cm.Progressbar.soundTickPlayed = true
	cm.Progressbar.soundTockPlayed = true
	cm.lastAbilityFinished = 0
	cm.abilityFinished = 0
	
	Util.Ability.Tracker.CombatMetronome = cm
    Util.Ability.Tracker:Start()
	
	-----------------------
	---- Stack Tracker ----
	-----------------------
	
	StackTracker.availableSkills = {}
	StackTracker.AVAILABLE_TRACKING_IDS = {}
	StackTracker.slottedSkills = {}
	StackTracker:IsTrackingAvailable()
	
	StackTracker:MorphCheck()
	
	StackTracker.trackedIds = {}
	StackTracker.stacks = {}
	StackTracker.UI = {}
	
	------------------------------
	---- Light Attack Tracker ----
	------------------------------
	
	LATracker:BuildUI()
	LATracker.frame:SetUnlocked(CombatMetronome.SV.LATracker.isUnlocked)
	
	--------------
	-- Metadata --
	--------------
	
	cm:BuildListOfCurrentlyEquippedAbilities()
	
	if cm.versionCheck ~= cm.SV.lastAddOnVersion then cm.SV.showBetaMessage = true end
	cm.CreateNotifications()
end

local function OnAddOnLoaded(_,name)
	if name ~= cm.name then return end
	
	EVENT_MANAGER:UnregisterForEvent(cm.name.."load", EVENT_ADD_ON_LOADED)

	Init()
end

EVENT_MANAGER:RegisterForEvent(cm.name.."load",	EVENT_ADD_ON_LOADED, OnAddOnLoaded)