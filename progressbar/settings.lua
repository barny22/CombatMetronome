local LAM = LibAddonMenu2

CombatMetronome = CombatMetronome or {Progressbar = {}, SV = {Progressbar = {}}}
local cm = CombatMetronome
local pb = cm.Progressbar
local sv = cm.SV.Progressbar

local metadata = {
	type = "panel",
	name = "Combat Metronome - Progressbar",
	displayName = "|ce11212C|rombat |ce11212M|retronome - Progressbar",
	author = "Darianopolis, |c2a52beb|rarny",
	version = self.versionString,
	website = websiteString,
	feedback = "https://www.esoui.com/portal.php?&id=386",
	donation = "https://buymeacoffee.com/barnyteso",
	slashCommand = "/cmp",
	registerForRefresh = true,
	registerForDefaults = true,
},

local options = {
	{	
		type = "header",
		name = "Progressbar aka. GCD Tracker",
		tooltip = "Lets you track your GCD and helps you queuing your light attacks and spells more efficiently.",
	},
	{
		type = "checkbox",
		name = "Hide GCD Tracker",
		tooltip = "Hides progress bar, in case you just need the stack tracker",
		warning = "Activating this disables all other settings regarding the GCD Tracker",
		getFunc = function() return CombatMetronome.SV.Progressbar.inUse end,
		setFunc = function(value)
			CombatMetronome.SV.Progressbar.inUse  = not value
			if value then
				self:UnregisterCM()
				self.Progressbar.bar:SetHidden(true)
				self.Progressbar.UI.FadeScenes("NoUI")
				self.Progressbar.showSample = false
			else
				self:RegisterCM()
				self.Progressbar.UI.FadeScenes("UI")
			end
			self.Progressbar.UI.HiddenStates()
		end,
	},
	{
		type = "checkbox",
		name = "Hide progress bar in PVP Zones",
		tooltip = "Hides progress bar in PVPZones to keep UI clean",
		disabled = function() return not CombatMetronome.SV.Progressbar.inUse end,
		getFunc = function() return CombatMetronome.SV.Progressbar.hideInPVP end,
		setFunc = function(value)
			CombatMetronome.SV.Progressbar.hideInPVP = value
			self:CMPVPSwitch()
			-- self:BuildUI()
		end,
	},
	{
		type = "checkbox",
		name = "How does it look?",
		tooltip = "Shows bar at the right of the screen to check your settings. This bar is not resizable nor movable! This resets if you leave the menu.",
		warning = "This temporarily disables the Unlock function and is disabled if progressbar is unlocked! Deactivate again to be able to unlock the bar.",
		disabled = function() return not CombatMetronome.SV.Progressbar.inUse or CombatMetronome.Progressbar.frame.IsUnlocked() end,
		default = false,
		getFunc = function() return self.Progressbar.showSample end,
		setFunc = function(value)
			self.Progressbar.showSample = value
			if value then
				self.Progressbar.UI.Position("Sample")
				self.Progressbar.UI.FadeScenes("Sample")
			else
				self.Progressbar.UI.Position("UI")
				self.Progressbar.UI.FadeScenes("NoSample")
			end
			self.Progressbar.UI.HiddenStates()
		end,
	},
---------------------------
---- Position and Size ----
---------------------------
	{
		type = "submenu",
		name = "Position / Size",
		disabled = function() return not CombatMetronome.SV.Progressbar.inUse end,
		controls = {
			{
				type = "checkbox",
				name = "Unlock progressbar",
				tooltip = "Reposition / resize bar by dragging center / edges.",
				-- width = "half",
				disabled = function() return self.Progressbar.showSample end,
				getFunc = function() return self.Progressbar.frame.IsUnlocked() end,
				setFunc = function(value)
					self.Progressbar.frame:SetUnlocked(value)
					if value then
						self.Progressbar.frame:SetDrawTier(DT_HIGH)
						self.Progressbar.frame:SetHidden(false)
					else
						self.Progressbar.frame:SetDrawTier(DT_LOW)
						self.Progressbar.frame:SetHidden(true)
					end
				end,
			},
			{
				type = "slider",
				name = "X Offset",
				min = 0,
				--max = math.floor(GuiRoot:GetWidth() - CombatMetronome.SV.Progressbar.barSize),
				max = MAX_WIDTH - CombatMetronome.SV.Progressbar.width,
				step = 1,
				decimals = 0,
				disabled = function() return self.Progressbar.showSample end,
				getFunc = function() return math.floor(CombatMetronome.SV.Progressbar.xOffset) end,
				setFunc = function(value) 
					CombatMetronome.SV.Progressbar.xOffset = value
					self.Progressbar.UI.Position("UI")
					-- self:BuildUI()
				end,
			},
			{
				type = "button",
				name = "Center Horizontally",
				disabled = function() return self.Progressbar.showSample end,
				func = function()
					CombatMetronome.SV.Progressbar.xOffset = math.floor((GuiRoot:GetWidth() - CombatMetronome.SV.Progressbar.width) / 2)
					self.Progressbar.UI.Position("UI")
					-- self:BuildUI()
				end
			},
			{
				type = "slider",
				name = "Y Offset",
				min = 0,
				--max = math.floor(GuiRoot:GetHeight() - CombatMetronome.SV.Progressbar.barSize/10),
				max = math.floor(GuiRoot:GetHeight() - CombatMetronome.SV.Progressbar.height),
				step = 1,
				decimals = 0,
				disabled = function() return self.Progressbar.showSample end,
				getFunc = function() return math.floor(CombatMetronome.SV.Progressbar.yOffset) end,
				setFunc = function(value) 
					CombatMetronome.SV.Progressbar.yOffset = value 
					self.Progressbar.UI.Position("UI")
					-- self:BuildUI()
				end,
			},
			{
				type = "button",
				name = "Center Vertically",
				disabled = function() return self.Progressbar.showSample end,
				func = function()
					CombatMetronome.SV.Progressbar.yOffset = math.floor((GuiRoot:GetHeight() - CombatMetronome.SV.Progressbar.height) / 2)
					self.Progressbar.UI.Position("UI")
					-- self:BuildUI()
				end
			},
			{
				type = "slider",
				name = "Width",
				min = MIN_WIDTH,
				max = MAX_WIDTH,
				step = 1,
				decimals = 0,
				-- warning = "When adjusting size, the max values for xOffset, yOffset and expansion multiplyer require a '/reloadui'. We recommend adjusting by unlocking and dragging the progressbar.",
				getFunc = function() return CombatMetronome.SV.Progressbar.width end,
				setFunc = function(value) 
					CombatMetronome.SV.Progressbar.width = value
					self.Progressbar.UI.Size()
					DeleteShortNamesFromCache()
					UpdateProgressbarSizeSliders()
					if CombatMetronome.SV.Progressbar.xOffset > CombatMetronome.Progressbar.maxXOffset then CombatMetronome.SV.Progressbar.xOffset = CombatMetronome.Progressbar.maxXOffset end
					if CombatMetronome.SV.Progressbar.dynamicExpansionMultiplyer > CombatMetronome.Progressbar.maxMultiplyer then CombatMetronome.SV.Progressbar.dynamicExpansionMultiplyer = CombatMetronome.Progressbar.maxMultiplyer end
					-- self:BuildUI()
				end,
			},
			{
				type = "checkbox",
				name = "Expand width with abilities > 1s",
				tooltip = "Will expand castbar width by multiplying width x time",
				getFunc = function() return CombatMetronome.SV.Progressbar.expandDynamically end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.expandDynamically = value
				end,
				width = "half",
			},
			{
				type = "checkbox",
				name = "Move spellicon dynamically",
				disabled = function() return not (CombatMetronome.SV.Progressbar.showSpell and CombatMetronome.SV.Progressbar.expandDynamically and CombatMetronome.SV.Progressbar.barAlign == "Center") end,
				getFunc = function() return CombatMetronome.SV.Progressbar.moveIconDynamically end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.moveIconDynamically = value
				end,
				width = "half",
			},
			{
				type = "slider",
				name = "Dynamic expansion multiplyer",
				tooltip = "You may chose a custom multiplyer for dynamic castbar expansion",
				disabled = function() return not CombatMetronome.SV.Progressbar.expandDynamically end,
				min = 1,
				max = CombatMetronome.Progressbar.maxMultiplyer or 10,
				step = 1,
				decimals = 0,
				default = 5,
				getFunc = function() return CombatMetronome.SV.Progressbar.dynamicExpansionMultiplyer end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.dynamicExpansionMultiplyer = value
				end,
			},
			{
				type = "slider",
				name = "Height",
				min = MIN_HEIGHT,
				max = MAX_HEIGHT,
				step = 1,
				decimals = 0,
				getFunc = function() return CombatMetronome.SV.Progressbar.height end,
				setFunc = function(value) 
					CombatMetronome.SV.Progressbar.height = value 
					self.Progressbar.UI.Size()
					UpdateProgressbarSizeSliders()
					if CombatMetronome.SV.Progressbar.yOffset > CombatMetronome.Progressbar.maxYOffset then CombatMetronome.SV.Progressbar.yOffset = CombatMetronome.Progressbar.maxYOffset end
					-- self:BuildUI()
				end,
			},
		},
	},
-----------------
---- Visuals ----
-----------------
	{
		type = "submenu",
		name = "Visuals / Color / Layout",
		disabled = function() return not CombatMetronome.SV.Progressbar.inUse end,
		controls = {
			{
				type = "checkbox",
				name = "Make it fancy",
				tooltip = "Have fancy effects and stuff",
				getFunc = function() return CombatMetronome.SV.Progressbar.makeItFancy, CombatMetronome.SV.Progressbar.lastBackgroundColor, CombatMetronome.SV.Progressbar.backgroundColor end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.makeItFancy = value
					if value then
						CombatMetronome.SV.Progressbar.lastBackgroundColor = CombatMetronome.SV.Progressbar.backgroundColor
						CombatMetronome.SV.Progressbar.backgroundColor = {0, 0, 0, 0}
					else
						CombatMetronome.SV.Progressbar.backgroundColor = CombatMetronome.SV.Progressbar.lastBackgroundColor
					end
					-- CombatMetronome.Progressbar.bar.background:SetCenterColor(unpack(CombatMetronome.SV.Progressbar.backgroundColor))
					-- local edgecolor = value and {1,1,1,1} or {1,1,1,0}
					-- self.Progressbar.bar.background:SetEdgeColor(unpack(edgecolor))
					self.Progressbar.UI.HiddenStates()
					self.Progressbar.UI.BarColors()
					-- self:BuildUI()
				end,
			},
			{
				type = "divider"
			},
			{
				type = "colorpicker",
				name = "Background Color",
				tooltip = "Color of the bar background",
				disabled = function()
					return (CombatMetronome.SV.Progressbar.makeItFancy)
				end,
				getFunc = function() return unpack(CombatMetronome.SV.Progressbar.backgroundColor) end,
				setFunc = function(r, g, b, a)
					CombatMetronome.SV.Progressbar.backgroundColor = {r, g, b, a}
					self.Progressbar.UI.BarColors()
					-- self:BuildUI()
				end,
			},
			{
				type = "colorpicker",
				name = "Progress Color",
				tooltip = "Color of the progress bar",
				getFunc = function() return unpack(CombatMetronome.SV.Progressbar.progressColor) end,
				setFunc = function(r, g, b, a)
					CombatMetronome.SV.Progressbar.progressColor = {r, g, b, a}
					self.Progressbar.UI.BarColors()
					-- self:BuildUI()
				end,
			},
			{
				type = "colorpicker",
				name = "Ping Color",
				tooltip = "Color of the ping zone",
				getFunc = function() return unpack(CombatMetronome.SV.Progressbar.pingColor) end,
				setFunc = function(r, g, b, a)
					CombatMetronome.SV.Progressbar.pingColor = {r, g, b, a}
					self.Progressbar.UI.BarColors()
					-- self:BuildUI()
				end,
			},
			{
				type = "dropdown",
				name = "Alignment",
				tooltip = "Alignment of the progress bar",
				choices = {"Left", "Center", "Right"},
				getFunc = function() return CombatMetronome.SV.Progressbar.barAlign end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.barAlign = value
					self.Progressbar.UI.Anchors()
					-- self:BuildUI()
				end,
			},
			{
				type = "checkbox",
				name = "Switch Progress Color while channeling/casting",
				tooltip = "Change bar color on channeling/casting abilities to indicate possibility to barswap, when channel/cast is finished",
				warning = "This is experimental and might feel a little wonky",
				getFunc = function() return CombatMetronome.SV.Progressbar.changeOnChanneled end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.changeOnChanneled = value
					-- self:BuildUI()
				end,
			},
			{
				type = "colorpicker",
				name = "Channel Color",
				tooltip = "Color while channelling",
				disabled = function()
					return (not CombatMetronome.SV.Progressbar.changeOnChanneled)
				end,
				getFunc = function() return unpack(CombatMetronome.SV.Progressbar.channelColor) end,
				setFunc = function(r, g, b, a)
					CombatMetronome.SV.Progressbar.channelColor = {r, g, b, a}
					self.Progressbar.UI.BarColors()
					-- self:BuildUI()
				end,
			},
			{
				type = "slider",
				name = "Font size",
				warning = "Font size only applies to time remaining and spell name!",
				min = 5,
				max = math.floor(CombatMetronome.SV.Progressbar.height),
				step = 1,
				decimals = 0,
				disabled = function() return not (CombatMetronome.SV.Progressbar.showTimeRemaining or CombatMetronome.SV.Progressbar.showSpell) end,
				getFunc = function() return CombatMetronome.SV.Progressbar.spellSize end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.spellSize = value
					self.Progressbar.UI.Fonts()
					DeleteShortNamesFromCache()
				end,
			},
		},
	},
------------------
---- Behavior ----
------------------
	{
		type = "submenu",
		name = "Behavior",
		disabled = function() return not CombatMetronome.SV.Progressbar.inUse end,
		controls = {
			{
				type = "checkbox",
				name = "Show permanently",
				tooltip = "If you don't want to hide the cast bar when it's unused, it will display the background color.",
				disabled = function() return CombatMetronome.Progressbar.showSample end,
				getFunc = function() return CombatMetronome.SV.Progressbar.dontHide end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.dontHide = value
					self.Progressbar.UI.HiddenStates()
					-- self:BuildUI()
				end,
			},
			{
				type = "divider"
			},					
			{
				type = "slider",
				name = "Max latency",
				tooltip = "Set the maximum display latency",
				min = 0,
				max = 1000,
				step = 1,
				decimals = 0,
				getFunc = function() return CombatMetronome.SV.Progressbar.maxLatency end,
				setFunc = function(value) CombatMetronome.SV.Progressbar.maxLatency = value end,
			},
			{
				type = "slider",
				name = "GCD Adjust",
				tooltip = "Increase/decrease the displayed GCD length",
				min = -MAX_ADJUST,
				max = MAX_ADJUST,
				step = 1,
				decimals = 0,
				getFunc = function() return CombatMetronome.SV.Progressbar.gcdAdjust end,
				setFunc = function(value) 
					CombatMetronome.SV.Progressbar.gcdAdjust = value 
					-- self:BuildUI()
				end,
			},
			{
				type = "slider",
				name = "Global Heavy Attack Adjust",
				tooltip = "Increase/decrease the baseline heavy attack cast time. Additional adjustments to specific heavy types are made in addition to this",
				min = -MAX_ADJUST,
				max = MAX_ADJUST,
				step = 1,
				decimals = 0,
				getFunc = function() return CombatMetronome.SV.Progressbar.globalHeavyAdjust end,
				setFunc = function(value) 
					CombatMetronome.SV.Progressbar.globalHeavyAdjust = value 
				end,
			},
			{
				type = "slider",
				name = "Global Ability Cast Adjust",
				tooltip = "Increase/decrease the baseline ability cast time. Additional adjustments to specific abilities are made in addition to this",
				min = -MAX_ADJUST,
				max = MAX_ADJUST,
				step = 1,
				decimals = 0,
				getFunc = function() return CombatMetronome.SV.Progressbar.globalAbilityAdjust end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.globalAbilityAdjust = value
				end,
			},
			{
				type = "checkbox",
				name = "Show OOC",
				tooltip = "Track GCDs whilst out of combat",
				getFunc = function() return CombatMetronome.SV.Progressbar.showOOC end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.showOOC = value
					if not value and CombatMetronome.SV.Progressbar.trackGCD then
						CombatMetronome.SV.Progressbar.trackGCD = false
					end
				end
			},
			{
				type = "divider"
			},
			{
				type = "checkbox",
				name = "Track all GCDs",
				tooltip = "In addition to ability GCDs also track itmes, synergies, etc.",
				disabled = function() return not CombatMetronome.SV.Progressbar.showOOC end,
				getFunc = function() return CombatMetronome.SV.Progressbar.trackGCD end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.trackGCD = value
				end,
			},
			{
				type = "checkbox",
				name = "Show ping zone for non ability GCD",
				tooltip = "If turned on this shows a ping zone for GCD caused by using items or synergies, etc.",
				disabled = function() return (not CombatMetronome.SV.Progressbar.trackGCD or CombatMetronome.SV.Progressbar.dontShowPing) end,
				getFunc = function() return CombatMetronome.SV.Progressbar.showPingOnGCD end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.showPingOnGCD = value
				end,
			},
			{
				type = "submenu",
				name = "Show further gcd information",
				disabled = function() return not CombatMetronome.SV.Progressbar.trackGCD end,
				controls = {
					{
						type = "checkbox",
						name = self.menu.CONTROLS.progressbar[1].Name,
						disabled = function() return not CombatMetronome.SV.Progressbar.trackGCD end,
						default = false,
						getFunc = function() return CombatMetronome.SV.Progressbar.trackRolldodge end,
						setFunc = function(value)
							CombatMetronome.SV.Progressbar.trackRolldodge = value
							IconDesaturation(self.menu.icons.progressbar[1], value)
						end,
					},
					{
						type = "checkbox",
						name = self.menu.CONTROLS.progressbar[2].Name,
						disabled = function() return not CombatMetronome.SV.Progressbar.trackGCD end,
						default = false,
						getFunc = function() return CombatMetronome.SV.Progressbar.trackMounting end,
						setFunc = function(value)
							CombatMetronome.SV.Progressbar.trackMounting = value
							IconDesaturation(self.menu.icons.progressbar[2], value)
							if value then
								if not self.combatEventsRegistered then
									CombatMetronome:RegisterCombatEvents()
								end
								if CombatMetronome.SV.Progressbar.showMountNick and not self.collectiblesTrackerRegistered then
									CombatMetronome:RegisterCollectiblesTracker()
								end
							else
								if self.mountingTrackerRegistered and not CombatMetronome:CheckForCombatEventsRegister() then
									CombatMetronome:UnregisterCombatEvents()
								end
								if not CombatMetronome.SV.Progressbar.trackCollectibles and self.collectiblesTrackerRegistered then
									CombatMetronome:UnregisterCollectiblesTracker()
								end
							end
						end,
					},
					{
						type = "checkbox",
						name = "Show mount nickname",
						disabled = function() return not CombatMetronome.SV.Progressbar.trackMounting end,
						default = false,
						getFunc = function() return CombatMetronome.SV.Progressbar.showMountNick end,
						setFunc = function(value)
							CombatMetronome.SV.Progressbar.showMountNick = value
							if value then
								if not self.collectiblesTrackerRegistered then
									CombatMetronome:RegisterCollectiblesTracker()
								end
							else
								if not CombatMetronome.SV.Progressbar.trackCollectibles and self.collectiblesTrackerRegistered then
									CombatMetronome:UnregisterCollectiblesTracker()
								end
							end
						end,
					},
					{
						type = "checkbox",
						name = self.menu.CONTROLS.progressbar[3].Name,
						disabled = function() return not CombatMetronome.SV.Progressbar.trackGCD end,
						default = false,
						getFunc = function() return CombatMetronome.SV.Progressbar.trackCollectibles end,
						setFunc = function(value)
							CombatMetronome.SV.Progressbar.trackCollectibles = value
							IconDesaturation(self.menu.icons.progressbar[3], value)
							if value then
								if not self.CollectiblesTrackerRegistered then
									CombatMetronome:RegisterCollectiblesTracker()
								end
							else
								if self.collectiblesTrackerRegistered and not CombatMetronome.SV.Progressbar.showMountNick then
									CombatMetronome:UnregisterCollectiblesTracker()
								end
							end
						end,
					},
					{
						type = "checkbox",
						name = self.menu.CONTROLS.progressbar[4].Name,
						disabled = function() return not CombatMetronome.SV.Progressbar.trackGCD end,
						default = false,
						getFunc = function() return CombatMetronome.SV.Progressbar.trackItems end,
						setFunc = function(value)
							CombatMetronome.SV.Progressbar.trackItems = value
							IconDesaturation(self.menu.icons.progressbar[4], value)
							if value and not self.itemsTrackerRegistered then
								CombatMetronome:RegisterItemsTracker()
							elseif not value and self.itemsTrackerRegistered then
								CombatMetronome:UnregisterItemsTracker()
							end
						end,
					},
					{
						type = "checkbox",
						name = self.menu.CONTROLS.progressbar[5].Name,
						tooltip = "Toggle displaying synergies like vampire feed and blade of woe",
						disabled = function() return not CombatMetronome.SV.Progressbar.trackGCD end,
						default = false,
						getFunc = function() return CombatMetronome.SV.Progressbar.trackSynergies end,
						setFunc = function(value)
							CombatMetronome.SV.Progressbar.trackSynergies = value
							IconDesaturation(self.menu.icons.progressbar[5], value)
							if value then
								if not self.combatEventsRegistered then
									CombatMetronome:RegisterCombatEvents()
								elseif not self.synergyChangedRegistered then
									CombatMetronome:RegisterSynergyChanged()
								end
							elseif not value then
								if self.combatEventsRegistered and not CombatMetronome:CheckForCombatEventsRegister() then
									CombatMetronome:UnregisterCombatEvents()
								elseif self.synergyChangedRegistered then
									CombatMetronome:UnregisterSynergyChanged()
								end
							end
						end,
					},
					{
						type = "checkbox",
						name = self.menu.CONTROLS.progressbar[6].Name,
						disabled = function() return not CombatMetronome.SV.Progressbar.trackGCD end,
						default = false,
						getFunc = function() return CombatMetronome.SV.Progressbar.trackBreakingFree end,
						setFunc = function(value)
							CombatMetronome.SV.Progressbar.trackBreakingFree = value
							IconDesaturation(self.menu.icons.progressbar[6], value)
							if value and not self.combatEventsRegistered then
								CombatMetronome:RegisterCombatEvents()
							elseif not value and self.combatEventsRegistered and not CombatMetronome:CheckForCombatEventsRegister() then
								CombatMetronome:UnregisterCombatEvents()
							end
						end,
					},
				},
			},
			{
				type = "divider"
			},
			{
				type = "checkbox",
				name = "Don't show ping zone",
				tooltip = "Don't show Ping Zone on cast bar at all",
				getFunc = function() return CombatMetronome.SV.Progressbar.dontShowPing end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.dontShowPing = value
				end,
			},
			{
				type = "checkbox",
				name = "Display spell name in cast bar",
				tooltip = "Displays the spell name in the cast bar, when the ability is not an instant cast",
				getFunc = function() return CombatMetronome.SV.Progressbar.showSpell end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.showSpell = value
				end,
			},
			{
				type = "checkbox",
				name = "Display spell name for any ability",
				tooltip = "Always displays the spell name in the cast bar, not only when the ability is not an instant cast",
				disabled = function() return not CombatMetronome.SV.Progressbar.showSpell end,
				getFunc = function() return CombatMetronome.SV.Progressbar.alwaysShowSpell end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.alwaysShowSpell = value
				end,
			},
			{
				type = "checkbox",
				name = "Display time remaining in cast bar",
				tooltip = "Displays the remaining time on channel or cast in the cast bar, when the ability is not an instant cast",
				getFunc = function() return CombatMetronome.SV.Progressbar.showTimeRemaining end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.showTimeRemaining = value
				end,
			},
			{
				type = "checkbox",
				name = "Display time remaining for all abilities",
				tooltip = "Always displays the remaining time on channel or cast in the cast bar, not only when the ability is not an instant cast",
				disabled = function() return not CombatMetronome.SV.Progressbar.showTimeRemaining end,
				getFunc = function() return CombatMetronome.SV.Progressbar.alwaysShowTimeRemaining end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.alwaysShowTimeRemaining = value
				end,
			},
			{
				type = "submenu",
				name = "Heavy Attack options",
				controls = {
					{
						type = "checkbox",
						name = "Don't show heavy attacks",
						tooltip = "Stops displaying heavy attacks on the progress bar",
						getFunc = function() return CombatMetronome.SV.Progressbar.stopHATracking end,
						setFunc = function(value)
							CombatMetronome.SV.Progressbar.stopHATracking = value
						end,
					},
					{
						type = "checkbox",
						name = "Display ping zone on heavy attacks",
						tooltip = "Displays heavy attacks with ping zone",
						disabled = function()
							return CombatMetronome.SV.Progressbar.dontShowPing or CombatMetronome.SV.Progressbar.stopHATracking
						end,
						getFunc = function() return CombatMetronome.SV.Progressbar.displayPingOnHeavy end,
						setFunc = function(value)
							CombatMetronome.SV.Progressbar.displayPingOnHeavy = value
						end,
					},
					{
						type = "checkbox",
						name = "Show labels and icon",
						default = false,
						disabled = function() return not (CombatMetronome.SV.Progressbar.showSpell and CombatMetronome.SV.Progressbar.showTimeRemaining) or CombatMetronome.SV.Progressbar.stopHATracking end,
						getFunc = function() return CombatMetronome.SV.Progressbar.showHeavyDetails end,
						setFunc = function(value)
							CombatMetronome.SV.Progressbar.showHeavyDetails = value
						end,
					},
				},
			},
		},
	},
----------------
---- Sounds ----
----------------
	{
		type = "submenu",
		name = "Sound", 
		disabled = function() return not CombatMetronome.SV.Progressbar.inUse end,
		controls = {
			{
				type = "slider",
				name = "Volume of 'tick' and 'tock'",
				tooltip = "Adjust volume of tick and tock effects",
				-- warning = "You may have to adjust your general audio settings and general audio volume for this to have a noticable effect. Take care not to overadjust, your ears can only take so much!",
				disabled = function() return not (CombatMetronome.SV.Progressbar.soundTickEnabled or CombatMetronome.SV.Progressbar.soundTockEnabled) end,
				min = 0,
				max = 30,
				step = 1,
				decimals = 0,
				getFunc = function() return CombatMetronome.SV.Progressbar.tickVolume end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.tickVolume = value
					for i = 1, math.min(value, 30) do
						PlaySound(CombatMetronome.SV.Progressbar.soundTickEffect)
					end
				end,
			},
			{
				type = "checkbox",
				name = "Sound 'tick'",
				tooltip = "Enable sound 'tick', which marks the middle/beginning of your ability",
				width = "half",
				getFunc = function() return CombatMetronome.SV.Progressbar.soundTickEnabled end,
				setFunc = function(state)
					CombatMetronome.SV.Progressbar.soundTickEnabled = state
					CombatMetronome.Progressbar.soundTickPlayed = true
				end,
			},
			{
				type = "checkbox",
				name = "Sound 'tock'",
				tooltip = "This sound cue marks the end of an ability",
				-- warning = "If you don't hear this cue, you either have perfect weave or, and chances for that are much much higher, missed a light attack ¯\\_(ツ)_/¯",
				width = "half",
				getFunc = function() return CombatMetronome.SV.Progressbar.soundTockEnabled end,
				setFunc = function(state)
					CombatMetronome.SV.Progressbar.soundTockEnabled = state
					CombatMetronome.Progressbar.soundTockPlayed = true
				end,
			},
			{
				type = "dropdown",
				name = "Sound 'tick' effect",
				disabled = function()
					return (not CombatMetronome.SV.Progressbar.soundTickEnabled)
				end,
				width = "half",
				choices = sounds,
				getFunc = function() return CombatMetronome.SV.Progressbar.soundTickEffect end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.soundTickEffect = value
					for i = 1, math.min(CombatMetronome.SV.Progressbar.tickVolume, 30) do
						PlaySound(value)
					end
				end,
			},
			{
				type = "dropdown",
				name = "Sound 'tock' effect",
				disabled = function()
					return (not CombatMetronome.SV.Progressbar.soundTockEnabled)
				end,
				width = "half",
				choices = sounds,
				getFunc = function() return CombatMetronome.SV.Progressbar.soundTockEffect end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.soundTockEffect = value
					for i = 1, math.min(CombatMetronome.SV.Progressbar.tickVolume, 30) do
						PlaySound(value)
					end
				end,
			},
			-- {
				-- type = "checkbox",
				-- name = "Enable sound offsets",
				-- tooltip = "This option enables finetuning your sound cues",
				-- disabled = function() return not (CombatMetronome.SV.Progressbar.soundTockEnabled or CombatMetronome.SV.Progressbar.soundTickEnabled) end,
				-- getFunc = function() return CombatMetronome.SV.Progressbar.soundOffsets end,
				-- setFunc = function(value)
					-- CombatMetronome.SV.Progressbar.soundOffsets = value
				-- end,
			-- },
			{
				type = "slider",
				name = "Sound 'tick' offset",
				disabled = function()
					return not (CombatMetronome.SV.Progressbar.soundTickEnabled) -- and CombatMetronome.SV.Progressbar.soundOffsets)
				end,
				width = "half",
				min = -500,
				max = 500,
				step =  1,
				decimals = 0,
				getFunc = function() return CombatMetronome.SV.Progressbar.soundTickOffset end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.soundTickOffset = value
				end,
			},
			{
				type = "slider",
				name = "Sound 'tock' offset",
				disabled = function()
					return not (CombatMetronome.SV.Progressbar.soundTockEnabled) -- and CombatMetronome.SV.Progressbar.soundOffsets)
				end,
				width = "half",
				min = -500,
				max = 500,
				step = 1,
				decimals = 0,
				getFunc = function() return CombatMetronome.SV.Progressbar.soundTockOffset end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.soundTockOffset = value
				end,
			},
			{
				type = "checkbox",
				name = "Play 'tick' at the start of an ability",
				tooltip = "Toggle having the 'tick' sound at the start or mid ability",
				disabled = function() return not CombatMetronome.SV.Progressbar.soundTickEnabled or CombatMetronome.SV.Progressbar.forceTickMSBeforeEnd end,
				getFunc = function() return not CombatMetronome.SV.Progressbar.soundTickMidAbility end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.soundTickMidAbility = not value
				end,
			},
			{
				type = "checkbox",
				name = "Force 'tick' at a certain point",
				tooltip = "Forces the 'tick' sound a set amount of ms before the ability ends. This is especially useful for abilities with a longer cast/channel time than 1000ms",
				width = "half",
				disabled = function() return not CombatMetronome.SV.Progressbar.soundTickEnabled end,
				getFunc = function() return CombatMetronome.SV.Progressbar.forceTickMSBeforeEnd end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.forceTickMSBeforeEnd = value
				end,
			},
			{
				type = "slider",
				name = "Sound 'tick' force offset",
				disabled = function()
					return not CombatMetronome.SV.Progressbar.forceTickMSBeforeEnd -- and CombatMetronome.SV.Progressbar.soundOffsets)
				end,
				default = 500,
				width = "half",
				min = 0,
				max = 1000,
				step =  1,
				decimals = 0,
				getFunc = function() return CombatMetronome.SV.Progressbar.forceTickTime end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.forceTickTime = value
				end,
			},
			{
				type = "divider",
			},
			{
				type = "checkbox",
				name = "Force 'tock' (and 'tick' if allowed)",
				tooltip = "Forces the 'tock' sound even when you missed a light attack and already have another ability queued, to keep the rythm"
							.."\nAlso plays a 'tick' sound if an ability was ended early and GCD went off"
							.."and the options enabled allow a 'tick'",
				disabled = function() return not CombatMetronome.SV.Progressbar.soundTockEnabled end,
				getFunc = function() return CombatMetronome.SV.Progressbar.forceSoundTock end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.forceSoundTock = value
				end,
			},
			-- causes more problems than it has benefits
			-- {
				-- type = "checkbox",
				-- name = "Hard force 'tick' & 'tock' if ability was ended early",
				-- tooltip = "Forces the 'tick' & 'tock' sound if an ability > 1sec was ended early by i.e. CC or a dead target\nThis will only play the 'tick' sound if there is enough time with the settings chosen\nTock however will be played at the end",
				-- warning = "Only plays sounds though, if sounds OOC enabled or in combat",
				-- disabled = function() return not (CombatMetronome.SV.Progressbar.soundTockEnabled or CombatMetronome.SV.Progressbar.soundTickEnabled) end,
				-- getFunc = function() return CombatMetronome.SV.Progressbar.hardForceTickTock end,
				-- setFunc = function(value)
					-- CombatMetronome.SV.Progressbar.hardForceTickTock = value
				-- end,
			-- },
			{
				type = "checkbox",
				name = "No sounds on abilities > 1 sec",
				tooltip = "Prevents 'tick' & 'tock' being queued for easily interruptable abilities i.e. via block cancel",
				disabled = function() return not (CombatMetronome.SV.Progressbar.soundTockEnabled or CombatMetronome.SV.Progressbar.soundTickEnabled) end,
				getFunc = function() return CombatMetronome.SV.Progressbar.noSoundOnLongAbilities end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.noSoundOnLongAbilities = value
				end,
			},
			{
				type = "checkbox",
				name = "Don't play 'tick' and 'tock' on heavy attacks",
				tooltip = "Since heavys are easily canceled, this is recommended to avoid annoying sound clutter",
				disabled = function() return not (CombatMetronome.SV.Progressbar.soundTickMidAbility and CombatMetronome.SV.Progressbar.soundTickEnabled) end,
				getFunc = function() return CombatMetronome.SV.Progressbar.noTickOnHeavy end,
				setFunc = function(value)
					CombatMetronome.SV.Progressbar.noTickOnHeavy = value
				end,
			},
			{
				type = "checkbox",
				name = "Play sounds ooc",
				tooltip = "When enabled, will play 'tick' and 'tock' sounds even while out of combat",
				disabled = function() return not (CombatMetronome.SV.Progressbar.showOOC and (CombatMetronome.SV.Progressbar.soundTockEnabled or CombatMetronome.SV.Progressbar.soundTickEnabled)) end,
				getFunc = function() return CombatMetronome.SV.Progressbar.playSoundsOOC end,
				setFunc = function(value)
					CombatMetronome.Progressbar.soundTickPlayed = true
					CombatMetronome.Progressbar.soundTockPlayed = true
					CombatMetronome.SV.Progressbar.playSoundsOOC = value
				end,
			},
		},
	},
