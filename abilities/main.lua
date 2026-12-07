CombatMetronome = CombatMetronome or {}

local cm = CombatMetronome
local sv = CombatMetronome.SV
cm.Abilities = {}
local ab = cm.Abilities
local stack = cm.StackTracker
local res = cm.Resources

-- ab.currentlyEquippedAbilities = {data = {}, list = {}}
ab.currentlyActiveSkillLines = {}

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

local function GetActiveSkillLineIds()
	ab.currentlyActiveSkillLines = {}
	for i= 1, GetNumSkillLines() do
		local _,_,isActive = GetSkillLineDynamicInfo(SKILL_TYPE_CLASS, i)
		if isActive then
			local id = GetSkillLineId(SKILL_TYPE_CLASS,i)
			
			ab.currentlyActiveSkillLines[id] = true
			
			if #ab.currentlyActiveSkillLines == 3 then break end
		end
	end
end

local function AreStackableAbilitiesActive()
	local isActive = stack.isActive
	for skill, tbl in pairs(cm.StackTracker.SKILL_ATTRIBUTES) do
		for i = 1, #tbl.skillLineId do
			if ab.currentlyActiveSkillLines[tbl.skillLineId[i]] then
				stack.availableSkills[skill] = true
				break
			end
			stack.availableSkills[skill] = nil
		end
	end
	for skill in pairs(stack.availableSkills) do
		if sv.StackTracker[skill].tracked and skill ~= "Crux" then
			local morph = ""
			if skill == "GF" then
				morph = stack.GetActiveMorphData("GF")
			elseif skill == "FS" then
				morph = stack.GetActiveMorphData("FS")
			else
				morph = skill
			end
			for _, as in ipairs(ab.currentlyEquippedAbilities.data) do
				if stack.ALL_IDS[as.id] then
					stack.trackedIds[skill] = stack.BUFF_IDS[morph]
					isActive = true
					break
				end
			end
		end
		if #stack.availableSkills == 3 then break end
	end
	stack.isActive = isActive
end

function ab.AbilityUpdater()	
	ab.GetSlottedAbilities(true, GetActiveHotbarCategory())
	ab.BuildListOfCurrentlyEquippedAbilities()
	
	if sv.StackTracker.inUse then
		GetActiveSkillLineIds()
		stack.trackedIds = {}
		AreStackableAbilitiesActive()
		cm.RegisterFunctions.UnregisterStackTracker()
		if stack.isActive then cm.RegisterFunctions.RegisterStackTracker() end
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
					if stack.ABILITIES_USING_OR_GENERATING_CRUX[actionSlot.id] and sv.StackTracker.Crux.tracked and not stack.trackedIds["Crux"] then
						stack.trackedIds["Crux"] = stack.SKILL_ATTRIBUTES.Crux.id
						stack.isActive = true
					end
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
	
	ab.currentlyEquippedAbilities = {data = {}, list = {}}
	if stack.isActive then stack.isActive = false end
	
	if hotbarCategories[hotbarCategory] then
		if hotbarCategory == HOTBAR_CATEGORY_PRIMARY or hotbarCategory == HOTBAR_CATEGORY_BACKUP then
			ab.currentlyEquippedAbilities.data = StoreAbilitiesOnActionBar(HOTBAR_CATEGORY_PRIMARY, HOTBAR_CATEGORY_BACKUP)
		else
			ab.currentlyEquippedAbilities.data = StoreAbilitiesOnActionBar(hotbarCategory)
		end
	end
	
	ab.BuildListOfCurrentlyEquippedAbilities()
end

function ab.BuildListOfCurrentlyEquippedAbilities()
	res.executeAbilityThreshold = 0
		
	-- clear current list
	if ab.currentlyEquippedAbilities.list then
		for i in pairs(ab.currentlyEquippedAbilities.list) do ab.currentlyEquippedAbilities.list[i] = nil end
	end
	
	if not ab.currentlyEquippedAbilities.list then ab.currentlyEquippedAbilities.list = {} end
	
	local executeAbilityFound = false
	for i, skill in ipairs(ab.currentlyEquippedAbilities.data) do
		ab.currentlyEquippedAbilities.list[i] = tostring("|t20:20:"..skill.icon.."|t "..skill.name)
			
		-- EXECUTE check
		if res.EXECUTE_ABILITIES[skill.id] then
			-- CombatMetronome.debug:Print("Execute ability found, adjusting execute threshold")
			res.executeAbilityThreshold = math.max(res.EXECUTE_ABILITIES[skill.id], res.executeAbilityThreshold)
		end
		
	end
	ab.CalculateExecuteThreshold()
	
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

function ab.CalculateExecuteThreshold()
	res.executeThreshold = math.max(sv.Resources.showHealth and sv.Resources.hpHighlightThreshold or 0, sv.Resources.showExecuteReminder and res.executeAbilityThreshold or 0)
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