local LAM = LibAddonMenu2

CombatMetronome = CombatMetronome or {DEFAULT_SAVED_VARS = {}, Progressbar = {}, Resources = {}, SV = {Progressbar = {}, Resources = {}}}
local cm = CombatMetronome
local sv = CombatMetronome.SV

local labelFonts = {
	"MEDIUM_FONT",
	"BOLD_FONT",
	"CHAT_FONT",
	"GAMEPAD_LIGHT_FONT" ,
	"GAMEPAD_MEDIUM_FONT",
	"GAMEPAD_BOLD_FONT",
	"ANTIQUE_FONT",
	"HANDWRITTEN_FONT",
	"STONE_TABLET_FONT",
}

local fontStyles = {
	"soft-shadow-thin",
	"soft-shadow-thick",
	"outline",
}

local metadata = {
	type = "panel",
	name = GetString(CM_menu_general),
	displayName = GetString(CM_menu_general_display),
	author = cm.author..", Darianopolis",
	version = cm.versionString,
	website = cm.websiteString,
	feedback = cm.feedback,
	donation = cm.donations,
	slashCommand = "/cm",
	registerForRefresh = true,
	registerForDefaults = true,
},

local options = {
	{
		type = "header",
		name = GetString(CM_menu_general_settings)
	},
	{
		type = "checkbox",
		name = "Account Wide",
		tooltip = "Check for account wide addon settings",
		getFunc = function() return sv.global end,
		setFunc = function(value) 
			if sv.global == value then return end

			if value then
				sv.global = true
				sv = ZO_SavedVars:NewAccountWide(
					"CombatMetronomeSavedVars", 2, nil, cm.DEFAULT_SAVED_VARS
				)
				if not sv.migrated then
					self:CheckSavedVariables()
					if sv.debug.enabled then CombatMetronome.debug:Print("Migrating saved variables") end
				end
				sv.global = true
			else
				sv = ZO_SavedVars:NewCharacterIdSettings(
					"CombatMetronomeSavedVars", 2, nil, cm.DEFAULT_SAVED_VARS
				)
				if not sv.migrated then
					self:CheckSavedVariables()
					if sv.debug.enabled then CombatMetronome.debug:Print("Migrating saved variables") end
				end
				sv.global = false
			end

			sv.global = value
			self:UpdateAdjustChoices()
			self:BuildUI()
		end,
	},
	{	
		type = "checkbox",
		name = "Automatic SV cleanup",
		getFunc = function() return sv.automaticSVCleanup.enabled end,
		setFunc = function(value)
			sv.automaticSVCleanup.enabled = value
			if value then
				CombatMetronome:AutomaticSVCleanup()
			end
		end
	},
	{
		type = "header",
		name = "Font settings",
	}
	{
		type = "dropdown",
		name = "Label font",
		tooltip = "Font that is used for labels",
		choices = labelFonts,
		width = "half",
		getFunc = function() return sv.labelFont end,
		setFunc = function(value)
			sv.Progressbar.labelFont = value
			self.Progressbar.UI.Fonts()
			LATrackerSettings.LabelSettings()
			self.Resources.executeLabel:SetFont(cm.getFontString(sv.Resources.executeHeight))
			-- self:BuildUI()
		end,
	},
	{
		type = "dropdown",
		name = "Font Style",
		tooltip = "Font style that is used for labels",
		choices = fontStyles,
		width = "half",
		getFunc = function() return sv.Progressbar.fontStyle end,
		setFunc = function(value)
			sv.Progressbar.fontStyle = value
			self.Progressbar.UI.Fonts()
			LATrackerSettings.LabelSettings()
			self.Resources.executeLabel:SetFont(cm.getFontString(sv.Resources.executeHeight))
			-- self:BuildUI()
		end,
	},
	---------------
	---- DEBUG ----
	---------------
	{	type = "divider"},
	{	
		type = "checkbox",
		name = "Enable debugging",
		disabled = function() if CombatMetronome.debug then return false else return true end end,
		getFunc = function() return sv.debug.enabled end,
		setFunc = function(value)
			sv.debug.enabled = value
			-- CombatMetronome.debug:SetEnabled(value)
			if not value then
				CombatMetronome:SetAllDebugFalse()
			end
			-- self.log = value
		end
	},
	{
		type = "checkbox",
		name = "Print timestamps",
		tooltip = "Include timestamps in debug messages",
		disabled = function() return not sv.debug.enabled end,
		getFunc = function() return sv.debug.printTimestamps end,
		setFunc = function(value) sv.debug.printTimestamps = value end,
	},
	{	
		type = "submenu",
		name = "Debug Options",
		disabled = function() return not sv.debug.enabled end,
		controls = {
			{
				type = "header",
				name = "Ability.lua",
			},
			{	type = "checkbox",
				name = "Debug ability.lua triggers",
				getFunc = function() return sv.debug.triggers end,
				setFunc = function(value)
					sv.debug.triggers = value
					-- self.log = value
				end,
				width = "half",
			},
			{
				type = "slider",
				name = "Ability trigger timer",
				tooltip = "The goal is to set it as low as possible and still have all the spells triggered",
				min = 50,
				max = 400,
				step = 10,
				decimals = 0,
				width = "half",
				disabled = function() return not sv.debug.triggers end,
				getFunc = function() return sv.debug.triggerTimer end,
				setFunc = function(value)
					sv.debug.triggerTimer = value
				end,
			},
			{	type = "checkbox",
				name = "Debug ability.lua currentEvent",
				getFunc = function() return sv.debug.currentEvent end,
				setFunc = function(value)
					sv.debug.currentEvent = value
					-- self.log = value
				end,
				width = "half",
			},
			{	type = "checkbox",
				name = "Debug ability.lua queuedEvent",
				getFunc = function() return sv.debug.eventCancel end,
				setFunc = function(value)
					sv.debug.eventCancel = value
					-- self.log = value
				end,
				width = "half",
			},
			{	type = "checkbox",
				name = "Debug ability.lua AbilityUsed()",
				getFunc = function() return sv.debug.abilityUsed end,
				setFunc = function(value)
					sv.debug.abilityUsed = value
					-- self.log = value
				end,
				width = "half",
			},
			-- {
				-- type = "editbox",
				-- name = "Add ability ID to debug whitelist",
				-- func = function() end,
			-- },
			{
				type = "dropdown",
				name = "Add ability ID to debug whitelist",
				choices = self.currentlyEquippedAbilities.list,
				getFunc = function() end,
				setFunc = function(selectedSkill)
					local skillData = self:GetEquippedSkillData(selectedSkill)
					if not sv.debug.abilityWhitelist.ids[skillData.id] then
						table.insert(sv.debug.abilityWhitelist.list, selectedSkill)
						sv.debug.abilityWhitelist.ids[skillData.id] = true
						UpdateDebugListChoices()
					end
				end,
			},
			{
				type = "dropdown",
				name = "Delete from ability whitelist",
				choices = sv.debug.abilityWhitelist.list or {},
				getFunc = function() end,
				setFunc = function(selectedSkill)
					for i, name in ipairs(sv.debug.abilityWhitelist.list) do
						if name == selectedSkill then
							local skillData = self:GetEquippedSkillData(selectedSkill)
							if not skillData then
								for id in pairs(sv.debug.abilityWhitelist.ids) do
									local aName = Util.Text.CropZOSString(GetAbilityName(id), "ability")
									if string.find(name, aName) then
										sv.debug.abilityWhitelist.ids[id] = nil
										break
									end
								end
							else
								sv.debug.abilityWhitelist.ids[skillData.id] = nil
							end
							table.remove(sv.debug.abilityWhitelist.list, i)
							UpdateDebugListChoices()
							break
						end
					end
				end,
			},
			{
				type = "header",
				name = "Sound",
			},
			{	type = "checkbox",
				name = "'Tick' & 'Tock' triggers",
				getFunc = function() return sv.debug.tickTock end,
				setFunc = function(value)
					sv.debug.tickTock = value
					-- self.log = value
				end,
				width = "half",
			},
		},
	},
	-- {
		-- type = "header",
		-- name = "AddOn dependency versions:"
	-- },
	
	-- {
		-- type = "editbox",
		-- name = "AddOn dependency versions:",
		-- isMultiline = true,
		-- getFunc = function() return self.menu.ADDON_DEPENDENCY_VERSIONS end,
		-- setFunc = function() end,
	-- },
	---------------------------
	---- Get Ability Infos ----
	---------------------------
	-- {
		-- type = "slider",
		-- name = "Ability Slot",
		-- min = 1,
		-- max = 6,
		-- step = 1,
		-- default = slotInQuestion,
		-- getFunc = function() return slotInQuestion end,
		-- setFunc = function(value)
			-- slotInQuestion = value
			-- return slotInQuestion
		-- end
	-- },
	-- {
		-- type = "editbox",
		-- name = "Ability ID",
		-- isMultiline = false,
		-- disabled = true,
		-- getFunc = function()
			-- return self.actionSlotCache[slotInQuestion].id
		-- end,
		-- setFunc = function() end,
	-- },
	-- {
		-- type = "editbox",
		-- name = "Ability Name",
		-- isMultiline = false,
		-- disabled = true,
		-- getFunc = function()
			-- return self.actionSlotCache[slotInQuestion].name
		-- end,
		-- setFunc = function() end,
	-- },
	-- {
		-- type = "editbox",
		-- name = "Ability Icon",
		-- isMultiline = false,
		-- width = "half",
		-- disabled = true,
		-- getFunc = function() 
			-- return self.actionSlotCache[self.slotInQuestion].icon
		-- end,
		-- setFunc = function() end,
	-- },
	-- {
		-- type = "editbox",
		-- name = "Ability Place",
		-- isMultiline = false,
		-- width = "half",
		-- disabled = true,
		-- getFunc = function()
			-- return self.actionSlotCache[self.slotInQuestion].place
		-- end,
		-- setFunc = function() end,
	-- },
	-- {
		-- type = "button",
		-- name = "Get Ability Info",
		-- tooltip = "This button gives you Info about the chosen ability",
		-- width = "half",
		-- func = function()
			-- local ProgressionSkill = GetProgressionSkillCurrentMorphSlot(GetProgressionSkillProgressionId(1, 1, 6))
			-- local skillType,skillLineIndex,skillIndex,morphChoice,rank = GetSpecificSkillAbilityKeysByAbilityId(61902)
			-- local skillType2,skillLineIndex2,skillIndex2,morphChoice2,rank2 = GetSpecificSkillAbilityKeysByAbilityId(61919)
			-- local skillType3,skillLineIndex3,skillIndex3,morphChoice3,rank3 = GetSpecificSkillAbilityKeysByAbilityId(61927)
			-- local ProgressionRank = GetAbilityProgressionRankFromAbilityId(self.actionSlotCache[slotInQuestion].id)
			-- if sv.debug.enabled then CombatMetronome.debug:Print(ProgressionSkill) end
			-- if sv.debug.enabled then CombatMetronome.debug:Print(skillType..","..skillLineIndex..","..skillIndex..","..morphChoice..","..rank) end
			-- if sv.debug.enabled then CombatMetronome.debug:Print(skillType2..","..skillLineIndex2..","..skillIndex2..","..morphChoice2..","..rank2) end
			-- if sv.debug.enabled then CombatMetronome.debug:Print(skillType3..","..skillLineIndex3..","..skillIndex3..","..morphChoice3..","..rank3) end
			-- if sv.debug.enabled then CombatMetronome.debug:Print(ProgressionRank) end
		-- end,
	-- },
	-- {
		-- type = "button",
		-- name = "Update Actionslots",
		-- tooltip = "Does what it says",
		-- width = "half",
		-- func = function()
			-- CombatMetronome:StoreAbilitiesOnActionBar()
		-- end,
	-- },
}

cm.panel = LAM:RegisterAddonPanel(cm.name.."GeneralOptions", metadata)
LAM:RegisterOptionControls(self.name.."GeneralOptions", options)