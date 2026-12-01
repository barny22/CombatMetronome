local LAM = LibAddonMenu2
local Util = DariansUtilities
Util.Text = Util.Text or {}
CombatMetronome.LATracker = CombatMetronome.LATracker or {}
local LATracker = CombatMetronome.LATracker
CombatMetronome.StackTracker = CombatMetronome.StackTracker or {}
local StackTracker = CombatMetronome.StackTracker
CombatMetronome.SV = CombatMetronome.SV or {}

local ABILITY_ADJUST_PLACEHOLDER = "Add ability adjust"
local MAX_ADJUST = 200

local MIN_WIDTH = 50
local MAX_WIDTH = math.floor(GuiRoot:GetWidth())
local MIN_HEIGHT = 10
local MAX_HEIGHT = 100
local MAX_ABILITY_DURATION = 5.6










local SlidersToUpdate = {
	["X Offset"] = "maxXOffset",
	["Y Offset"] = "maxYOffset",
	["Dynamic expansion multiplyer"] = "maxMultiplyer",
}

local function GetProgressbarMaxSliderValues()
	local remainingSpace
	local maxWidth = GuiRoot:GetWidth()
	local maxHeight = GuiRoot:GetHeight()
	if CombatMetronome.SV.Progressbar.barAlign == "Left" then
		remainingSpace = maxWidth - CombatMetronome.SV.Progressbar.xOffset
	elseif CombatMetronome.SV.Progressbar.barAlign == "Center" then
		remainingSpace = (maxWidth-3*CombatMetronome.SV.Progressbar.height)
	else
		remainingSpace = CombatMetronome.SV.Progressbar.xOffset
	end
	CombatMetronome.Progressbar.maxMultiplyer = math.floor(10*remainingSpace/(MAX_ABILITY_DURATION*CombatMetronome.SV.Progressbar.width))
	CombatMetronome.Progressbar.maxXOffset = math.floor(maxWidth - CombatMetronome.SV.Progressbar.width)
	CombatMetronome.Progressbar.maxYOffset = math.floor(maxHeight - CombatMetronome.SV.Progressbar.height)
end

local function UpdateProgressbarSizeSliders()
	if not CombatMetronomeProgressbarOptions then return end
	GetProgressbarMaxSliderValues()
	local slidersUpdated = 0
	local slidersToUpdate = NonContiguousCount(SlidersToUpdate)
	for i, entry in ipairs(CombatMetronomeProgressbarOptions.controlsToRefresh) do
		if SlidersToUpdate[entry.data.name] then
			entry.maxText:SetText(CombatMetronome.Progressbar[SlidersToUpdate[entry.data.name]])
			local min, _ = entry.slider:GetMinMax()
			entry.slider:SetMinMax(min, CombatMetronome.Progressbar[SlidersToUpdate[entry.data.name]])
			entry.data.max = CombatMetronome.Progressbar[SlidersToUpdate[entry.data.name]]
			slidersUpdated = slidersUpdated + 1
			if slidersUpdated == slidersToUpdate then break end
		end
	end
end

local function UpdateDebugListChoices()
	CombatMetronome.menu.panels.General:RefreshPanel()
	if CombatMetronome.menu.panels and CombatMetronome.menu.panels.General then
		local panelControls = CombatMetronome.menu.panels.General.controlsToRefresh
		for i = 1, #panelControls do
			local control = panelControls[i]
			if (control.data and control.data.name == "Delete from ability whitelist") then
				-- CombatMetronome.debug:Print("Updating currently equipped skills")
				-- self.currentlyEquippedAbilities = self:BuildListOfCurrentlyEquippedAbilities()
				control:UpdateChoices()
				control:UpdateValue()
				break
			end
		end
	end
end

local function IconDesaturation(icon, value)
	if value then
		icon:SetDesaturation(0)
	else
		icon:SetDesaturation(1)
	end
end

