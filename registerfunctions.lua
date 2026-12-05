CombatMetronome = CombatMetronome or {}
local cm = CombatMetronome
local em = EVENT_MANAGER
local sv = cm.SV or {Progressbar = {}, LATracker = {}, Resources = {}, StackTracker = {}}

cm.eventsRegistered = {}
cm.modulesRegistered = {}
cm.RegisterFunctions = {}

local er = cm.eventsRegistered
local rf = cm.RegisterFunctions

local needsOutgoingCombatEvents = sv.Progressbar.inUse or sv.LATracker.inUse or (cm.modulesRegistered.StackTracker and cm.modulesRegistered.StackTracker.CW)

function rf.RegisterUpdater()
	if cm.eventsRegistered.updater then return end
	
	em:RegisterForUpdate(cm.name.."Updater", 1000 / 60, function()
		if cm.SV.Progressbar.inUse then
			cm.Abilities.TrackerUpdate()
			cm.Progressbar.Update()
		end
		
		if cm.SV.Resources.inUse then
			cm.Resources.Update()
		end
		
		if cm.StackTracker.hasActiveTimers then
			cm.StackTracker.UpdateTimers()
		end
	end)
	cm.eventsRegistered.updater = true
end

function rf.UnregisterUpdater()
	if not cm.eventsRegistered.updater then return end
	
	em:UnregisterForUpdate(cm.name.."Updater")
	cm.eventsRegistered.updater = false
end