-------------------------------
---- Ability Timer Adjusts ----
-------------------------------
	{
		type = "submenu",
		name = "Ability timer adjusts",
		description = "Adjusts timers on specific skills - This is applied ON TOP of relevant global adjust",
		disabled = function() return not CombatMetronome.SV.Progressbar.inUse end,
		controls = {
			{
				type = "dropdown",
				name = "Currently equipped abilities:",
				width = "half",
				choices = self.currentlyEquippedAbilities.list,
				getFunc = function()
					if self.menu.curSkillId then
						local i = self:IsSkillCurrentlyEquipped(self.menu.curSkillId)
						if self:IsSkillCurrentlyEquipped(self.menu.curSkillId) then
							-- self.debug:Print("Skill currently equipped")
							return self.currentlyEquippedAbilities.list[i]
						end
						return
					end
				end,
				setFunc = function(selectedSkill)
					local skillData = self:GetEquippedSkillData(selectedSkill)
					self.menu.curSkillName = skillData.name
					self.menu.curSkillId = skillData.id
					CombatMetronome.SV.Progressbar.abilityAdjusts[self.menu.curSkillId] = CombatMetronome.SV.Progressbar.abilityAdjusts[self.menu.curSkillId] or 0
					CombatMetronome.debug:Print("Selected skill '"..skillData.name.."'. ID: "..skillData.id)
					self:UpdateAdjustChoices()
				end,
				reference = "AbilityAdjustListDropdown",
			},
			{
				type = "button",
				name = "Refresh ability list",
				width = "half",
				func = function()
					CombatMetronome:BuildListOfCurrentlyEquippedAbilities()
				end
			},
			{
				type = "editbox",
				name = "Add skill to adjust",
				isMultiline = false,
				warning = "This is case sensitive, so if you don't find your ability it might be because of that",
				-- disabled = true,
				getFunc = function() return self:CropIconFromSkill(Util.Text.CropZOSString(self.menu.curSkillName, "ability")) end,
				setFunc = function(name)
					if name == ABILITY_ADJUST_PLACEHOLDER or not name or #name == 0  or name == self.menu.curSkillName then return end
					if Util.Ability.nameCache[name] then
						self.menu.curSkillName = name
						local id = Util.Ability.nameCache[name].id
						self.menu.curSkillId = id
						if CombatMetronome.SV.Progressbar.abilityAdjusts[id] then return end
						CombatMetronome.debug:Print("Found ability for '"..name.."'. ID: "..id)
						CombatMetronome.SV.Progressbar.abilityAdjusts[id] = CombatMetronome.SV.Progressbar.abilityAdjusts[self.menu.curSkillId] or 0
						self:UpdateAdjustChoices()
					else
						CombatMetronome.debug:Print("Couldn't find ability in cache. Make sure you cast the ability once or equip ability to ensure better results while gaming. Will try to find it somewhere else.")
						for id = 0, 300000 do
							if Util.Text.CropZOSString(GetAbilityName(id), "ability") == name and GetAbilityIcon(id) ~= "/esoui/art/icons/ability_mage_065.dds" then
								--[[_=self.log and]] CombatMetronome.debug:Print("Found ability for '"..name.."'. ID: "..id)
								self.menu.curSkillName = name
								self.menu.curSkillId = id
								CombatMetronome.SV.Progressbar.abilityAdjusts[id] = 0
								self:UpdateAdjustChoices()
								return
							end
						end
						CombatMetronome.debug:Print("Could not find any valid ability named '"..name.."'!")
					end
				end
			},
			{
				type = "dropdown",
				name = "Select skill adjust",
				choices = self.menu.abilityAdjustChoices,
				scrollable = true,
				getFunc = function() return self.menu.abilityAdjustChoices[self:FindSkillInAdjustList(self.menu.curSkillName)] end,
				setFunc = function(value) 
					self.menu.curSkillName = self:CropIconFromSkill(value)
					if CombatMetronome.SV.debug.enabled then CombatMetronome.debug:Print("Current skill is: "..self.menu.curSkillName) end
					for id, adj in pairs(CombatMetronome.SV.Progressbar.abilityAdjusts) do
						local name = Util.Text.CropZOSString(GetAbilityName(id), "ability")
						if name == self:CropIconFromSkill(value) then
							self.menu.curSkillId = id
							CombatMetronome.debug:Print("Selected skill '"..name.."'. ID: "..id)
						end
					end
				end
			},
			{
				type = "slider",
				name = "Modify skill adjust (in ms)",
				min = -MAX_ADJUST,
				max = MAX_ADJUST,
				step = 1,
				decimals = 0,
				getFunc = function()
					-- for id, adj in pairs(CombatMetronome.SV.Progressbar.abilityAdjusts) do
						-- if Util.Text.CropZOSString(GetAbilityName(id), "ability") == self.menu.curSkillName then
							-- self.menu.curSkillId = id
						-- end
					-- end
					return CombatMetronome.SV.Progressbar.abilityAdjusts[self.menu.curSkillId] or 0
				end,
				setFunc = function(value)
					-- if CombatMetronome.SV.Progressbar.abilityAdjusts[self.menu.curSkillId] then
						CombatMetronome.SV.Progressbar.abilityAdjusts[self.menu.curSkillId] = value
					-- end
				end
			},
			{
				type = "button",
				name = "Remove skill adjust",
				func = function()
					--[[_=DLog and]] CombatMetronome.debug:Print("Removing skill '"..self.menu.curSkillName.."'. ID: "..self.menu.curSkillId)
					CombatMetronome.SV.Progressbar.abilityAdjusts[self.menu.curSkillId] = nil
					self:UpdateAdjustChoices()
					self.menu.curSkillName = self:CropIconFromSkill(self.menu.abilityAdjustChoices[1])
					for id, adj in pairs(CombatMetronome.SV.Progressbar.abilityAdjusts) do
						if Util.Text.CropZOSString(GetAbilityName(id), "ability") == self.curSkillName then
							self.menu.curSkillId = id
						end
					end
				end
			},
		},
	},
},