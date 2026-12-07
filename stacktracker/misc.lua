CombatMetronome = CombatMetronome or {DEFAULT_SAVED_VARS = {StackTracker = {}}, StackTracker = {}}
local cm = CombatMetronome
local stack = cm.StackTracker

stack.ALL_IDS = {}

local defaults = {
	isUnlocked = false,
	onlyInCombat = true,
	inUse = false,
}
stack.ABILITIES_USING_OR_GENERATING_CRUX = {[182977] = true, [183006] = true, [183047] = true, [183122] = true, [183165] = true, [183241] = true, [183261] = true, [183430] = true, [183537] = true, [183542] = true, [185794] = true, [185803] = true, [185805] = true, [185823] = true, [185842] = true, [185894] = true, [185901] = true, [185908] = true, [186189] = true, [186191] = true, [186193] = true, [186200] = true, [186207] = true, [186209] = true, [186211] = true, [186220] = true, [186366] = true, [186452] = true, [186477] = true, [186531] = true, [188658] = true, [188780] = true, [188787] = true, [193331] = true, [193397] = true, [193398] = true, [194873] = true, [194875] = true, [198282] = true, [198288] = true, [198292] = true, [198309] = true, [198330] = true, [198537] = true, [198564] = true, [198567] = true, [238169] = true, [238174] = true, [238191] = true, [238238] = true, [238249] = true, [238429] = true, [238447] = true, [238482] = true, [238545] = true, [247126] = true}

stack.CLASS = {
	[1] = "DK",
	[2] = "SORC",
	[3] = "NB",
	[4] = "DEN",
	[5] = "CRO",
	[6] = "PLAR",
	[117] = "ARC",
}

stack.SKILL_ATTRIBUTES = {
	Crux = {
		iMax = 3,
		activation = 3,
		duration = true,
		graphic = "/esoui/art/icons/class_buff_arcanist_crux.dds",
		highlight = {0,1,0,0.2},
		highlightAnimation = {0.8,1,0.8,0.8},
		id = 184220,
		skillLineId = {218,219,220,315,316,317},
		-- skillLineIndex = {19,20,21},
	},
	MW = {
		iMax = 3,
		activation = 3,
		duration = true,
		graphic = "/esoui/art/icons/ability_dragonknight_001_b.dds",
		highlight = {1,0,0,0.2},
		highlightAnimation = {1,0.8,0.8,0.8},
		id = { buff = 122658, ability = 20805,}, -- 122729					--34117 FlameWhip 20816, PowerLash 20824
		skillLineId = {35,297},
		-- skillLineIndex = 7,
	},
	BA = {
		iMax = 4,
		multiplier = 2,
		activation = 4,
		duration = true,
		graphic = "/esoui/art/icons/ability_sorcerer_bound_armaments.dds",
		highlight = {0,0,1,0.2},
		highlightAnimation = {0.8,0.8,1,0.8},
		id = { buff = 203447, ability = 24165,},
		skillLineId = {42,306},
		-- skillLineIndex = 2,
	},
	GF = {
		iMax = 5,
		multiplier = 2,
		activation = 5,
		icon = {
			GF = "/esoui/art/icons/ability_nightblade_005.dds",
			RF = "/esoui/art/icons/ability_nightblade_005_a.dds",
			MR = "/esoui/art/icons/ability_nightblade_005_b.dds",
		},
		graphic = "",
		highlight = {1,0,0,0.2},
		highlightAnimation = {1,0.8,0.8,0.8},
		id = {
			GF = { buff = 122585, ability = 61902,},
			MR = { buff = 122586, ability = 61919,},
			RF = { buff = 122587, ability = 61927,},
		},
		skillLineId = {38,300},
		baseId = 61902,
		-- skillLineIndex = 10,
	},
	FS = {
		iMax = 2,
		activation = 2,
		icon = {
			FS = "/esoui/art/icons/ability_necromancer_001.dds",
			RS = "/esoui/art/icons/ability_necromancer_001_b.dds",
			VS = "/esoui/art/icons/ability_necromancer_001_a.dds",
		},
		graphic = "",
		highlight = {0.3,0,1,0.2},
		highlightAnimation = {0.9,0.8,1,0.8},
		id = {
			FS = { buff = 114131, ability = {
			[1] = 114108, [2] = 123683, [3] = 123685
			}},	
			RS = { buff = 117638, ability = {
			[1] = 117637, [2] = 123718, [3] = 123719
			}},
			VS = { buff = 117625, ability = {
			[1] = 117624, [2] = 123699, [3] = 123704
			}},
		},
		skillLineId = {131,312},
		baseId = 114108,
		-- skillLineIndex = 16,
	},
	FI = {
		iMax = 1,
		activation = 1,
		graphic = "/esoui/art/icons/ability_warden_014_a.dds",
		highlight = {0,1,0,0.2},
		highlightAnimation = {0.8,1,0.8,0.8},
		id = { buff = 91416, ability = 86027,},
		skillLineId = {127,309},
		-- skillLineIndex = 13,
	},
	CW = {
		iMax = 3,
		activation = 1,
		duration = true,
		graphic = "/esoui/art/icons/ability_sorcerer_crystalweapon.dds",
		highlight = {0,0,1,0.2},
		highlightAnimation = {0.8,0.8,1,0.8},
		id = { buff = 46331, ability = 46331,},
		countdown = true,
		skillLineId = {41},
	},	
}