local function DeleteShortNamesFromCache()
	for _, entry in pairs(Util.Ability.cache) do
		if entry.displayName then
			entry.displayName = nil
		end
	end
end

local function FindMenuPosition(searchTable, name)
	for i, entry in ipairs(searchTable) do
		if entry.name == name then
			return i
		end
	end
	if CombatMetronome.SV.debug.enabled then CombatMetronome.debug:Print(zo_strformat("Couldn't find '<<1>>' in requested searchTable, menu could not be created", name)) end
	return false
end

function CombatMetronome:BuildMenu()
	GetProgressbarMaxSliderValues()
    self.menu = self.menu or { }
	self.menu.icons = {
		["progressbar"] = {},
		-- ["stackTracker"] = {
			-- ["frame"] = {},
			-- ["icon"] = {},
		-- },
	}
	local LATrackerSettings = LATracker:BuildUI()
	local function CreateStacksSettings()
		local position = FindMenuPosition(self.menu.options.StackTracker, "Stacks to track")
		-- for i, entry in ipairs(self.menu.options.StackTracker) do
			-- if entry.name == "Stacks to track" then position = i break end
		-- end
		local sortedControls = {}
		for skill, entry in pairs(self.menu.CONTROLS.stackTracker) do
			table.insert(sortedControls, skill)
		end
		table.sort(sortedControls)
		
		for i = 1, #sortedControls do
			local skill = sortedControls[i]
			local entry = self.menu.CONTROLS.stackTracker[skill]
			local sv = CombatMetronome.SV.StackTracker[skill]
			local submenu = {
				{
					type = "submenu",
					name = "|t20:20:"..entry.icon.."|t "..entry.subName,
					disabled = function() return not StackTracker.availableSkills[skill] end,
					controls = {
						{
							type = "checkbox",
							name = entry.Name,
							disabled = function()
								return not StackTracker.availableSkills[skill]
							end,
							getFunc = function() return sv.tracked end,
							setFunc = function(value)
								sv.tracked = value
								-- if value and not StackTracker.UI[skill] and StackTracker:CheckIfSlotted(skill) then
									-- StackTracker:InitializeUI(skill)
									-- StackTracker:ChangeStackCount(skill, StackTracker.stacks[skill])
								-- IconDesaturation(self.menu.icons.stackTracker.frame[skill], value and StackTracker.availableSkills[skill])
								-- IconDesaturation(self.menu.icons.stackTracker.icon[skill], value and StackTracker.availableSkills[skill])
								-- elseif not value and StackTracker.UI[skill] then
									-- StackTracker:HandleUIVisibility(skill, "NoSample")
									-- StackTracker:HandleUIVisibility(skill, "NoUI")
								if value then
									StackTracker:Register(skill)
								else
									StackTracker:Unregister(skill)
								end
							end,
						},
						{
							type = "checkbox",
							name = "Hide in PVP Zones",
							tooltip = "Hides stack tracker in PVPZones to keep UI clean",
							disabled = function () return not StackTracker:TrackerIsActive() end,
							getFunc = function() return sv.hideInPVP end,
							setFunc = function(value)
								sv.hideInPVP = value
								StackTracker:PVPSwitch(skill)
							end,
						},
						{	
							type = "slider",
							name = "Stack tracker opacity",
							tooltip = "Change tracker opacity. Set to '0' if you just want to use sound cues and don't want a visible tracker.",
							min = 0,
							max = 100,
							step = 1,
							decimals = 0,
							default = sv.alpha*100,
							getFunc = function() return sv.alpha*100 end,
							setFunc = function(value)
								sv.alpha = value/100
								StackTracker.UI[skill].indicator.ApplyAlpha()
							end,
						},
						{	
							type = "slider",
							name = "Stack indicator size",
							min = 10,
							max = 60,
							step = 1,
							decimals = 0,
							default = sv.indicatorSize,
							getFunc = function() return sv.indicatorSize end,
							setFunc = function(value)
								sv.indicatorSize = value
								StackTracker.UI[skill].indicator.ApplySize(value)
								-- StackTracker.UI[skill].indicator.ApplyDistance(value/5, value)
								-- local attributes = StackTracker.SKILL_ATTRIBUTES[skill]
								-- StackTracker.UI[skill].stacksWindow:SetDimensions((value*attributes.iMax+(value/5)*(attributes.iMax-1)), value)
							end,
						},
						{
							type = "checkbox",
							name = "Play sound cue when ready to cast",
							tooltip = "Plays a sound when you are at max stacks, so you don't miss to cast your ability, or when stacks ran out ('crystal weapon' only atm)",
							getFunc = function() return sv.playSound end,
							setFunc = function(value)
								sv.playSound = value
								-- if value and StackTracker.stacks[skill] and StackTracker.stacks[skill] >= StackTracker.SKILL_ATTRIBUTES[skill].iMax and sv.sound then
									-- PlaySound(SOUNDS[sv.sound])
								-- end
							end,
						},
						{
							type = "slider",
							name = "Sound cue volume",
							tooltip = "Adjust volume of the sound cue effect",
							-- warning = "You may have to adjust your general audio settings and general audio volume for this to have a noticable effect. Take care not to overadjust, your ears can only take so much!",
							disabled = function() return not sv.playSound end,
							min = 1,
							max = 30,
							step = 1,
							decimals = 0,
							getFunc = function() return sv.volume end,
							setFunc = function(value)
								sv.volume = value
								for i = 1, math.min(value, 30) do
									PlaySound(SOUNDS[sv.sound])
								end
							end,
						},
						{
							type = "dropdown",
							name = "Select Sound",
							choices = fullStackSounds,
							default = sv.sound,
							disabled = function() return not sv.playSound end,
							getFunc = function() return sv.sound end,
							setFunc = function(value) 
								sv.sound = value
								for i = 1, math.min(sv.volume, 30) do
									PlaySound(SOUNDS[value])
								end
							end
						},
						{
							type = "checkbox",
							name = "Animation cue to cast ability",
							tooltip = "Gives you a more intense visual cue, if you reach an amount of stacks needed to fire an ability, or at max stacks, or as long as there are stacks ('crystal weapon' only atm)",
							getFunc = function() return sv.hightlightOnFullStacks end,
							setFunc = function(value)
								sv.hightlightOnFullStacks = value
								if value and StackTracker.stacks[skill] and StackTracker.stacks[skill] >= StackTracker.SKILL_ATTRIBUTES[skill].iMax and StackTracker.UI[skill].indicator[StackTracker.SKILL_ATTRIBUTES[skill].iMax].controls.highlightAnimation:IsControlHidden() then
									for i=1,#StackTracker.UI[skill].indicator do
										StackTracker.UI[skill].indicator[i].Animate()
										StackTracker.UI[skill].indicator[i].controls.highlightAnimation:SetHidden(true)
									end
									for i=1,StackTracker.stacks[skill] do
										StackTracker.UI[skill].indicator[i].controls.highlightAnimation:SetHidden(false)
									end
								elseif not value and not StackTracker.UI[skill].indicator[StackTracker.SKILL_ATTRIBUTES[skill].iMax].controls.highlightAnimation:IsControlHidden() then
									for i=1,#StackTracker.UI[skill].indicator do
										StackTracker.UI[skill].indicator[i].StopAnimation()
										StackTracker.UI[skill].indicator[i].controls.highlightAnimation:SetHidden(true)
									end
								end
							end,
						},
					},
				},
			}
			if CombatMetronome.StackTracker.SKILL_ATTRIBUTES[skill].duration then
				local position = FindMenuPosition(submenu[1].controls, "Stack indicator size")
				if not position then return end
				local controls = {
					{
						type = "header",
						name = "Timer indicators"
					},
					{
						type = "checkbox",
						name = "Show buff timer",
						tooltip = "Shows a timer right next to your stack indicators",
						disabled = function () return not sv.tracked end,
						getFunc = function() return sv.showTimer end,
						setFunc = function(value)
							sv.showTimer = value
							StackTracker.UI[skill].indicator.timer:SetHidden(not (value and CombatMetronome.SV.StackTracker.isUnlocked))
							StackTracker.UI[skill].indicator.timerBarTimer:SetHidden(value and CombatMetronome.SV.StackTracker.isUnlocked)
						end,
					},
					{
						type = "checkbox",
						name = "Show timer bar",
						tooltip = "Shows a timer bar right under to your stack indicators",
						disabled = function () return not sv.tracked end,
						getFunc = function() return sv.showTimerBar end,
						setFunc = function(value)
							sv.showTimerBar = value
							StackTracker.UI[skill].indicator.timerBar:SetHidden(not (value and CombatMetronome.SV.StackTracker.isUnlocked))
							StackTracker.UI[skill].indicator.timerBarGloss:SetHidden(not (value and CombatMetronome.SV.StackTracker.isUnlocked))
							StackTracker.UI[skill].indicator.timerBarBackdrop:SetHidden(not (value and CombatMetronome.SV.StackTracker.isUnlocked))
							StackTracker.UI[skill].indicator.timerBarTimer:SetHidden(not (value and CombatMetronome.SV.StackTracker.isUnlocked) or sv.showTimer)
						end,
					},
					{
						type = "dropdown",
						name = "Bar orientation",
						-- width = "half",
						choices = {"LEFT", "RIGHT"},
						disabled = function() return not (sv.tracked and sv.showTimerBar) end,
						getFunc = function() return sv.timerBarOrientation end,
						setFunc = function(value) 
							sv.timerBarOrientation = value
							StackTracker.UI[skill].indicator.TimerBarOrientation(value)
						end
					},
					{
						type = "header",
						name = "Audio and visual cues",
						tooltip = "Settings regarding audio and visual cues when reaching full stacks or buff expiration",
					},
				}
				for i = 1, #controls do
					table.insert(submenu[1].controls, position + i, controls[i])
				end
				controls = {
					{
						type = "divider",
					},
					{
						type = "checkbox",
						name = "Animate timer when about to run out",
						tooltip = "Animates the timer when buff is about to run out",
						width = "half",
						disabled = function () return not (sv.tracked and sv.showTimer) end,
						getFunc = function() return sv.animateTimer end,
						setFunc = function(value)
							sv.animateTimer = value
						end,
					},
					{
						type = "checkbox",
						name = "Play sound when about to run out",
						tooltip = "Plays a sound when buff is about to run out",
						width = "half",
						disabled = function () return not sv.tracked end,
						getFunc = function() return sv.soundReminder end,
						setFunc = function(value)
							sv.soundReminder = value
						end,
					},
					{
						type = "dropdown",
						name = "Select Sound",
						width = "half",
						choices = sounds,
						default = sv.soundReminder,
						disabled = function() return not (sv.tracked and sv.soundReminder) end,
						getFunc = function() return sv.expirationSound end,
						setFunc = function(value) 
							sv.expirationSound = value
							for i = 1, math.min(sv.reminderVolume, 30) do
								PlaySound(value)
							end
						end
					},
					{
						type = "slider",
						name = "Reminder volume",
						tooltip = "Adjust volume of the reminder sound",
						-- warning = "You may have to adjust your general audio settings and general audio volume for this to have a noticable effect. Take care not to overadjust, your ears can only take so much!",
						width = "half",
						disabled = function() return not (sv.tracked and sv.soundReminder) end,
						min = 1,
						max = 30,
						step = 1,
						decimals = 0,
						getFunc = function() return sv.reminderVolume end,
						setFunc = function(value)
							sv.reminderVolume = value
							for i = 1, math.min(value, 30) do
								PlaySound(sv.expirationSound)
							end
						end,
					},
					{
						type = "slider",
						name = "Time remaining (ms)",
						tooltip = "Adjust the time remaining to show/play reminders",
						disabled = function() return not (sv.tracked and (sv.animateTimer or sv.soundReminder)) end,
						min = 500,
						max = 5000,
						step = 100,
						decimals = 0,
						getFunc = function() return sv.expirationTimer*1000 end,
						setFunc = function(value) sv.expirationTimer = value/1000 end,
					},
					{
						type = "checkbox",
						name = "Only during combat",
						tooltip = "Only shows/plays buff expiration reminders when in combat",
						disabled = function () return not (sv.tracked and (sv.animateTimer or sv.soundReminder)) end,
						getFunc = function() return sv.remindersOnlyInCombat end,
						setFunc = function(value)
							sv.remindersOnlyInCombat = value
						end,
					},
				}
				for i = 1, #controls do
					table.insert(submenu[1].controls, controls[i])
				end
			else
				local position = FindMenuPosition(submenu[1].controls, "Play sound cue when ready to cast")
				if not position then return end
				local queueHeader = {
					type = "header",
					name = "Audio and visual cues",
					tooltip = "Settings regarding audio and visual cues when reaching full stacks",
				}
				table.insert(submenu[1].controls, position, queueHeader)
			end
			table.insert(self.menu.options.StackTracker, position+i, submenu[1])
			-- for i=#self.menu.options.StackTracker, 1, -1 do
				-- if not self.menu.options.StackTracker[i] then
					-- table.remove(self.menu.options.StackTracker, i)
				-- end
			-- end
		end
	end
	local CreateIcons
	CreateIcons = function(panel)
		if panel == CombatMetronomeProgressbarOptions then
			for i = 1, #self.menu.CONTROLS.progressbar do
				if not self.menu.icons.progressbar[i] then
					local number = CombatMetronome:CreateMenuIconsPath(self.menu.CONTROLS.progressbar[i].Name, panel)
					self.menu.icons.progressbar[i] = WINDOW_MANAGER:CreateControl(self.name.."MenuIcon"..i, panel.controlsToRefresh[number].checkbox, CT_TEXTURE)
					self.menu.icons.progressbar[i]:SetAnchor(RIGHT, panel.controlsToRefresh[number].checkbox, LEFT, self.menu.CONTROLS.progressbar[i].Offset, 0)
					self.menu.icons.progressbar[i]:SetTexture(self.menu.CONTROLS.progressbar[i].Icon)
					self.menu.icons.progressbar[i]:SetDimensions(self.menu.CONTROLS.progressbar[i].Dimensions, self.menu.CONTROLS.progressbar[i].Dimensions)
					if CombatMetronome.SV.Progressbar[self.menu.CONTROLS.progressbar[i].SavedVars] then
						self.menu.icons.progressbar[i]:SetDesaturation(0)
					else
						self.menu.icons.progressbar[i]:SetDesaturation(1)
					end
				end
			end
			self.menu.icons.progressbar[2]:SetTexture(self.Progressbar.activeMount.icon)
			
			CALLBACK_MANAGER:UnregisterCallback("LAM-PanelControlsCreated", CreateIcons)
		end
	end
	CALLBACK_MANAGER:RegisterCallback("LAM-PanelControlsCreated", CreateIcons)

    self.menu.abilityAdjustChoices = self:CreateAdjustList()
    self.menu.curSkillName = ABILITY_ADJUST_PLACEHOLDER
    self.menu.curSkillId = -1
	-- self.menu.ADDON_DEPENDENCY_VERSIONS = GenerateDependencyVersionsList()

	
	-- if CombatMetronome.dev then InsertDependencyVersions() end
	CreateStacksSettings()
    self.menu.panels = {}
	for panelName, panelOptions in pairs(self.menu.metadata) do
		self.menu.panels[panelName] = LAM:RegisterAddonPanel(self.name..panelName.."Options", self.menu.metadata[panelName])
		LAM:RegisterOptionControls(self.name..panelName.."Options", self.menu.options[panelName])
	end
    -- self:UpdateAdjustChoices()
end