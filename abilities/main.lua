CombatMetronome = CombatMetronome or {}

local cm = CombatMetronome
local sv = CombatMetronome.SV
cm.Abilities = {}
local ab = cm.Abilities
local stack = cm.StackTracker
local res = cm.Resources

-- ab.currentlyEquippedAbilities = {data = {}, list = {}}
-- ab.currentlyActiveSkillLines = {}

local menusToRefresh = {
	Progressbar = "AbilityAdjustListDropdown",
	General = "AbilityWhitelistDropdown",
}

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

-- local function GetActiveSkillLineIds()
	-- ab.currentlyActiveSkillLines = {}
	-- for i= 1, GetNumSkillLines() do
		-- local _,_,isActive = GetSkillLineDynamicInfo(SKILL_TYPE_CLASS, i)
		-- if isActive then
			-- local id = GetSkillLineId(SKILL_TYPE_CLASS,i)
			
			-- ab.currentlyActiveSkillLines[id] = true
			
			-- if #ab.currentlyActiveSkillLines == 3 then break end
		-- end
	-- end
-- end

local function GetAvailableSkills()
	local availableSkills = {}
	for i= 1, GetNumSkillLines() do
		local _,_,isActive = GetSkillLineDynamicInfo(SKILL_TYPE_CLASS, i)
		if isActive then
			local id = GetSkillLineId(SKILL_TYPE_CLASS,i)
			
			if stack.SKILL_LINE_IDS[id] then availableSkills[stack.SKILL_LINE_IDS[id]] = true end
			
			if #availableSkills == 3 then break end
		end
	end
	return availableSkills
end

local function AreStackableAbilitiesActive()
	local isActive = false
	-- for skill, tbl in pairs(cm.StackTracker.SKILL_ATTRIBUTES) do
		-- for i = 1, #tbl.skillLineId do
			-- if ab.currentlyActiveSkillLines[tbl.skillLineId[i]] then
				-- stack.availableSkills[skill] = true
				-- break
			-- end
			-- stack.availableSkills[skill] = nil
		-- end
		-- if #stack.availableSkills == 3 then break end
	-- end
	local availableSkills = GetAvailableSkills()
	for skill in pairs(availableSkills) do
		if sv.StackTracker[skill].tracked then
			local morph = ""
			if skill == "GF" then
				morph = stack.GetActiveMorphData("GF")
			elseif skill == "FS" then
				morph = stack.GetActiveMorphData("FS")
			else
				morph = skill
			end
			for _, as in ipairs(ab.currentlyEquippedAbilities.data) do
				if skill == "Crux" and stack.ABILITIES_USING_OR_GENERATING_CRUX[as.id] then
					if stack.trackedIds["Crux"] then break end
					stack.trackedIds["Crux"] = stack.SKILL_ATTRIBUTES.Crux.id
					isActive = true
					break
				elseif stack.ALL_IDS[as.id] then
					stack.trackedIds[skill] = stack.BUFF_IDS[morph]
					isActive = true
					break
				end
			end
		end
	end
	stack.isActive = isActive
end

function ab.AbilityUpdater()	
	ab.GetSlottedAbilities(true, GetActiveHotbarCategory())
	ab.BuildListOfCurrentlyEquippedAbilities()
	
	if sv.StackTracker.inUse then
		-- GetActiveSkillLineIds()
		-- GetAvailableSkills()
		stack.trackedIds = {}
		AreStackableAbilitiesActive()
		cm.RegisterFunctions.UnregisterStackTracker()
		if stack.isActive then cm.RegisterFunctions.RegisterStackTracker() end
	end
end

local function StoreAbilitiesOnActionBar(hotbarCategory, additionalHotbarCategory)
    local actionSlots = {}  -- Create a table to store action slots
	local newAbilityList = {}
	
	local function IsAlreadyInList(id)
		for i, entry in ipairs(actionSlots) do
			if entry.id == id then return true end
		end
		return false
	end
	
	local hotbarsToStore = {}
	table.insert(hotbarsToStore, hotbarCategory)
	if additionalHotbarCategory then table.insert(hotbarsToStore, additionalHotbarCategory) end
	
	-- reset execute threshold if needed
	if sv.Resources.showExecuteReminder then
		res.executeAbilityThreshold = 0
	end

	local numAbilities = 0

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
					local ability = ab.CacheId(actionSlot.id)
					
					actionSlot.icon = ability.icon
					actionSlot.name = ability.name
					-- local sType, index = GetSpecificSkillAbilityKeysByAbilityId(actionSlot.id)
					-- actionSlot.skillLine = GetSkillLineId(sType, index)

					table.insert(actionSlots, actionSlot)  -- Add the current action slot to the table
				
					-- while we're at it, might as well get all the tracked ids for stack tracker
					if sv.StackTracker.inUse then
						if stack.ALL_IDS[actionSlot.id] and sv.StackTracker[stack.ALL_IDS[actionSlot.id]].tracked then
							stack.trackedIds[stack.ALL_IDS[actionSlot.id]] = stack.MORPH_IDS[actionSlot.id] and stack.BUFF_IDS[stack.MORPH_IDS[actionSlot.id]] or stack.BUFF_IDS[stack.ALL_IDS[actionSlot.id]]
							-- write down morph for later
							if stack.MORPH_IDS[actionSlot.id] and (stack.ALL_IDS[actionSlot.id] == "GF" or stack.ALL_IDS[actionSlot.id] == "FS") then stack.activeMorphs[stack.ALL_IDS[actionSlot.id]] = stack.MORPH_IDS[actionSlot.id] end
						elseif stacks.ABILITIES_USING_OR_GENERATING_CRUX[actionSlot.id] and sv.StackTracker.Crux.tracked then
							stack.trackedIds.Crux = stack.BUFF_IDS.Crux
						end
					end
					
					-- calculate execute threshold if needed
					if sv.Resources.showExecuteReminder and res.EXECUTE_ABILITIES[actionSlot.id] then
						res.executeAbilityThreshold = math.max(res.EXECUTE_ABILITIES[actionSlot.id], res.executeAbilityThreshold)
					end
					
					numAbilities = numAbilities +1
					-- also build the list of equipped abilities for the menu instead of iterating through the list later again
					newAbilityList[numAbilities] = cm.generateAbilityListName(actionSlot.id, actionSlot.name)
				end
			end
        end
    end
	
	if res.executeAbilityThreshold ~= 0 then ab.CalculateExecuteThreshold() end
	
	local currentlyEquipped = { data = actionSlots, list = newAbilityList}

    return currentlyEquipped
end

local function RefreshMenuLists()	
	for panel, reference in pairs(panelOptions) do
		local control = cm.findMenuPosition(panel, reference)
		if control then
			control:UpdateChoices()
			control:UpdateValue()
		end
	end
end

function ab.GetSlottedAbilities(didActiveHotbarChange, hotbarCategory)
	if not didActiveHotbarChange then return end
	
	ab.currentlyEquippedAbilities = {data = {}, list = {}}
	if stack.isActive then stack.isActive = false end
	
	if hotbarCategories[hotbarCategory] then
		if hotbarCategory == HOTBAR_CATEGORY_PRIMARY or hotbarCategory == HOTBAR_CATEGORY_BACKUP then
			ab.currentlyEquippedAbilities = StoreAbilitiesOnActionBar(HOTBAR_CATEGORY_PRIMARY, HOTBAR_CATEGORY_BACKUP)
		else
			ab.currentlyEquippedAbilities = StoreAbilitiesOnActionBar(hotbarCategory)
		end
	end
	
	RefreshMenuLists()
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