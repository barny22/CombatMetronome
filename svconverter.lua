CombatMetronome = CombatMetronome or {}
local cm = CombatMetronome

function cm.CheckSavedVariables()
	local acc = GetDisplayName()
	if CombatMetronomeSavedVars and
		CombatMetronomeSavedVars.Default[acc] and
		CombatMetronomeSavedVars.Default[acc][GetCurrentCharacterId()] and
		CombatMetronomeSavedVars.Default[acc][GetCurrentCharacterId()].version == 1 or CombatMetronomeSavedVars.Default[acc][GetCurrentCharacterId()].version == 2 then
		for charId, sv in pairs(CombatMetronomeSavedVars.Default[acc]) do
			if sv.version == 1 then
				CombatMetronomeSavedVars.Default[acc][charId] = {}
				CombatMetronomeSavedVars.Default[acc][charId] = cm.ConvertSavedVariablesToVersion2(sv)
			elseif sv.version == 2 and sv.Progressbar.labelFont then
				sv.version = 3
				
				cm.debug:Print(zo_strformat(GetString(CM_dbg_migrating_sv), sv.version))
				
				sv.labelFont = sv.Progressbar.labelFont
				sv.fontStyle = sv.Progressbar.fontStyle
				sv.Progressbar.labelFont = nil
				sv.Progressbar.fontStyle = nil
				local inUse = false
				if sv.Progressbar.hide then
					sv.Progressbar.inUse = false
				else
					sv.Progressbar.inUse = true
					inUse = true
				end
				sv.Progressbar.hide = nil
				if sv.Resources.coralBahsei or sv.Resources.showUltimate or sv.Resources.showStamina or sv.Resources.showMagicka or sv.Resources.showHealth or sv.Resources.showExecuteReminder then
					sv.Resources.inUse = true
					inUse = true
				end
				if sv.LATracker.choice ~= GetString(CM_LA_choice_nothing) then
					sv.LATracker.inUse = true
					inUse = true
				end
				for _, skillData in pairs(sv.StackTracker) do
					if type(skillData) == "table" and skillData.tracked then
						sv.StackTracker.inUse = true
						inUse = true
						break
					end
				end
				sv.inUse = inUse
			end
		end
	end
end

