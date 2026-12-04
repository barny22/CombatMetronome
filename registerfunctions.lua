CombatMetronome = CombatMetronome or {}
local cm = CombatMetronome
local em = EVENT_MANAGER

cm.eventsRegistered = {}
cm.RegisterFunctions = {}

local er = cm.eventsRegistered
local rf = cm.RegisterFunctions


function rf.RegisterUpdater()
	em:RegisterForUpdate(cm.name.."Updater", 1000 / 60, function()
		if cm.SV.Progressbar.inUse then
			cm.Abilities.Update()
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