local beta = true

CombatMetronome = CombatMetronome or {}
local cm = CombatMetronome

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

local function BuildUIs()
end

local function Register()
	EVENT_MANAGER:RegisterForUpdate(cm.name.."Updater", 1000 / 60, function()
	
    end)
	
	EVENT_MANAGER:RegisterForEvent(cm.name.."SlotUsed", EVENT_ACTION_SLOT_ABILITY_USED, function(_, slot)
        -- if slot >2 and slot < 9 then self:HandleSlotUsed(_, slot) end
    end)
	
	EVENT_MANAGER:RegisterForEvent(cm.name.."PlayerDead", EVENT_PLAYER_DEAD, function()
        -- self:CancelCurrentEvent("Player dead")
        -- self:CancelEvent("Player dead")
    end)
	
	EVENT_MANAGER:RegisterForEvent(cm.name.."IncomingCombatEvent", EVENT_COMBAT_EVENT, function(...)
        -- self:HandleIncomingCombatEvent(...) 
    end)
	EVENT_MANAGER:AddFilterForEvent(cm.name.."IncomingCombatEvent", EVENT_COMBAT_EVENT, REGISTER_FILTER_TARGET_COMBAT_UNIT_TYPE, COMBAT_UNIT_TYPE_PLAYER)
	
	EVENT_MANAGER:RegisterForEvent(cm.name.."OutgoingCombatEvent", EVENT_COMBAT_EVENT, function(...)
        -- self:HandleOutgoingCombatEvent(...) 
    end)
    EVENT_MANAGER:AddFilterForEvent(cm.name.."OutgoingCombatEvent", EVENT_COMBAT_EVENT, REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE, COMBAT_UNIT_TYPE_PLAYER)
	
	EVENT_MANAGER:RegisterForEvent(cm.name.."MountedState", EVENT_MOUNTED_STATE_CHANGED, function(_, mounted)
        -- self.mountedState = mounted
        -- if not mounted then self.lastMounted = GetFrameTimeMilliseconds() end
    end)
	
	EVENT_MANAGER:RegisterForEvent(cm.name.."CooldownsUpdated", EVENT_ACTION_UPDATE_COOLDOWNS, function()
        -- self:HandleCooldownsUpdated()
    end)
	
	EVENT_MANAGER:RegisterForEvent(cm.name.."BarSwap", EVENT_ACTION_SLOTS_ACTIVE_HOTBAR_UPDATED, function(...)
        -- self:HandleBarSwap(...)
    end)
	
	EVENT_MANAGER:RegisterForEvent(cm.name.."CombatStateChange", EVENT_PLAYER_COMBAT_STATE, function(_, inCombat)
		-- Ability.Tracker:ResetDebugCount(inCombat)
    end)
	
	EVENT_MANAGER:RegisterForEvent(cm.name.."WeaponLockChange", EVENT_WEAPON_PAIR_LOCK_CHANGED, function(_, locked)
		-- Ability.Tracker:HandleWeaponLockChange(locked)
    end)
	
	EVENT_MANAGER:RegisterForEvent(cm.name.."UpdateScribedSkills", EVENT_END_CRAFTING_STATION_INTERACT, function(_, craftType, _)
        if craftType == CRAFTING_TYPE_SCRIBING then cm.Abilities.updateScribedSkills() end
    end)
end

local function Init()
	
	
	BuildUIs()
	Register()
end

local function OnAddOnLoaded(_,name)
	if name ~= cm.name then return end
	
	EVENT_MANAGER:UnregisterForEvent(cm.name.."load", EVENT_ADD_ON_LOADED)

	Init()
end

EVENT_MANAGER:RegisterForEvent(cm.name.."load",	EVENT_ADD_ON_LOADED, OnAddOnLoaded)