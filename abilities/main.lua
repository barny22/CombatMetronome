CombatMetronome = CombatMetronome or {}

local cm = CombatMetronome
local sv = CombatMetronome.SV
cm.Abilities = {}
local ab = cm.Abilities
local res = cm.Resources

ab.currentlyEquippedAbilities = {data = {}, list = {}}

local hotbarCategories = {
	-- category - slotsToUpdate
	[HOTBAR_CATEGORY_BACKUP] = ["HOTBAR_CATEGORY_BACKUP"],
	[HOTBAR_CATEGORY_CHAMPION] = ["HOTBAR_CATEGORY_CHAMPION"],
	[HOTBAR_CATEGORY_DAEDRIC_ARTIFACT] = ["HOTBAR_CATEGORY_DAEDRIC_ARTIFACT"],
	-- [HOTBAR_CATEGORY_OVERLOAD] = ["HOTBAR_CATEGORY_OVERLOAD"],
	[HOTBAR_CATEGORY_PRIMARY] = ["HOTBAR_CATEGORY_PRIMARY"],
	[HOTBAR_CATEGORY_TEMPORARY] = ["HOTBAR_CATEGORY_TEMPORARY"],
	[HOTBAR_CATEGORY_WEREWOLF] = ["HOTBAR_CATEGORY_WEREWOLF"],
}

function ab.AbilityUpdater()	
	ab.GetSlottedAbilities(true, GetActiveHotbarCategory())
	ab.BuildListOfCurrentlyEquippedAbilities()
	
	
	if sv.StackTracker.inUse then
		
	end
end

local function StoreAbilitiesOnActionBar(hotbarCategory, additionalHotbarCategory)
    local actionSlots = {}  -- Create a table to store action slots
	
	local function IsAlreadyInList(id)
		for i, entry in ipairs(actionSlots) do
			if entry.id == id then return true end
		end
		return false
	end
	
	local hotbarsToStore = {}
	table.insert(hotbarsToStore, hotbarCategory)
	if additionalHotbarCategory then table.insert(hotbarsToStore, additionalHotbarCategory) end
		

    for _, j in ipairs(hotbarsToStore) do
        for i = 3, 8 do
            local actionSlot = {}  -- Create a new table for each action slot
			local slotType = GetSlotType(i, j)
            -- setmetatable(actionSlot, {__index = index})
            if slotType then
				actionSlot.place = tostring(hotbarCategories[j]..i)
				if slotType == ACTION_TYPE_CRAFTED_ABILITY then
					actionSlot.id = GetAbilityIdForCraftedAbilityId(GetSlotBoundId(i, j))
				else
					actionSlot.id = GetSlotBoundId(i, j)
				end
				if (actionSlot.id ~= 0) and not IsAlreadyInList(actionSlot.id) then
					actionSlot.icon = GetAbilityIcon(actionSlot.id)
					actionSlot.name = cm.formatZOSString(GetAbilityName(actionSlot.id), "ability")
					local sType, index = GetSpecificSkillAbilityKeysByAbilityId(actionSlot.id)
					actionSlot.skillLine = GetSkillLineId(sType, index)

					table.insert(actionSlots, actionSlot)  -- Add the current action slot to the table
					if not ab.cache[actionSlot.id] then ab.CacheId(actionSlot.id) end
				end
			end
        end
    end

    return actionSlots
end

function ab.GetSlottedAbilities(didActiveHotbarChange, hotbarCategory)
	if not didActiveHotbarChange then return end
	
	if hotbarCategories[hotbarCategory] then
		if hotbarCategory == HOTBAR_CATEGORY_PRIMARY or hotbarCategory == HOTBAR_CATEGORY_BACKUP then
			ab.currentlyEquippedAbilities.data = StoreAbilitiesOnActionBar(HOTBAR_CATEGORY_PRIMARY, HOTBAR_CATEGORY_BACKUP)
		else
			ab.currentlyEquippedAbilities.data = StoreAbilitiesOnActionBar(hotbarCategory)
		end
	end
end

