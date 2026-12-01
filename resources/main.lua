CombatMetronome = CombatMetronome or {Resources = {}, SV = {Resources = {}}}
local cm = CombatMetronome
local res = cm.Resources
local sv = cm.SV.Resources

local coralThreshold, mkThreshold, bahseiThreshold = 50, 50, 50

local function mixColors(base, highlight, f)
	local mix = { }
	for i = 1, 4 do
		mix[i] = (highlight[i] - base[i]) * f + base[i]
	end

	return mix
end

local function formatNumberCompact(value)
	if value > 100000 then
		return string.format("%.1fM", value / 1000000)
	elseif value > 100 then
		return string.format("%.1fk", value / 1000)
	else
		return string.format("%i", value)
	end
end

function res:UpdateLabels()
    
    ------------------------
	---- Sample Section ----
	------------------------

   -- if self.showSample then
        -- if sv.showUltimate then
            -- self.ultLabel:SetText("171")
            -- self.ultLabel:SetHidden(false)
        -- else
            -- self.ultLabel:SetHidden(true)
        -- end
        -- if sv.showStamina then
            -- self.stamLabel:SetText("62%")
            -- self.stamLabel:SetHidden(false)
        -- else
            -- self.stamLabel:SetHidden(true)
        -- end
        -- if sv.showMagicka then
            -- self.magLabel:SetText("75%")
            -- self.magLabel:SetHidden(false)
        -- else
            -- self.magLabel:SetHidden(true)
        -- end
        -- if sv.showHealth then
            -- self.hpLabel:SetText("51%")
            -- self.hpLabel:SetHidden(false)
        -- else
            -- self.hpLabel:SetHidden(true)
        -- end
        -- if not sv.unlockExecuteReminder then
            -- self.executeLabel:SetHidden(false)
        -- else
            -- self.executeLabel:SetHidden(true)
        -- end
        
	-------------------------
	---- Actual Updating ----
	-------------------------
    
    -- else
        local time = GetFrameTimeMilliseconds()
        
        local showResources = (IsUnitJusticeGuard("reticleover") and sv.showResourcesForGuard)
                              or cm.inCombat
                              or sv.showResources
                              or sv.isUnlocked

        if showResources and sv.showUltimate then        
            local ult = GetUnitPower("player", POWERTYPE_ULTIMATE)
            self.ultLabel:SetText(ult)
            self.ultLabel:SetHidden(false)
        else
            self.ultLabel:SetHidden(true)
        end
        
        local coral = sv.coralBahsei and self.coralActive
        local mk = sv.coralBahsei and self.mkActive
        local bahsei = sv.coralBahsei and self.bahseiActive

        if showResources and (sv.showStamina or coral or mk) then
            local stam, _, maxStam = GetUnitPower("player", POWERTYPE_STAMINA)
            local percentage = 100 * stam / maxStam
            local threshold = sv.highlightStam and sv.stamHighlightThreshold or math.max(coral and coralThreshold or 0, mk and mkThreshold or 0)
            
            if threshold ~= 0 and percentage < threshold then

                local PERIOD = 1000

                local mix = (1 + math.sin(time * math.pi * 2 / PERIOD)) / 2
                local color = mixColors(sv.stamColor, sv.stamHighligtColor, mix)

                self.stamLabel:SetColor(unpack(color))
            else
                self.stamLabel:SetColor(unpack(sv.stamColor))
            end
            
            self.stamLabel:SetText(stam == maxStam and "100%" or string.format("%i%%", percentage))
            self.stamLabel:SetHidden(false)
        else
            self.stamLabel:SetHidden(true)
        end
        
        if showResources and (sv.showMagicka or bahsei) then
            local mag, _, maxMag = GetUnitPower("player", POWERTYPE_MAGICKA)
            local percentage = 100 * mag / maxMag
            local threshold = sv.highlightMag and sv.magHighlightThreshold or math.max(bahsei and bahseiThreshold or 0)
            
            if threshold ~= 0 and percentage < threshold then

                local PERIOD = 1000

                local mix = (1 + math.sin(time * math.pi * 2 / PERIOD)) / 2
                local color = mixColors(sv.magColor, sv.magHighligtColor, mix)

                self.magLabel:SetColor(unpack(color))
            else
                self.magLabel:SetColor(unpack(sv.magColor))
            end
            
            self.magLabel:SetText(mag == maxMag and "100%" or string.format("%i%%", percentage))
            self.magLabel:SetHidden(false)
        else
            self.magLabel:SetHidden(true)
        end

        local hp, _, maxHp = GetUnitPower("reticleover", POWERTYPE_HEALTH)
        if showResources and sv.showHealth and hp > 0 then
            local showAbsolute = not self.inCombat or hp == maxHp

            if 100 * (hp / maxHp) < sv.hpHighlightThreshold then
                self.hpLabel:SetFont(cm.getFontString(3*sv.healthSize/2))

                local PERIOD = 1000

                local mix = (1 + math.sin(time * math.pi * 2 / PERIOD)) / 2
                local color = mixColors(sv.healthColor, sv.healthHighligtColor, mix)

                self.hpLabel:SetColor(unpack(color))

            else
                self.hpLabel:SetColor(unpack(sv.healthColor))
                self.hpLabel:SetFont(cm.getFontString(sv.healthSize))
            end

            self.hpLabel:SetText(showAbsolute)
                and formatNumberCompact(hp)
                or  string.format("%i%%", 100 * hp / maxHp)
            )
            self.hpLabel:SetHidden(false)
        else
            self.hpLabel:SetHidden(true)
        end
        if sv.showExecuteReminder and not sv.unlockExecuteReminder and self.executeThreshold then
			-- client returns '12' for target dummies in homes. torchbug gives UNIT_TYPE_CLIENT_CHARACTER as a possible constant value
            local reticleOvers = not IsUnitDead("reticleover") and IsUnitAttackable("reticleover") and ((GetCurrentZoneHouseId() ~= 0 and GetUnitType("reticleover") == UNIT_TYPE_CLIENT_CHARACTER) or GetUnitDifficulty("reticleover") >= sv.executeDifficulty)
            if reticleOvers and showResources and hp~=1 and 100 * (hp / maxHp) <= self.executeThreshold and self.executeThreshold ~= 0 then
                self.executeLabel:SetHidden(false)
            else
                self.executeLabel:SetHidden(true)
            end
        end
    -- end
end