-- stack.CRUX_SKILL_LINE_IDS = {}
-- do
	-- for _, skillLineId in ipairs(stack.SKILL_ATTRIBUTES.Crux.skillLineId) do
		-- CombatMetronome.StackTracker.CRUX_SKILL_LINE_IDS[skillLineId] = true
	-- end
-- end

stack.MORPH_IDS = {}
stack.BUFF_IDS = {}

do
	for skill, entry in pairs(stack.SKILL_ATTRIBUTES) do
		if skill ~= "Crux" then
			if entry.id.ability then
				stack.ALL_IDS[entry.id.ability] = skill
				stack.BUFF_IDS[skill] = entry.id.buff
			else
				for morph, ids in pairs(entry.id) do
					if type(ids.ability) == "table" then
						for i in ipairs(ids.ability) do
							stack.ALL_IDS[ids.ability[i]] = skill
							stack.MORPH_IDS[ids.ability[i]] = morp
						end
					else
						stack.ALL_IDS[ids.ability] = skill
						stack.MORPH_IDS[ids.ability] = morph
					end
					stack.BUFF_IDS[morph] = ids.buff
				end
			end
		end
		-- create default SV entries
		CombatMetronome.DEFAULT_SAVED_VARS.StackTracker[skill] = {
			tracked = false,
			hideInPVP = false,
			alpha = 1,
			indicatorSize = 30,
			playSound = false,
			volume = 2,
			sound = "ABILITY_COMPANION_ULTIMATE_READY",
			hightlightOnFullStacks = true,
		}
		if entry.duration then
			CombatMetronome.DEFAULT_SAVED_VARS.StackTracker[skill].showTimer = true
			CombatMetronome.DEFAULT_SAVED_VARS.StackTracker[skill].showTimerBar = true
			CombatMetronome.DEFAULT_SAVED_VARS.StackTracker[skill].timerBarOrientation = "LEFT"
			CombatMetronome.DEFAULT_SAVED_VARS.StackTracker[skill].animateTimer = false
			CombatMetronome.DEFAULT_SAVED_VARS.StackTracker[skill].soundReminder = false
			CombatMetronome.DEFAULT_SAVED_VARS.StackTracker[skill].expirationSound = "Dialog_Decline"
			CombatMetronome.DEFAULT_SAVED_VARS.StackTracker[skill].reminderVolume = 2
			CombatMetronome.DEFAULT_SAVED_VARS.StackTracker[skill].expirationTimer = 500
			CombatMetronome.DEFAULT_SAVED_VARS.StackTracker[skill].remindersOnlyInCombat = true
		end
	end
	
	for skill, _ in pairs(CombatMetronome.StackTracker.SKILL_ATTRIBUTES) do
		local skillOptions = {}
		skillOptions[skill] = {
			tracked = false,
			xOffset = 0,
			yOffset = 0,
			indicatorSize = 25,
			hideInPVP = false,
			playSound = false,
			sound = "Ability_Companion_Ultimate_Ready",
			hightlightOnFullStacks = false,
			volume = 1,
			alpha = 1,
		}
		if CombatMetronome.StackTracker.SKILL_ATTRIBUTES[skill].duration then
			skillOptions[skill].showTimerBar = false
			skillOptions[skill].timerBarOrientation = "LEFT"
			skillOptions[skill].showTimer = false
			skillOptions[skill].animateTimer = false
			skillOptions[skill].soundReminder = false
			skillOptions[skill].reminderVolume = 100
			skillOptions[skill].expirationSound = "GroupElection_Requested"
			skillOptions[skill].expirationTimer = 1.5
			skillOptions[skill].remindersOnlyInCombat = false
		end
		CombatMetronome.DEFAULT_SAVED_VARS.StackTracker[skill] = skillOptions[skill]
	end
	
	for var, entry in pairs(defaults) do
		cm.DEFAULT_SAVED_VARS.StackTracker[var] = entry
	end
end