function ab.BuildListOfCurrentlyEquippedAbilities()
	res.executeAbilityThreshold = 0
	
	self.currentlyEquippedAbilities.data = Util.Stacks:StoreAbilitiesOnActionBar()
	
	-- clear current list
	if self.currentlyEquippedAbilities.list then
		for i in pairs(self.currentlyEquippedAbilities.list) do self.currentlyEquippedAbilities.list[i] = nil end
	end
	
	if not self.currentlyEquippedAbilities.list then self.currentlyEquippedAbilities.list = {} end
	
	local executeAbilityFound = false
	self.StackTracker.slottedSkills = {}
	for i, skill in ipairs(self.currentlyEquippedAbilities.data) do
		self.currentlyEquippedAbilities.list[i] = tostring("|t20:20:"..skill.icon.."|t "..skill.name)
		
		-- SLOTTED Skills check
		-- for skill in pairs(self.StackTracker.slottedSkills) do
			-- self.StackTracker.slottedSkills[skill] = nil
		-- end
		
		if self.StackTracker.AVAILABLE_TRACKING_IDS[skill.id] then
			self.StackTracker.slottedSkills[self.StackTracker.AVAILABLE_TRACKING_IDS[skill.id]] = true
		end
		
		if self.StackTracker.availableSkills.Crux and not self.StackTracker.slottedSkills.Crux then
			for _, data in ipairs(self.currentlyEquippedAbilities.data) do
				if self.StackTracker.ABILITIES_USING_OR_GENERATING_CRUX[data.id] then
					self.StackTracker.slottedSkills.Crux = true
					break
				end
				self.StackTracker.slottedSkills.Crux = false
			end
		end
		
		-- EXECUTE check
		if self.Resources.EXECUTE_ABILITIES[skill.id] then
			-- CombatMetronome.debug:Print("Execute ability found, adjusting execute threshold")
			self.Resources.executeAbilityThreshold = math.max(self.Resources.EXECUTE_ABILITIES[skill.id], self.Resources.executeAbilityThreshold)
		end
		
	end
	self:CalculateExecuteThreshold()
	
	-- refresh equipped ability list
	local panelOptions = {
		Progressbar = "Currently equipped abilities:",
		General = "Add ability ID to debug whitelist",
	}
	
	for panel, option in pairs(panelOptions) do
		if self.menu.panels and self.menu.panels[panel] then
			local panelControls = self.menu.panels[panel].controlsToRefresh
			for i = 1, #panelControls do
				local control = panelControls[i]
				if (control.data and control.data.name == option) then
					-- CombatMetronome.debug:Print("Updating currently equipped skills")
					-- self.currentlyEquippedAbilities = self:BuildListOfCurrentlyEquippedAbilities()
					control:UpdateChoices()
					control:UpdateValue()
					break
				end
			end
		end
	end
end

function CombatMetronome:CalculateExecuteThreshold()
	self.Resources.executeThreshold = math.max(CombatMetronome.SV.Resources.showHealth and CombatMetronome.SV.Resources.hpHighlightThreshold or 0, self.Resources.executeAbilityThreshold)
end

function ab.updateScribedSkills()
	for i = 1, 12 do
        local abilityId = GetAbilityIdForCraftedAbilityId(i)
        ab.cache[abilityId] = nil
        ab.CacheId(abilityId)
    end
end

function ab.CacheId(id)
    local o = ab.cache[id]
    if (o) then
        return o 
    end

	o = { }
	-- setmetatable(o, self)
	-- self.__index = self

    o.id = id
    o.name = cm.formatZOSString(GetAbilityName(id), "ability")
    local channeled, duration = GetAbilityCastInfo(id)
    o.channeled = channeled
    if channeled then
        o.channelTime = duration
        o.castTime = 0
    else
        o.castTime = duration
        o.channelTime = 0
    end
    -- end
    o.delay = duration or 0
    o.instant = not (o.castTime > 0 or (o.channeled and o.channelTime > 0))
    o.casted = not (o.instant or o.channeled)
    o.target = GetAbilityTargetDescription(id)
	o.icon = GetAbilityIcon(id)

    o.duration = GetAbilityDuration(id)
    o.buffType = GetAbilityBuffType(id)
    o.isTankAbility, 
    o.isHealerAbility, 
    o.isDamageAbility = GetAbilityRoles(id)

    o.ground = o.target == targetConstants.ground
    o.enemy = o.target == targetConstants.enemy
    o.ally = o.target == targetConstants.ally
    
    o.isMendWounds = mendWoundsIds[id] or false
    o.isMeditate = meditateIds[id] or false
    if o.isMeditate then o.delay = 1000 end
    
    o.checkForDeadTarget = ((o.enemy or o.ally) and duration > 1000) or (o.isMendWounds)
    
    o.heavy = o.id == GetSlotBoundId(2) and not o.isMendWounds
    o.light = o.id == GetSlotBoundId(1) and not o.isMendWounds
    
    o.hasProgression,
    o.progressionIndex = GetAbilityProgressionXPInfoFromAbilityId(id)

    if o.hasProgression then
        o.baseName,
        o.morph,
        o.rank = GetAbilityProgressionInfo(o.progressionIndex)

        o.baseId = GetAbilityProgressionAbilityId(o.progressionIndex, 0, 1)
    end

    if (o.name) then
        ab.nameCache[o.name] = o
    end
    
    ab.cache[id] = o

    return o
end