function rf.RegisterMetadata()
	if cm.eventsRegistered.metaData then return end
	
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
	
	em:RegisterForEvent(
		cm.name.."CharacterLoaded",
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
	
	cm.eventsRegistered.metaData = true
end

function rf.UnregisterMetadata()
	if not cm.eventsRegistered.metaData then return end
	if sv.Progressbar.inUse or sv.Resources.inUse or sv.LATracker.inUse or cm.StackTracker.isActive then return end
	
	em:UnregisterForEvent(cm.name.."CombatStateChange", EVENT_PLAYER_COMBAT_STATE)
	em:UnregisterForEvent(cm.name.."CharacterActivated", EVENT_PLAYER_ACTIVATED)
	
	cm.eventsRegistered.metaData = false
end

function rf.RegisterAbilityUpdaters()
	if cm.eventsRegistered.abilityUpdaters then return end
	
	em:RegisterForEvent(cm.name.."BarSwap", EVENT_ACTION_SLOTS_ACTIVE_HOTBAR_UPDATED, function(...)
		-- self:HandleBarSwap(...)
	end)
	
	em:RegisterForEvent(
        cm.name.."ArmoryBuildRestore",
        EVENT_ARMORY_BUILD_RESTORE_RESPONSE,
        function(_, result, _)
			-- callLater needed, since the abilities are only updated after the event fired
			zo_callLater(function() StackTracker:AbilityUpdater() end, 10)
		end
    )
	
	em:RegisterForEvent(
        cm.name.."RespecResult",
        EVENT_SKILL_RESPEC_RESULT,
        function(_, result)
			if result ~= RESPEC_RESULT_SUCCESS then
				return
			end
			-- self.isRespec = true
			StackTracker:AbilityUpdater()
        end
    )
	
	em:RegisterForEvent(cm.name.."FullSkillUpdate", EVENT_SKILLS_FULL_UPDATE, function() -- triggers after switching max resources to update ability costs
        
    end)
	
	cm.eventsRegistered.abilityUpdaters = true
end

function rf.UnregisterAbilityUpdaters()
	if not cm.eventsRegistered.abilityUpdaters then return end
	if sv.Progressbar.inUse or next(cm.modulesRegistered.StackTracker) then return end
	
	em:UnregisterForEvent(cm.name.."BarSwap", EVENT_ACTION_SLOTS_ACTIVE_HOTBAR_UPDATED)
	em:UnregisterForEvent(cm.name.."ArmoryBuildRestore", EVENT_ARMORY_BUILD_RESTORE_RESPONSE)
	em:UnregisterForEvent(cm.name.."RespecResult", EVENT_SKILL_RESPEC_RESULT)
	em:UnregisterForEvent(cm.name.."FullSkillUpdate", EVENT_SKILLS_FULL_UPDATE)
	
	cm.eventsRegistered.abilityUpdaters = false
end

function rf.RegisterMostOfProgressbar()
	if cm.eventsRegistered.mostOfProgressbar then return end
	
	em:RegisterForEvent(cm.name.."SlotUsed", EVENT_ACTION_SLOT_ABILITY_USED, function(_, slot)
		-- if slot >2 and slot < 9 then self:HandleSlotUsed(_, slot) end
	end)
	
	em:RegisterForEvent(cm.name.."PlayerDead", EVENT_PLAYER_DEAD, function()
		-- self:CancelCurrentEvent("Player dead")
		-- self:CancelEvent("Player dead")
	end)
	
	em:RegisterForEvent(cm.name.."IncomingCombatEvents", EVENT_COMBAT_EVENT, function(...)
		-- self:HandleIncomingCombatEvent(...) 
	end)
	em:AddFilterForEvent(cm.name.."IncomingCombatEvents", EVENT_COMBAT_EVENT, REGISTER_FILTER_TARGET_COMBAT_UNIT_TYPE, COMBAT_UNIT_TYPE_PLAYER)
	
	em:RegisterForEvent(cm.name.."MountedState", EVENT_MOUNTED_STATE_CHANGED, function(_, mounted)
		-- self.mountedState = mounted
		-- if not mounted then self.lastMounted = GetFrameTimeMilliseconds() end
	end)
	
	em:RegisterForEvent(cm.name.."WeaponLockChange", EVENT_WEAPON_PAIR_LOCK_CHANGED, function(_, locked)
		-- Ability.Tracker:HandleWeaponLockChange(locked)
	end)
	
	em:RegisterForEvent(cm.name.."CooldownsUpdated", EVENT_ACTION_UPDATE_COOLDOWNS, function()
		-- self:HandleCooldownsUpdated()
	end)
	
	em:RegisterForEvent(cm.name.."UpdateScribedSkills", EVENT_END_CRAFTING_STATION_INTERACT, function(_, craftType, _)
		if craftType == CRAFTING_TYPE_SCRIBING then cm.Abilities.updateScribedSkills() end
	end)
	
	cm.eventsRegistered.mostOfProgressbar = true
end

function rf.UnregisterMostOfProgressbar()
	if not cm.eventsRegistered.mostOfProgressbar then return end
	
	em:UnregisterForEvent(cm.name.."SlotUsed", EVENT_ACTION_SLOT_ABILITY_USED)
	em:UnregisterForEvent(cm.name.."PlayerDead", EVENT_PLAYER_DEAD)
	em:UnregisterForEvent(cm.name.."IncomingCombatEvents", EVENT_COMBAT_EVENT)
	em:UnregisterForEvent(cm.name.."MountedState", EVENT_MOUNTED_STATE_CHANGED)
	em:UnregisterForEvent(cm.name.."CooldownsUpdated", EVENT_ACTION_UPDATE_COOLDOWNS)
	em:UnregisterForEvent(cm.name.."WeaponLockChange", EVENT_WEAPON_PAIR_LOCK_CHANGED)
	em:UnregisterForEvent(cm.name.."UpdateScribedSkills", EVENT_END_CRAFTING_STATION_INTERACT)
	
	cm.eventsRegistered.mostOfProgressbar = false
end

function rf.RegisterItemsTracker()
	if cm.eventsRegistered.itemTracker then return end
	
	em:RegisterForEvent(
		cm.name.."InventoryItemUsed",
		EVENT_INVENTORY_ITEM_USED,
		function()
			if cm.SV.Progressbar.trackGCD and cm.Progressbar.gcdEvent.finished <= GetFrameTimeMilliseconds() then
				local bagSize = GetBagSize(1)
				cm:SetIconsAndNamesNil()
				cm.Progressbar.itemCache = {}
				cm.Progressbar.itemCache.name = {}
				cm.Progressbar.itemCache.icon = {}
				for i = 1, bagSize do
					cm.Progressbar.itemCache.name[i] = cm.formatZOSString(GetItemName(1, i), "item")
					cm.Progressbar.itemCache.icon[i] = GetItemInfo(1, i)
				end
			end
		end
	)

	em:RegisterForEvent(
		cm.name.."InventoryItemInfo",
		EVENT_INVENTORY_SINGLE_SLOT_UPDATE,
		function(_, _, slotId, _, _, _, stackCountChange, _, _, _, _)
			if stackCountChange ~= -1 then return end
			if sv.Progressbar.trackGCD and cm.Progressbar.gcdEvent.finished <= GetFrameTimeMilliseconds() then
				if not cm.Progressbar.synergy.wasUsed and cm.itemCache then
					cm:SetIconsAndNamesNil()
					cm.Progressbar.itemUsed = {
						["name"] = cm.Progressbar.itemCache.name[slotId],
						["icon"] = cm.Progressbar.itemCache.icon[slotId]
					}
					cm.Progressbar.itemCache = nil
				end
			end
		end
	)
	
	em:AddFilterForEvent(
		cm.name.."InventoryItemInfo",
		EVENT_INVENTORY_SINGLE_SLOT_UPDATE,
		REGISTER_FILTER_BAG_ID,
		BAG_BACKPACK
	)
	
	em:AddFilterForEvent(
		cm.name.."InventoryItemInfo",
		EVENT_INVENTORY_SINGLE_SLOT_UPDATE,
		REGISTER_FILTER_INVENTORY_UPDATE_REASON,
		INVENTORY_UPDATE_REASON_DEFAULT
	)
	
	cm.eventsRegistered.itemTracker = true
end

function rf.UnregisterItemsTracker()
	if not cm.eventsRegistered.itemTracker then return end
	
	em:UnregisterForEvent(cm.name.."InventoryItemUsed", EVENT_INVENTORY_ITEM_USED)
	em:UnregisterForEvent(cm.name.."InventoryItemInfo", EVENT_INVENTORY_SINGLE_SLOT_UPDATE)
	
	cm.eventsRegistered.itemTracker = false
end

function rf.RegisterCollectiblesTracker()
	if cm.eventsRegistered.collectiblesTracker then return end
	
	em:RegisterForEvent(
		cm.name.."CollectibleUsed",
		EVENT_COLLECTIBLE_UPDATED,
		function(_, id)
			if sv.Progressbar.trackGCD then
				local name,_,icon,_,_,_,_,type,_ = GetCollectibleInfo(id)
				if type == COLLECTIBLE_CATEGORY_TYPE_ASSISTANT or type == COLLECTIBLE_CATEGORY_TYPE_COMPANION and cm.Progressbar.gcdEvent.finished <= GetFrameTimeMilliseconds() then
					cm:SetIconsAndNamesNil()
					cm.Progressbar.collectibleInUse = {}
					cm.Progressbar.collectibleInUse.name = cm.formatZOSString(name, "collectible")
					cm.Progressbar.collectibleInUse.icon = icon
				end
				if type == COLLECTIBLE_CATEGORY_TYPE_MOUNT then
					cm.Progressbar.activeMount.name = cm.formatZOSString(GetCollectibleNickname(id), "collectible")
					cm.Progressbar.activeMount.icon = icon
					if cm.menu.icons[2] then
						cm.menu.icons[2]:SetTexture(icon)
					end
				end
			end
		end
	)
	
	cm.eventsRegistered.collectiblesTracker = true
end

function rf.UnregisterCollectiblesTracker()
	if not cm.eventsRegistered.collectiblesTracker then return end
	
	em:UnregisterForEvent(cm.name.."CollectibleUsed", EVENT_COLLECTIBLE_UPDATED)
	
	cm.eventsRegistered.collectiblesTracker = false
end

function rf.RegisterSynergyTracker()
	if cm.eventsRegistered.synergyTracker then return end
	
	em:RegisterForEvent(
		cm.name.."SynergyChanged",
		EVENT_SYNERGY_ABILITY_CHANGED,
		function()
			if cm.SV.Progressbar.trackGCD and cm.Progressbar.gcdEvent.finished <= GetFrameTimeMilliseconds() then
				local hasSynergy, name, icon, _, _ = GetCurrentSynergyInfo()
				if hasSynergy then
					cm.Progressbar.synergy.name = cm.formatZOSString(name, "synergy")
					cm.Progressbar.synergy.icon = icon
				end
			end
		end
	)	
	
	rf.RegisterOutgoingCombatEvents()
	
	cm.eventsRegistered.synergyTracker = true
end

function rf.RegisterOutgoingCombatEvents()
	if cm.eventsRegistered.outgoingCombatEvents then return end
	
	em:RegisterForEvent(cm.name.."OutgoingCombatEvents", EVENT_COMBAT_EVENT, function(...)
		if cm.Progressbar.inUse then
			cm.AbilityTracker.HandleOutgoingCombatEvent(...)
			if sv.Progressbar.trackGCD and (sv.Progressbar.trackRolldodge or sv.Progressbar.trackMounting or sv.Progressbar.trackBreakingFree) then
				cm.Progressbar.HandleOutgoingCombatEvent(...)
			end
		end
		if cm.LATracker.inUse then
			cm.LATracker.HandleLightAttacks(...)
		end
	end)
	em:AddFilterForEvent(cm.name.."OutgoingCombatEvents", EVENT_COMBAT_EVENT, REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE, COMBAT_UNIT_TYPE_PLAYER)
	cm.eventsRegistered.outgoingCombatEvents = true
end

function rf.UnregisterOutgoingCombatEvents()
	if not cm.eventsRegistered.outgoingCombatEvents then return end
	if sv.Progressbar.inUse or sv.LATracker.inUse or (cm.modulesRegistered.StackTracker and cm.modulesRegistered.StackTracker.CW) then return end
	
	em:UnregisterForEvent(cm.name.."OutgoingCombatEvents", EVENT_COMBAT_EVENT)
	cm.eventsRegistered.outgoingCombatEvents = false
end

function rf.RegisterProgressbar()
	if cm.modulesRegistered.Progressbar then return end
	
	rf.RegisterMetadata()
	rf.RegisterAbilityUpdaters()
	rf.RegisterUpdater()
	rf.RegisterMostOfProgressbar()
	
	if sv.Progressbar.trackGCD then
		if sv.Progressbar.trackItems then rf.RegisterItemsTracker() end
		if sv.Progressbar.trackCollectibles then rf.RegisterCollectiblesTracker() end
		if sv.Progressbar.trackSynergies then rf.RegisterSynergyTracker() end end
	end
	
	cm.modulesRegistered.Progressbar = true
end

function rf.RegisterResources()
	if cm.modulesRegistered.Resources then return end
	rf.RegisterUpdater()
	rf.RegisterGuardTracker()
	
	cm.modulesRegistered.Resources = true
end

function rf.RegisterLATracker()
	rf.RegisterOutgoingCombatEvents()
	
	cm.modulesRegistered.LATracker = true
end

function rf.RegisterStackTracker()
	if not cm.modulesRegistered.StackTracker then cm.modulesRegistered.StackTracker = {} end
	for skill in pairs() do
		if not cm.modulesRegistered.StackTracker[skill] then 
			if skill == "CW" then rf.RegisterOutgoingCombatEvents() end
			
			cm.modulesRegistered.StackTracker[skill] = true
		end
	end
	rf.RegisterAbilityUpdaters()
	rf.RegisterMetadata()
end

function rf.UnregisterProgressbar()
	if not cm.modulesRegistered.Progressbar then return end
	if not (sv.Resources.inUse and sv.Progressbar.inUse and cm.StackTracker.hasActiveTimers) then
		rf.UnregisterUpdater()
	end
	
	cm.modulesRegistered.Progressbar = false
end

function rf.UnregisterResources()
	if not cm.modulesRegistered.Resources then return end
	if not (sv.Resources.inUse and sv.Progressbar.inUse and cm.StackTracker.hasActiveTimers) then
		rf.UnregisterUpdater()
	end
	rf.UnregisterGuardTracker()
	
	cm.modulesRegistered.Resources = false
end

function rf.UnregisterLATracker()
	if not cm.modulesRegistered.LATracker then return end
	if sv.Progressbar.inUse or (cm.modulesRegistered.StackTracker then
		rf.UnregisterOutgoingCombatEvents()
	end
	
	cm.modulesRegistered.LATracker = true
end

function rf.UnregisterStackTracker()
	for skill in pairs() do
		if skill == "CW" and not (sv.Progressbar.inUse and sv.LATracker.inUse) then
			rf.UnregisterOutgoingCombatEvents()
		end
	end
	if cm.modulesRegistered.StackTracker == {} then cm.modulesRegistered.StackTracker = nil end
end