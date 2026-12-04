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
	
	if cm.SV.Progressbar.inUse or cm.SV.Resources.inUse or cm.StackTracker.hasActiveTimers then
		cm.RegisterFunctions.RegisterUpdater()
	end
	
	if cm.SV.Progressbar.inUse then
		em:RegisterForEvent(cm.name.."SlotUsed", EVENT_ACTION_SLOT_ABILITY_USED, function(_, slot)
			-- if slot >2 and slot < 9 then self:HandleSlotUsed(_, slot) end
		end)
	end
	
	if cm.SV.Progressbar.inUse then
		em:RegisterForEvent(cm.name.."PlayerDead", EVENT_PLAYER_DEAD, function()
			-- self:CancelCurrentEvent("Player dead")
			-- self:CancelEvent("Player dead")
		end)
	end
	
	if cm.SV.Progressbar.inUse then
		em:RegisterForEvent(cm.name.."IncomingCombatEvent", EVENT_COMBAT_EVENT, function(...)
			-- self:HandleIncomingCombatEvent(...) 
		end)
		em:AddFilterForEvent(cm.name.."IncomingCombatEvent", EVENT_COMBAT_EVENT, REGISTER_FILTER_TARGET_COMBAT_UNIT_TYPE, COMBAT_UNIT_TYPE_PLAYER)
	end

	if cm.SV.Progressbar.inUse then
		em:RegisterForEvent(cm.name.."OutgoingCombatEvent", EVENT_COMBAT_EVENT, function(...)
			-- self:HandleOutgoingCombatEvent(...) 
		end)
		em:AddFilterForEvent(cm.name.."OutgoingCombatEvent", EVENT_COMBAT_EVENT, REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE, COMBAT_UNIT_TYPE_PLAYER)
	end
	
	if cm.SV.Progressbar.inUse then
		em:RegisterForEvent(cm.name.."MountedState", EVENT_MOUNTED_STATE_CHANGED, function(_, mounted)
			-- self.mountedState = mounted
			-- if not mounted then self.lastMounted = GetFrameTimeMilliseconds() end
		end)
	end
	
	if cm.SV.Progressbar.inUse then
		em:RegisterForEvent(cm.name.."CooldownsUpdated", EVENT_ACTION_UPDATE_COOLDOWNS, function()
			-- self:HandleCooldownsUpdated()
		end)
	end
	
	if cm.SV.Progressbar.inUse then
		em:RegisterForEvent(cm.name.."BarSwap", EVENT_ACTION_SLOTS_ACTIVE_HOTBAR_UPDATED, function(...)
			-- self:HandleBarSwap(...)
		end)
	end
		
	em:RegisterForEvent(cm.name.."CombatStateChange", EVENT_PLAYER_COMBAT_STATE, function(_, inCombat)
		self.inCombat = inCombat == true
		LATracker:ManageLATracker(inCombat)
		if self.SV.StackTracker.onlyInCombat and not inCombat then
			for skill, _ in pairs(StackTracker.availableSkills) do
				StackTracker:HideTracker(skill, StackTracker.stacks[skill] == 0)
			end
		else
			for skill, _ in pairs(StackTracker.availableSkills) do
				StackTracker:HideTracker(skill, false)
			end
		end
		-- reset unlocked status on StackTrackers upon inCombat change
		if self.SV.StackTracker.isUnlocked then
			self.SV.StackTracker.isUnlocked = false
			for skill, _ in pairs(StackTracker.availableSkills) do
				if StackTracker.UI[skill] then 
					StackTracker.UI[skill].stacksWindow:SetMovable(false)
				end
			end
		end
		-- Ability.Tracker:ResetDebugCount(inCombat)
	end)
	
	if cm.SV.Progressbar.inUse then
		em:RegisterForEvent(cm.name.."WeaponLockChange", EVENT_WEAPON_PAIR_LOCK_CHANGED, function(_, locked)
			-- Ability.Tracker:HandleWeaponLockChange(locked)
		end)
	end
	
	if cm.SV.Progressbar.inUse then
		em:RegisterForEvent(cm.name.."UpdateScribedSkills", EVENT_END_CRAFTING_STATION_INTERACT, function(_, craftType, _)
			if craftType == CRAFTING_TYPE_SCRIBING then cm.Abilities.updateScribedSkills() end
		end)
	end
	
	em:RegisterForEvent(
        self.name.."ArmoryBuildRestore",
        EVENT_ARMORY_BUILD_RESTORE_RESPONSE,
        function(_, result, _)
			-- callLater needed, since the abilities are only updated after the event fired
			zo_callLater(function() StackTracker:AbilityUpdater() end, 10)
		end
    )
	
	em:RegisterForEvent(
        self.name.."RespecResult",
        EVENT_SKILL_RESPEC_RESULT,
        function(_, result)
			-- if (result ~= RESPEC_RESULT_SUCCESS) then
				-- return
			-- end
			-- self.isRespec = true
			StackTracker:AbilityUpdater()
        end
    )
	
	EVENT_MANAGER:RegisterForEvent(
		self.name.."CharacterLoaded",
		EVENT_PLAYER_ACTIVATED,
		function(_,_)
			self.inPVPZone = self:IsInPvPZone()
			self:CMPVPSwitch()
			self:ResourcesPVPSwitch()
			self.LATracker:DisplayText()
			for skill, _ in pairs(CombatMetronome.StackTracker.SKILL_ATTRIBUTES) do	
				StackTracker:PVPSwitch(skill)
			end
			
			-- Get current stack count if you left an instance
			for skill, _ in pairs(StackTracker.availableSkills) do
				-- if StackTracker.availableSkills[skill] and StackTracker:CheckIfSlotted(skill) and CombatMetronome.SV.StackTracker[skill].tracked then
				if StackTracker.availableSkills[skill] and StackTracker.slottedSkills[skill] and CombatMetronome.SV.StackTracker[skill].tracked then
					StackTracker.stacks[skill] = StackTracker:GetCurrentStacks(skill)
					StackTracker:ChangeStackCount(skill, StackTracker.stacks[skill])
				end
			end
		end
	)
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