CombatMetronome = CombatMetronome or {}
local cm = CombatMetronome
cm.StackTracker =  {}
local stack = cm.StackTracker
local sv = cm.SV.StackTracker

-- function stack.GetActiveMorphData(baseSkill)
	-- local morph
	-- local _,index,_,_,_,_ = GetAbilityProgressionXPInfoFromAbilityId(stack.SKILL_ATTRIBUTES[baseSkill].baseId)
	-- morphId = GetSkillAbilityIndicesFromProgressionIndex(index)
	-- local _,morphId,_ = GetAbilityProgressionInfo(index)
	-- if baseSkill == "FS" then
		-- if morphId == 1 then morph = "VS"
		-- elseif morphId == 2 then morph = "RS"
		-- else morph = "FS"
		-- end
		-- stack.UpdateMorphData(baseSkill, morph)
	-- elseif baseSkill == "GF" then
		-- if morphId == 1 then
			-- morph = "RF"
			-- stack.SKILL_ATTRIBUTES.GF.activation = 4
		-- elseif morphId == 2 then
			-- morph = "MR"
			-- stack.SKILL_ATTRIBUTES.GF.activation = 5
		-- else
			-- morph = "GF"
			-- stack.SKILL_ATTRIBUTES.GF.activation = 5
		-- end
		-- stack.UpdateMorphData(value, morph)
	-- end
	-- return morph
-- end

function stack.GetCurrentNumStacksOnPlayer(skill)
	local idToCheck
	if skill == "GF" or "FS" then
		idToCheck = stack.BUFF_IDS[stack.activeMorphs[skill]]
	elseif skill = "CW" then
		return 0
	else
		idToCheck = stack.BUFF_IDS[skill]
	end
	if idToCheck then
		for i=1,GetNumBuffs("player") do
			local _,_,_,_,stack,_,_,_,_,_,abilityId = GetUnitBuffInfo("player", i)
			if abilityId == idToCheck then
				if skill == "FI" then
					stacks = 1
					break
				end
				stacks = stack
			break 
			end
		end
	end
	-- end
	return stacks
end

	-------------------------------
	---- Stack Tracker Updater ----
	-------------------------------

local animStart = false
local trackerShouldBeVisible = false
local sampleAnimationStarted = false
local previousStack

local function HideTimers(skill)
	local ui = StackTracker.UI[skill].indicator
	
	-- if CombatMetronome.SV.StackTracker.isUnlocked then
		-- ui.timer:SetText("2.5")
		-- ui.timerBar:SetValue(0.5)
		-- ui.timerBarTimer:SetText("2.5")
		-- return
	-- end
	
	ui.timer:SetHidden(true)
	ui.timerBar:SetHidden(true)
	ui.timerBarBackdrop:SetHidden(true)
	ui.timerBarGloss:SetHidden(true)
	ui.timerBarTimer:SetHidden(true)
end

function stack.HandleEffectChanged(_,changeType, _, _, _, beginTime, endTime, stackCount, _, _, _, _, _, _, _, aId, _)	
	if not stack.trackedIds[aId] then return end
	
	local skill = stack.trackedIds[aId]
	local attributes = stack.SKILL_ATTRIBUTES[skill]
	local sv = sv[skill]
	local needsTimer = (sv.showTimer or sv.showTimerBar)
	
	local iMax = attributes.iMax
	if skill == "FI" then 
		stackCount = 1
	elseif skill == "FS" and stackCount == 3 then
		stackCount = 0
	elseif skill == "CW" and changeType == EFFECT_RESULT_GAINED then
		stackCount = 3
	end
	-- if CombatMetronome.SV.debug.enabled then CombatMetronome.debug:Print("Found matching id, initiating stackCount change") end
	if changeType == EFFECT_RESULT_FADED then
		-- prevent stack count change when buff is recast
		if attributes.countdown and stack.timers and stack.timers[skill] and stack.timers[skill].endTime - GetGameTimeSeconds() ~= 0 then return end
		stackCount = 0
	end
	stack.ChangeStackCount(skill, stackCount)
	if needsTimer and (beginTime ~= endTime) and stackCount ~= 0 then
		if not stack.timers then stack.timers = {} end
		stack.timers[skill] = {
			["duration"] = endTime - beginTime,
			["endTime"] = endTime
		}
		stack.hasActiveTimers = true
	elseif needsTimer and stackCount == 0 then
		HideTimers(skill)
		stack.timers[skill] = nil
		if not next(stack.timers) then stack.hasActiveTimers = false end
	end
end

-- function StackTracker:HandleHotbarChangeRequested(_,aId,_,_)
	-- local morph = Util.Stacks.morphs.FS
	-- for i=2,3 do
		-- if stack.SKILL_ATTRIBUTES.FS.id[morph].ability[i] then
			-- stack:ChangeStackCount("FS", i-1)
			-- break
		-- end
	-- end
-- end