function cm.ConvertSavedVariablesToVersion2(oldSV)	
	local configCache = oldSV
	cm.SV = {}
	local sv = cm.SV
	sv.version = 2
	
	cm.debug:Print(zo_strformat(GetString(CM_dbg_migrating_sv), sv.version))
	
	sv.global = configCache.global
	
	sv.Progressbar = { }
	sv.Progressbar.hide = configCache.hideProgressbar
	sv.Progressbar.hideInPVP = configCache.hideCMInPVP
	sv.Progressbar.xOffset = configCache.xOffset
	sv.Progressbar.yOffset = configCache.yOffset
	sv.Progressbar.width = configCache.width
	sv.Progressbar.height = configCache.height
	sv.Progressbar.dontHide = configCache.dontHide
	sv.Progressbar.dontShowPing = configCache.dontShowPing
	sv.Progressbar.lastBackgroundColor = configCache.lastBackgroundColor
	sv.Progressbar.backgroundColor = configCache.backgroundColor
	sv.Progressbar.progressColor = configCache.progressColor
	sv.Progressbar.pingColor = configCache.pingColor
	sv.Progressbar.channelColor = configCache.channelColor
	sv.Progressbar.colorCache = configCache.colorCache
	sv.Progressbar.changeOnChanneled = configCache.changeOnChanneled
	sv.Progressbar.gcdAdjust = configCache.gcdAdjust
	sv.Progressbar.barAlign = configCache.barAlign
	sv.Progressbar.labelFont = configCache.labelFont
	sv.Progressbar.fontStyle = configCache.fontStyle
	sv.Progressbar.trackGCD = configCache.trackGCD
	sv.Progressbar.displayPingOnHeavy = configCache.displayPingOnHeavy
	sv.Progressbar.spellSize = configCache.spellSize
	sv.Progressbar.globalHeavyAdjust = configCache.globalHeavyAdjust
	sv.Progressbar.globalAbilityAdjust = configCache.globalAbilityAdjust
	sv.Progressbar.abilityAdjusts = configCache.abilityAdjusts
	sv.Progressbar.showSpell = configCache.showSpell
	sv.Progressbar.showTimeRemaining = configCache.showTimeRemaining
	sv.Progressbar.soundTickEnabled = configCache.soundTickEnabled
	sv.Progressbar.tickVolume = configCache.tickVolume
	sv.Progressbar.soundTickEffect = configCache.soundTickEffect
	sv.Progressbar.soundTickOffset = configCache.soundTickOffset
	sv.Progressbar.soundTockEnabled = configCache.soundTockEnabled
	sv.Progressbar.soundTockEffect = configCache.soundTockEffect
	sv.Progressbar.soundTockOffset = configCache.soundTockOffset
	sv.Progressbar.stopHATracking = configCache.stopHATracking
	sv.Progressbar.makeItFancy = configCache.makeItFancy
	sv.Progressbar.maxLatency = configCache.maxLatency
	sv.Progressbar.trackCollectibles = configCache.trackCollectibles
	sv.Progressbar.trackMounting = configCache.trackMounting
	sv.Progressbar.showMountNick = configCache.showMountNick
	sv.Progressbar.trackItems = configCache.trackItems
	sv.Progressbar.trackRolldodge = configCache.trackRolldodge
	sv.Progressbar.trackKillingActions = configCache.trackKillingActions
	sv.Progressbar.trackBreakingFree = configCache.trackBreakingFree
	sv.Progressbar.showPingOnGCD = true
	
	sv.Resources = { }
	sv.Resources.anchorResourcesToProgressbar = configCache.anchorResourcesToProgressbar
	sv.Resources.hideInPVP = configCache.hideResourcesInPVP
	sv.Resources.xOffset = configCache.labelFrameXOffset
	sv.Resources.yOffset = configCache.labelFrameYOffset
	sv.Resources.width = configCache.labelFrameWidth
	sv.Resources.height = configCache.labelFrameHeight
	sv.Resources.showResources = configCache.showResources
	sv.Resources.showUltimate = configCache.showUltimate
	sv.Resources.showStamina = configCache.showStamina
	sv.Resources.showMagicka = configCache.showMagicka
	sv.Resources.showHealth = configCache.showHealth
	sv.Resources.ultColor = configCache.ultColor
	sv.Resources.magColor = configCache.magColor
	sv.Resources.stamColor = configCache.stamColor
	sv.Resources.healthColor = configCache.healthColor
	sv.Resources.healthHighligtColor = configCache.healthHighligtColor
	sv.Resources.stamSize = configCache.stamSize
	sv.Resources.magSize = configCache.magSize
	sv.Resources.ultSize = configCache.ultSize
	sv.Resources.healthSize = configCache.healthSize
	sv.Resources.showResourcesForGuard = configCache.showResourcesForGuard
	sv.Resources.hpHighlightThreshold = configCache.hpHighlightThreshold
	sv.Resources.reticleHp = configCache.reticleHp
	
	sv.StackTracker = { }
	sv.StackTracker.isUnlocked = configCache.trackerIsUnlocked
	sv.StackTracker.hideInPVP = configCache.hideTrackerInPVP
	sv.StackTracker.trackMW = configCache.trackMW
	sv.StackTracker.trackBA = configCache.trackBA
	sv.StackTracker.trackGF = configCache.trackGF
	sv.StackTracker.trackCrux = configCache.trackCrux
	sv.StackTracker.trackFS = configCache.trackFS
	sv.StackTracker.indicatorSize = configCache.indicatorSize
	sv.StackTracker.xOffset = configCache.trackerX
	sv.StackTracker.yOffset = configCache.trackerY
	sv.StackTracker.hideTracker = configCache.hideTracker
	sv.StackTracker.playSound = configCache.trackerPlaySound
	sv.StackTracker.volume = configCache.trackerVolume
	sv.StackTracker.hightlightOnFullStacks = configCache.hightlightOnFullStacks
	sv.StackTracker.sound = configCache.trackerSound
	
	sv.LATracker = { }
	sv.LATracker.xOffset = configCache.LATrackerXOffset
	sv.LATracker.yOffset = configCache.LATrackerYOffset
	sv.LATracker.width = configCache.LATrackerWidth
	sv.LATracker.height = configCache.LATrackerHeight
	sv.LATracker.choice = configCache.laTrackerChoice
	sv.LATracker.timeTilHiding = configCache.timeTilHidingLATracker
	sv.LATracker.isUnlocked = configCache.laTrackerIsUnlocked
	sv.LATracker.hideInPVP	= configCache.hideLATrackerInPVP
	
	sv.debug = { }
	sv.debug.enabled = false
	sv.debug.triggers = false
	sv.debug.currentEvent = false
	sv.debug.triggerTimer = 170
	
	return sv
end
