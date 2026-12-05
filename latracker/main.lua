CombatMetronome = CombatMetronome or {LATracker = {}, SV = {LATracker = {}}}
local cm = CombatMetronome
local lat = cm.LATracker
local sv = cm.SV.LATracker

local NumLA = 0
local TimeOfLastLA = 0
local TimeBetweenLA = 0
local LightAttacksPerSecond = 0

function lat.TrackLightAttacks(res, slotType)
	if (aSlotType == ACTION_SLOT_TYPE_LIGHT_ATTACK or aSlotType == ACTION_SLOT_TYPE_WEAPON_ATTACK) and (res == ACTION_RESULT_EFFECT_GAINED or res == ACTION_RESULT_CRITICAL_DAMAGE or res == ACTION_RESULT_DAMAGE) and time ~= self.lastLightAttack then
		if tType == COMBAT_UNIT_TYPE_PLAYER and sv.hideInPVP and cm.metadata.inPVPZone then return end
        Ability.Tracker:CallbackLightAttackUsed(time)
        self.lastLightAttack = time
	end
end

function lat:HandleLightAttacks(time)
	if sv.hideInPVP and cm.metadata.inPVPZone then
		return
	else
		lat:NumberOfLightAttacks(time)
		lat:TimeBetweenLightAttacks(time)
		lat:CalculateLightAttacksPerSecond(time)
		lat:DisplayText()
	end
end

function lat:NumberOfLightAttacks(time)
	if not self.combatStart then self.combatStart = time end
	
	NumLA = NumLA + 1
end

function lat:TimeBetweenLightAttacks(time)
	if TimeOfLastLA ~= 0 then
		TimeBetweenLA = time - TimeOfLastLA
	else
		TimeBetweenLA = 0
	end
	TimeOfLastLA = time
end

function lat:CalculateLightAttacksPerSecond(time)
	if NumLA ~= 0 and self.combatStart then
		if self.combatStart ~= time then
			LightAttacksPerSecond = (NumLA * 1000) / (time - self.combatStart)
		end
	end
end

function lat:DisplayText()
	if sv.choice == GetString(CM_LA_choice_nothing) then
		lat.label:SetHidden(true)
	elseif self.combatStart or sv.isUnlocked or sv.timeTilHiding == 0 then
		lat.label:SetHidden(false)
		if sv.choice == GetString(CM_LA_choice_timeBetweenLA) then
			lat.label:SetText(TimeBetweenLA.." ms")
		elseif sv.choice == "la/s" then
			if NumLA ~= 0 and LightAttacksPerSecond == 0 then
				lat.label:SetText("∞ la/s")
			else
				lat.label:SetText(string.format("%.2f", LightAttacksPerSecond).." la/s")
			end
		end
	elseif sv.timeTilHiding > 0 then
		zo_callLater(function()
			if sv.timeTilHiding > 0 and cm.inCombat == false then
				lat.label:SetHidden(true)
			end
		end,
		sv.timeTilHiding*1000)
	end
end	

function lat:StartLATracker()
	if not self.combatStart then
		self.combatStart = GetGameTimeMilliseconds()
	end
	self:DisplayText()
end

function lat:ResetLATracker()
	lat:CalculateLightAttacksPerSecond(GetGameTimeMilliseconds())
	lat:DisplayText()
	if sv.showLALogAfterFight then
		cm.debug:Print(GetString(CM_LA_record_combatEnd))
		cm.debug:Print(zo_strformat(GetString(CM_LA_record_combatDuration), (GetGameTimeMilliseconds()-self.combatStart)/1000))
		cm.debug:Print(zo_strformat(GetString(CM_LA_record_numLA), NumLA))
		cm.debug:Print(zo_strformat(GetString(CM_LA_record_las), string.format("%.2f", LightAttacksPerSecond)))
	end
	if NumLA ~= 0 then NumLA = 0 end
	if TimeOfLastLA ~= 0 then TimeOfLastLA = 0 end
	if TimeBetweenLA ~= 0 then TimeBetweenLA = 0 end
	if LightAttacksPerSecond ~= 0 then LightAttacksPerSecond = 0 end
	self.combatStart = nil
	if sv.timeTilHiding > 0 then
		zo_callLater(function()
			if sv.timeTilHiding > 0 and CM.inCombat == false then
				lat.label:SetHidden(true)
			end
		end,
		sv.timeTilHiding*1000)
	end
end

function lat:ManageLATracker(inCombat)
	if not inCombat and lat.combatStart then lat:ResetLATracker() end
	if inCombat and not lat.combatStart then lat:StartLATracker() end
end