function stack.ChangeStackCount(skill, stackCount)
	if not stack.UI[skill] then
		if cm.SV.debug.enabled then cm.debug:Print("Tried to change "..skill.." stackCount without UI initialized") end
		return
	else
		stack.HideTracker(skill, false)
	end
	local attributes = stack.SKILL_ATTRIBUTES[skill]
	local activation
	if skill == "GF" or skill == "FS" then
		attributes.activation[stack.activeMorphs[skill]]
	else
		activation = attributes.activation
	end
	local sv = sv[skill]
	local oneOff = activation - 1
	local animStart = not stack.UI[skill].indicator[activation].controls.highlightAnimation:IsControlHidden()
	previousStack = stack.stacks[skill]
	stack.stacks[skill] = stackCount
	
	
	for i=1,#stack.UI[skill].indicator do 
		stack.UI[skill].indicator[i].Deactivate()
		stack.UI[skill].indicator[i].SetAnimationHidden(true)
	end
	if sv.hightlightOnFullStacks then											--Animation when stacks are full
		if stackCount >= activation and not animStart then
			for i=1,#stack.UI[skill].indicator do
				stack.UI[skill].indicator[i].Animate()
			end
			animStart = true
		elseif animStart == true and stackCount < activation then
			for i=1,#stack.UI[skill].indicator do
				stack.UI[skill].indicator[i].StopAnimation()
			end
			animStart = false
		end
	end
	for i=1,stackCount do
		stack.UI[skill].indicator[i].Activate()
		if animStart then stack.UI[skill].indicator[i].SetAnimationHidden(false) end
	end
	if sv.playSound then														--Sound cue when stacks are full
		if attributes.countdown and previousStack ~= 0 and stackCount == 0 then
			for i = 1, math.min(sv.volume, 30) do
				PlaySound(SOUNDS[sv.sound])
			end
		elseif previousStack == oneOff and stackCount == activation then
			for i = 1, math.min(sv.volume, 30) do
				PlaySound(SOUNDS[sv.sound])
			end
		end
	end
	-- when there are no stacks, timer should also be 0
	if stackCount == 0 and stack.timers and stack.timers[skill] then
		stack.timers[skill] = nil
		HideTimers(skill)
		if not next(stack.timers) then stack.hasActiveTimers = false end
	end
	if not CombatMetronome.SV.StackTracker.isUnlocked and not CombatMetronome.inCombat and CombatMetronome.SV.StackTracker.onlyInCombat and stackCount == 0 then
		stack:HideTracker(skill, true)
	end
end

local function TimerSize(skill, multiplier, size)
	local ui = StackTracker.UI[skill].indicator
	ui.timer:SetDimensions(size*1.5*multiplier, size*multiplier)
	ui.timer:SetFont(cm.createFontString(size*multiplier))
	-- ui.TimerBarAnchors()
end

function stack.UpdateTimers()
	if (not stack.timers or (stack.timers and not next(stack.timers))) then
		for _, skill in pairs(stack.trackedIds) do
			if stack.UI[skill].indicator.timer then
				HideTimers(skill)
			end
		end
		stack.hasActiveTimers = false
		return
	end
	
	local time = GetGameTimeSeconds()
	
	for skill, entry in pairs(stack.timers) do
		local timeLeft = entry.endTime-time
		-- local needsTimer = (stack.stacks[skill] ~= 0) and timeLeft > 0
		local sv = sv[skill]
		local ui = stack.UI[skill].indicator
		
		local function CalculateTimer(timeleft)
			local str
			if timeLeft >= 10 then
				str = tostring(zo_round(timeLeft))
			else
				str = string.format("%.1f", timeLeft)
			end
			return str
		end
		
		if (stack.stacks[skill] == 0) or (entry.endTime < time) then
			stack.timers[skill] = nil
			HideTimers(skill)
			-- also change stackCount to 0 if not already done
			if stack.stacks[skill] ~= 0 then
				stack.ChangeStackCount(skill, 0)
			end
			if not next(stack.timers) then
				stack.hasActiveTimers = false
				return
			end
		else
			local doReminder = (sv.remindersOnlyInCombat and cm.metaData.inCombat) or not sv.remindersOnlyInCombat
			if sv.showTimer then
				ui.timer:SetHidden(false)
				ui.timer:SetText(CalculateTimer(timeLeft))
				
				if sv.animateTimer and doReminder and timeLeft <= sv.expirationTimer then
					local multiplier = (stack.SKILL_ATTRIBUTES[skill].multiplier or 1)*(2+math.sin((timeLeft-sv.expirationTimer)*3*math.pi)/2)
					TimerSize(skill, multiplier, sv.indicatorSize)
				else
					TimerSize(skill, 1, sv.indicatorSize)
				end
			else
				ui.timer:SetHidden(true)
			end
			if sv.showTimerBar then
				ui.timerBar:SetHidden(false)
				ui.timerBarBackdrop:SetHidden(false)
				ui.timerBarGloss:SetHidden(false)
				ui.timerBar:SetValue(timeLeft/entry.duration)
				
				if not sv.showTimer then
					ui.timerBarTimer:SetHidden(false)
					ui.timerBarTimer:SetText(CalculateTimer(timeLeft))
				elseif sv.showTimer then
					ui.timerBarTimer:SetHidden(true)
				end
				
				if sv.soundReminder and doReminder and timeLeft <= sv.expirationTimer and not entry.soundPlayed then
					entry.soundPlayed = true
					for i = 1, math.min(sv.reminderVolume, 30) do
						PlaySound(sv.expirationSound)
					end
				end
			end
		end
	end
end