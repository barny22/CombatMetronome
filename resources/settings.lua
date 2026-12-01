local LAM = LibAddonMenu2

CombatMetronome = CombatMetronome or {Resources = {}, SV = {Resources = {}}}
local cm = CombatMetronome
local res = cm.Resources
local sv = cm.SV.Resources

local difficulty = {
	"|c00ff80EASY|r",
	"NORMAL",
	"|cec8b27HARD|r",
	"|cff3131DEADLY|r",
}

local metadata = {
	type = "panel",
	name = "Combat Metronome - Resources",
	displayName = "|ce11212C|rombat |ce11212M|retronome - Resources",
	author = "Darianopolis, |c2a52beb|rarny",
	version = self.versionString,
	website = websiteString,
	feedback = "https://www.esoui.com/portal.php?&id=386",
	donation = "https://buymeacoffee.com/barnyteso",
	slashCommand = "/cmr",
	registerForRefresh = true,
	registerForDefaults = true,
},

local options = {
	-------------------
	---- Resources ----
	-------------------
	{	
		type = "header",
		name = "Resources",
		tooltip = "To keep track of your resources on a different bar",
	},
	{
		type = "checkbox",
		name = "Unlock resource bar",
		tooltip = "Reposition / resize resourcebar by dragging center / edges.",
		disabled = function () return CombatMetronome.SV.Resources.anchorResourcesToProgressbar or self.Resources.showSample end,
		getFunc = function() return self.Resources.frame.IsUnlocked() end,
		setFunc = function(value)
			self.Resources.frame:SetUnlocked(value)
			if value then
				self.Resources.frame:SetDrawTier(DT_HIGH)
				self.Resources.frame:SetHidden(false)
			else
				self.Resources.frame:SetDrawTier(DT_LOW)
				self.Resources.frame:SetHidden(true)
			end
		end,
	},
	{
		type = "checkbox",
		name = "Anchor resource tracker atop the progressbar",
		tooltip = "If turned off, resourcebar can be dragged or resized independently",
		warning = "Turning this off will automatically resize resourcebar to fit your GCD bar!",
		disabled = function()
			return not (CombatMetronome.SV.Resources.showUltimate or CombatMetronome.SV.Resources.showStamina or CombatMetronome.SV.Resources.showMagicka or CombatMetronome.SV.Resources.showHealth) or self.Resources.frame.IsUnlocked()
		end,
		getFunc = function() return CombatMetronome.SV.Resources.anchorResourcesToProgressbar end,
		setFunc = function(value)
			CombatMetronome.SV.Resources.anchorResourcesToProgressbar = value
			self.Progressbar.UI.Size()
			if self.Resources.showSample then
				self.Progressbar.UI.ResourcesPosition("Sample")
			end
		end,
	},
	{
		type = "checkbox",
		name = "Hide resource tracker in PVP Zones",
		tooltip = "Hides resource tracker in PVPZones to keep UI clean",
		disabled = function()
			return not (CombatMetronome.SV.Resources.showUltimate or CombatMetronome.SV.Resources.showStamina or CombatMetronome.SV.Resources.showMagicka or CombatMetronome.SV.Resources.showHealth)
		end,
		getFunc = function() return CombatMetronome.SV.Resources.hideInPVP end,
		setFunc = function(value)
			CombatMetronome.SV.Resources.hideInPVP = value
		end,
	},
	{
		type = "checkbox",
		name = "How does it look?",
		tooltip = "Shows resourcebar at the right of the screen to check your settings. This resourcebar is not movable!",
		warning = "This temporarily disables the Unlock function! Deactivate again to be able to unlock the tracker. This resets, if you leave the menu.",
		default = false,
		disabled = function()
			return not (CombatMetronome.SV.Resources.showUltimate or CombatMetronome.SV.Resources.showStamina or CombatMetronome.SV.Resources.showMagicka or CombatMetronome.SV.Resources.showHealth)
		end,
		getFunc = function() return self.Resources.showSample end,
		setFunc = function(value)
			self.Resources.showSample = value
			if value then
				self.Progressbar.UI.ResourcesPosition("Sample")
				self.Resources.frame:SetHidden(false)
			else
				self.Progressbar.UI.ResourcesPosition("UI")
				self.Progressbar.UI.HiddenStates()
			end
		end,
	},
	{
		type = "checkbox",
		name = "Unlock execute reminder",
		tooltip = "Sets the execute reminder movable and resizeable",
		default = false,
		disabled = function()
			return not CombatMetronome.SV.Resources.showExecuteReminder
		end,
		getFunc = function() return CombatMetronome.SV.Resources.unlockExecuteReminder end,
		setFunc = function(value)
			CombatMetronome.SV.Resources.unlockExecuteReminder = value
			self.Resources.executeFrame:SetUnlocked(value)
			self.Resources.executeFrame:SetHidden(not value)
			self.Resources.executeLabel:SetHidden(not value)
		end,
	},
	{
		type = "header",
		name = "Configuration",
	},
	{
		type = "checkbox",
		name = "Always show own resources",
		tooltip = "Toggle show own resources. If this is off, your resources will only be shown, when targeting units or being in combat",
		disabled = function()
			return not (CombatMetronome.SV.Resources.showUltimate or CombatMetronome.SV.Resources.showStamina or CombatMetronome.SV.Resources.showMagicka or CombatMetronome.SV.Resources.showHealth)
		end,
		getFunc = function() return CombatMetronome.SV.Resources.showResources end,
		setFunc = function(value) CombatMetronome.SV.Resources.showResources = value end,
	},
	{
		type = "checkbox",
		name = "Automatically show execute reminder",
		tooltip = "Shows a little reminder on screen, when using health highlighting or equipping an execute ability and hitting the targets corresponding execute threshold",
		getFunc = function() return CombatMetronome.SV.Resources.showExecuteReminder end,
		setFunc = function(value)
			CombatMetronome.SV.Resources.showExecuteReminder = value
			if value then CombatMetronome:CalculateExecuteThreshold() end
		end,
	},
	{
		type = "dropdown",
		name = "Execute reminder min target difficulty",
		tooltip = "Only shows reminder if target difficulty is higher than selected",
		choices = difficulty,
		default = difficulty[2],
		disabled = function() return not CombatMetronome.SV.Resources.showExecuteReminder end,
		getFunc = function() return difficulty[CombatMetronome.SV.Resources.executeDifficulty] end,
		setFunc = function(value)
			for i, str in ipairs(difficulty) do
				if str == value then
					CombatMetronome.SV.Resources.executeDifficulty = i
					break
				end
			end
		end,
	},
	{
		type = "colorpicker",
		name = "Exectute reminder Color",
		tooltip = "Color of your ultimate label",
		disabled = function()
			return (not CombatMetronome.SV.Resources.showExecuteReminder)
		end,
		getFunc = function() return unpack(CombatMetronome.SV.Resources.executeColor) end,
		setFunc = function(r, g, b, a)
			CombatMetronome.SV.Resources.executeColor = {r, g, b, a}
			CombatMetronome.Resources.executeLabel:SetColor(r,g,b,a)
		end,
	},
	{
		type = "checkbox",
		name = "Show stam/mag when using Coral/MK/Bahsei",
		tooltip = "Will autmatically show you stam/mag when at least one of the sets is active",
		warning = "This will only be available when LibSetDetection is installed",
		disabled = function() return not CombatMetronome.LSD end,
		getFunc = function() return CombatMetronome.SV.Resources.coralBahsei end,
		setFunc = function(value)
			CombatMetronome.SV.Resources.coralBahsei = value
			if value and not CombatMetronome.coralBahseiRegistered then
				self:RegisterCoralBahsei()
			elseif not value and CombatMetronome.coralBahseiRegistered then
				self:UnregisterCoralBahsei()
			end
		end,
	},
	{
		type = "submenu",
		name = "Ultimate",
		controls = {
			{
				type = "checkbox",
				name = "Show Ultimate",
				tooltip = "Toggle show ultimate above cast bar",
				getFunc = function() return CombatMetronome.SV.Resources.showUltimate end,
				setFunc = function(value)
					CombatMetronome.SV.Resources.showUltimate = value
				end,
			},
			{
				type = "slider",
				name = "Ultimate Label Size",
				tooltip = "Set the size of the Ultimate label",
				disabled = function()
					return (not CombatMetronome.SV.Resources.showUltimate)
				end,
				min = 0,
				max = CombatMetronome.SV.Resources.height,
				step = 1,
				decimals = 0,
				default = CombatMetronome.SV.Resources.ultSize,
				getFunc = function() return CombatMetronome.SV.Resources.ultSize end,
				setFunc = function(value)
					CombatMetronome.SV.Resources.ultSize = value
					self.Progressbar.UI.Fonts()
					-- self:BuildUI()
				end,
			},
			{
				type = "colorpicker",
				name = "Ultimate Label Color",
				tooltip = "Color of your ultimate label",
				disabled = function()
					return (not CombatMetronome.SV.Resources.showUltimate)
				end,
				getFunc = function() return unpack(CombatMetronome.SV.Resources.ultColor) end,
				setFunc = function(r, g, b, a)
					CombatMetronome.SV.Resources.ultColor = {r, g, b, a}
					self.Progressbar.UI.LabelColors()
					-- self:BuildUI()
				end,
			},
		},
	},
	{
		type = "submenu",
		name = "|c00cc4eStamina|r",
		controls = {
			{
				type = "checkbox",
				name = "Show Stamina",
				tooltip = "Toggle show stamina above cast bar",
				getFunc = function() return CombatMetronome.SV.Resources.showStamina end,
				setFunc = function(value)
					CombatMetronome.SV.Resources.showStamina = value
					self.Progressbar.UI.Anchors()
				end,
			},
			{
				type = "slider",
				name = "Stamina Label Size",
				tooltip = "Set the size of the Stamina label",
				disabled = function()
					return not (CombatMetronome.SV.Resources.showStamina or CombatMetronome.SV.Resources.coralBahsei)
				end,
				min = 0,
				max = CombatMetronome.SV.Resources.height/2,
				step = 1,
				decimals = 0,
				default = CombatMetronome.SV.Resources.stamSize,
				getFunc = function() return CombatMetronome.SV.Resources.stamSize end,
				setFunc = function(value)
					CombatMetronome.SV.Resources.stamSize = value
					self.Progressbar.UI.Fonts()
					-- self:BuildUI()
				end,
			},
			{
				type = "colorpicker",
				name = "Stamina Label Color",
				tooltip = "Color of your stamina label",
				disabled = function()
					return not (CombatMetronome.SV.Resources.showStamina or CombatMetronome.SV.Resources.coralBahsei)
				end,
				getFunc = function() return unpack(CombatMetronome.SV.Resources.stamColor) end,
				setFunc = function(r, g, b, a)
					CombatMetronome.SV.Resources.stamColor = {r, g, b, a}
					self.Progressbar.UI.LabelColors()
					-- self:BuildUI()
				end,
			},
			{	type = "divider"},
			{
				type = "checkbox",
				name = "Highlight stamina percentage",
				tooltip = "Highlights stamina percentage when in hits a certain threshold",
				getFunc = function() return CombatMetronome.SV.Resources.highlightStam end,
				setFunc = function(value)
					CombatMetronome.SV.Resources.highlightStam = value
				end,
			},
			{
				type = "slider",
				name = "Highlight threshold",
				tooltip = "Set the threshold for stamina highlighting (Set 0% for no highlight)",
				disabled = function()
					return not (CombatMetronome.SV.Resources.highlightStam and CombatMetronome.SV.Resources.coralBahsei)
				end,
				min = 0,
				max = 100,
				step = 1,
				decimals = 0,
				getFunc = function() return CombatMetronome.SV.Resources.stamHighlightThreshold end,
				setFunc = function(value) CombatMetronome.SV.Resources.stamHighlightThreshold = value end,
			},
			{
				type = "colorpicker",
				name = "Stamina Highlight Color",
				tooltip = "Highlighting color of stamina label",
				disabled = function()
					return not (CombatMetronome.SV.Resources.stamHighlightThreshold ~= 0 and CombatMetronome.SV.Resources.highlightStam)
				end,
				getFunc = function() return unpack(CombatMetronome.SV.Resources.stamHighligtColor) end,
				setFunc = function(r, g, b, a)
					CombatMetronome.SV.Resources.stamHighligtColor = {r, g, b, a}
					-- self:BuildUI()
				end,
			},
		},
	},
	{
		type = "submenu",
		name = "|c0055ffMagicka|r",
		controls = {
			{
				type = "checkbox",
				name = "Show Magicka",
				tooltip = "Toggle show magicka above cast bar",
				getFunc = function() return CombatMetronome.SV.Resources.showMagicka end,
				setFunc = function(value)
					CombatMetronome.SV.Resources.showMagicka = value
					self.Progressbar.UI.Anchors()
					-- self.sampleBar.Mag:SetHidden(not value)
				end,
			},
			{
				type = "slider",
				name = "Magicka Label Size",
				tooltip = "Set the size of the Magicka label",
				disabled = function()
					return not (CombatMetronome.SV.Resources.showMagicka or CombatMetronome.SV.Resources.coralBahsei)
				end,
				min = 0,
				max = CombatMetronome.SV.Resources.height/2,
				step = 1,
				decimals = 0,
				default = CombatMetronome.SV.Resources.magSize,
				getFunc = function() return CombatMetronome.SV.Resources.magSize end,
				setFunc = function(value)
					CombatMetronome.SV.Resources.magSize = value
					self.Progressbar.UI.Fonts()
					-- self:BuildUI()
				end,
			},
			{
				type = "colorpicker",
				name = "Magicka Label Color",
				tooltip = "Color of your magicka label",
				disabled = function()
					return not (CombatMetronome.SV.Resources.showMagicka or CombatMetronome.SV.Resources.coralBahsei)
				end,
				getFunc = function() return unpack(CombatMetronome.SV.Resources.magColor) end,
				setFunc = function(r, g, b, a)
					CombatMetronome.SV.Resources.magColor = {r, g, b, a}
					self.Progressbar.UI.LabelColors()
					-- self:BuildUI()
				end,
			},
			{	type = "divider"},
			{
				type = "checkbox",
				name = "Highlight magicka percentage",
				tooltip = "Highlights magicka percentage when in hits a certain threshold",
				getFunc = function() return CombatMetronome.SV.Resources.highlightMag end,
				setFunc = function(value)
					CombatMetronome.SV.Resources.highlightMag = value
				end,
			},
			{
				type = "slider",
				name = "Highlight threshold",
				tooltip = "Set the threshold for magicka highlighting (Set 0% for no highlight)",
				disabled = function()
					return not (CombatMetronome.SV.Resources.highlightMag and CombatMetronome.SV.Resources.coralBahsei)
				end,
				min = 0,
				max = 100,
				step = 1,
				decimals = 0,
				getFunc = function() return CombatMetronome.SV.Resources.magHighlightThreshold end,
				setFunc = function(value) CombatMetronome.SV.Resources.magHighlightThreshold = value end,
			},
			{
				type = "colorpicker",
				name = "Magicka Highlight Color",
				tooltip = "Highlighting color of magicka label",
				disabled = function()
					return not (CombatMetronome.SV.Resources.magHighlightThreshold ~= 0 and CombatMetronome.SV.Resources.highlightMag)
				end,
				getFunc = function() return unpack(CombatMetronome.SV.Resources.magHighligtColor) end,
				setFunc = function(r, g, b, a)
					CombatMetronome.SV.Resources.magHighligtColor = {r, g, b, a}
					-- self:BuildUI()
				end,
			},
		},
	},
	{
		type = "submenu",
		name = "|cc40000Health|r",
		controls = {
			{
				type = "checkbox",
				name = "Show Target Health",
				tooltip = "Toggle show target health above cast bar",
				getFunc = function() return CombatMetronome.SV.Resources.showHealth end,
				setFunc = function(value)
					CombatMetronome.SV.Resources.showHealth = value
				end,
			},
			{
				type = "slider",
				name = "Health Label Size",
				tooltip = "Set the size of the Health label",
				disabled = function()
					return (not CombatMetronome.SV.Resources.showHealth)
				end,
				min = 0,
				max = CombatMetronome.SV.Resources.height,
				step = 1,
				decimals = 0,
				default = CombatMetronome.SV.Resources.healthSize,
				getFunc = function() return CombatMetronome.SV.Resources.healthSize end,
				setFunc = function(value)
					CombatMetronome.SV.Resources.healthSize = value
					self.Progressbar.UI.Fonts()
					-- self:BuildUI()
				end,
			},
			{
				type = "colorpicker",
				name = "Health Label Color",
				tooltip = "Color of target health label",
				disabled = function()
					return (not CombatMetronome.SV.Resources.showHealth)
				end,
				getFunc = function() return unpack(CombatMetronome.SV.Resources.healthColor) end,
				setFunc = function(r, g, b, a)
					CombatMetronome.SV.Resources.healthColor = {r, g, b, a}
					self.Progressbar.UI.LabelColors()
					-- self:BuildUI()
				end,
			},
			{	type = "divider"},
			{
				type = "slider",
				name = "Target Health execute highlight threshold",
				tooltip = "Set the threshold for target health highlighting (Set 0% for no highlight)",
				disabled = function()
					return (not CombatMetronome.SV.Resources.showHealth)
				end,
				min = 0,
				max = 100,
				step = 1,
				decimals = 0,
				getFunc = function() return CombatMetronome.SV.Resources.hpHighlightThreshold end,
				setFunc = function(value)
					CombatMetronome.SV.Resources.hpHighlightThreshold = value
					if CombatMetronome.SV.Resources.showExecuteReminder then
						CombatMetronome:CalculateExecuteThreshold()
					end
				end,
			},
			{
				type = "colorpicker",
				name = "Health Highlight Color",
				tooltip = "Highlighting color of target health label",
				disabled = function()
					return (not (CombatMetronome.SV.Resources.hpHighlightThreshold ~= 0 and CombatMetronome.SV.Resources.showHealth))
				end,
				getFunc = function() return unpack(CombatMetronome.SV.Resources.healthHighligtColor) end,
				setFunc = function(r, g, b, a)
					CombatMetronome.SV.Resources.healthHighligtColor = {r, g, b, a}
					self.Progressbar.UI.LabelColors()
					-- self:BuildUI()
				end,
			},
		},
	},
	{
		type = "checkbox",
		name = "Attach Target Health to reticle",
		tooltip = "Attach Target Health to side of reticle",
		disabled = function()
			return (not CombatMetronome.SV.Resources.showHealth)
		end,
		getFunc = function() return CombatMetronome.SV.Resources.reticleHp end,
		setFunc = function(value) 
			CombatMetronome.SV.Resources.reticleHp = value
			self.Progressbar.UI.Anchors()
			-- self:BuildUI()
		end,
	},
	{
		type = "checkbox",
		name = "Attach Player Mag and Stam to reticle",
		tooltip = "Attach Player Mag and Stam to side of reticle",
		disabled = function()
			return not (CombatMetronome.SV.Resources.showMagicka or CombatMetronome.SV.Resources.showStamina or CombatMetronome.SV.Resources.coralBahsei)
		end,
		getFunc = function() return CombatMetronome.SV.Resources.reticleMagStam end,
		setFunc = function(value) 
			CombatMetronome.SV.Resources.reticleMagStam = value
			self.Progressbar.UI.Anchors()
			--self:BuildUI()
		end,
	},
	{
		type = "checkbox",
		name = "Show resources when targeting guard",
		tooltip = "Show resources when targeting guard",
		getFunc = function() return CombatMetronome.SV.Resources.showResourcesForGuard end,
		setFunc = function(value) CombatMetronome.SV.Resources.showResourcesForGuard = value end,
	},
}

res.panel = LAM:RegisterAddonPanel(self.name.."ResourcesOptions", metadata)
LAM:RegisterOptionControls(self.name.."ResourcesOptions", options)