function CombatMetronome:BuildUI()

	-------------------------
	---- Create Controls ----
	-------------------------
	
	local function CreateControls()
	
		self.Progressbar.frame = self.Progressbar.frame or Util.Controls:NewFrame(self.name.."ProgressbarFrame", "Progressbar")
		self.Progressbar.frame:SetDimensionConstraints(MIN_WIDTH, MIN_HEIGHT, MAX_WIDTH, MAX_HEIGHT)
		self.Progressbar.frame:SetHandler("OnMoveStop", function(...)
			CombatMetronome.SV.Progressbar.xOffset = self.Progressbar.frame:GetLeft()
			CombatMetronome.SV.Progressbar.yOffset = self.Progressbar.frame:GetTop()
			self.Progressbar.UI.Anchors()
			-- self:BuildUI()
		end)
		self.Progressbar.frame:SetHandler("OnResizeStop", function(...)
			CombatMetronome.SV.Progressbar.width = self.Progressbar.frame:GetWidth()
			CombatMetronome.SV.Progressbar.height = self.Progressbar.frame:GetHeight()
			self.Progressbar.UI.Size()
			-- self:BuildUI()
		end)
				
		self.Progressbar.bar = self.Progressbar.bar or Util.Bar:New(self.name.."TimerBar", self.Progressbar.frame)
		self.Progressbar.bar.background:SetEdgeTexture("/esoui/art/miscellaneous/borderedinsettransparent_edgefile.dds", 128, 16, CombatMetronome.SV.Progressbar.height/3)
		
		self.Progressbar.spellIcon = self.Progressbar.spellIcon or WINDOW_MANAGER:CreateControl(self.name.."SpellIcon", self.Progressbar.frame, CT_TEXTURE)
		self.Progressbar.spellIcon:SetDrawLayer(4)
		self.Progressbar.spellIcon:SetDrawTier(2)
		self.Progressbar.spellIconBorder = self.Progressbar.spellIconBorder or WINDOW_MANAGER:CreateControl(self.name.."SpellIconBorder", self.Progressbar.spellIcon, CT_TEXTURE)
		self.Progressbar.spellIconBorder:SetTexture("/esoui/art/actionbar/abilityframe64_up.dds")
		self.Progressbar.spellIconBorder:SetDrawLayer(4)
		self.Progressbar.spellIconBorder:SetDrawTier(2)
	
		self.Progressbar.bar.backgroundTexture = self.Progressbar.bar.backgroundTexture or WINDOW_MANAGER:CreateControl(self.name.."BackgroundTexture", self.Progressbar.frame, CT_STATUSBAR)
		self.Progressbar.bar.backgroundTexture:SetTexture("/esoui/art/unitattributevisualizer/gamepad/gp_attributebar_dynamic_fill_gloss.dds")
		self.Progressbar.bar.backgroundTexture:SetTextureCoords(0, 1, 0.5, 0.36)
		self.Progressbar.bar.backgroundTexture:SetDrawLayer(4)
		self.Progressbar.bar.backgroundTexture:SetDrawTier(2)
		self.Progressbar.bar.borderL = self.Progressbar.bar.borderL or WINDOW_MANAGER:CreateControl(self.name.."SpellBarBorderL", self.Progressbar.frame, CT_TEXTURE)
		self.Progressbar.bar.borderL:SetTexture("/esoui/art/unitframes/playercastbar_inset_left.dds")
		self.Progressbar.bar.borderL:SetDrawLayer(2)
		self.Progressbar.bar.borderL:SetDrawTier(1)
		self.Progressbar.bar.borderL:SetDesaturation(1)
		self.Progressbar.bar.borderR = self.Progressbar.bar.borderR or WINDOW_MANAGER:CreateControl(self.name.."SpellBarBorderR", self.Progressbar.frame, CT_TEXTURE)
		self.Progressbar.bar.borderR:SetTexture("/esoui/art/unitframes/playercastbar_inset_right.dds")
		self.Progressbar.bar.borderR:SetDrawLayer(2)
		self.Progressbar.bar.borderR:SetDrawTier(1)
		self.Progressbar.bar.borderR:SetDesaturation(1)

		self.Progressbar.spellLabel = self.Progressbar.spellLabel or WINDOW_MANAGER:CreateControl(self.name.."SpellLabel", self.Progressbar.frame, CT_LABEL)
		self.Progressbar.spellLabel:SetColor(1, 1, 1, 1)
		self.Progressbar.spellLabel:SetText("")
		self.Progressbar.spellLabel:SetDrawLayer(4)
		self.Progressbar.spellLabel:SetDrawTier(2)
		
		self.Progressbar.timeLabel = self.Progressbar.timeLabel or WINDOW_MANAGER:CreateControl(self.name.."TimeLabel", self.Progressbar.frame, CT_LABEL)
		self.Progressbar.timeLabel:SetColor(1, 1, 1, 1)
		self.Progressbar.timeLabel:SetText("")
		self.Progressbar.timeLabel:SetDrawLayer(4)
		self.Progressbar.timeLabel:SetDrawTier(2)
	end
	
	local function FadeScenes(scene)
		local fragment = ZO_HUDFadeSceneFragment:New(CombatMetronome.Progressbar.frame)
		if scene == "Sample" then
			SCENE_MANAGER:GetScene("gameMenuInGame"):AddFragment(fragment)
		elseif scene == "NoSample" then
			SCENE_MANAGER:GetScene("gameMenuInGame"):RemoveFragment(fragment)
		elseif scene == "NoUI" then
			SCENE_MANAGER:GetScene("hud"):RemoveFragment(fragment)
			SCENE_MANAGER:GetScene("hudui"):RemoveFragment(fragment)
		elseif scene == "UI" then
			SCENE_MANAGER:GetScene("hud"):AddFragment(fragment)
			SCENE_MANAGER:GetScene("hudui"):AddFragment(fragment)
		end
	end
	
	local function Position(value)
		self.Progressbar.frame:ClearAnchors()
		if value == "UI" then
			self.Progressbar.frame:SetAnchor(TOPLEFT, GuiRoot, TOPLEFT, CombatMetronome.SV.Progressbar.xOffset, CombatMetronome.SV.Progressbar.yOffset)
		elseif value == "Sample" then
			self.Progressbar.frame:SetAnchor(RIGHT, GuiRoot, RIGHT, -GuiRoot:GetWidth()/8, -GuiRoot:GetHeight()/6)
		end
	end
	
	-- local function ResourcesPosition(value)
		-- self.Resources.frame:ClearAnchors()
		-- if value == "UI" and CombatMetronome.SV.Resources.anchorResourcesToProgressbar then
			-- self.Resources.frame:SetAnchor(BOTTOM, self.Progressbar.frame, TOP, 0, 0)
		-- elseif value == "UI" and not CombatMetronome.SV.Resources.anchorResourcesToProgressbar then
			-- self.Resources.frame:SetAnchor(TOPLEFT, GuiRoot, TOPLEFT, CombatMetronome.SV.Resources.xOffset, CombatMetronome.SV.Resources.yOffset)
		-- elseif value == "Sample" and not CombatMetronome.SV.Resources.anchorResourcesToProgressbar then
			-- self.Resources.frame:SetAnchor(RIGHT, GuiRoot, RIGHT, -GuiRoot:GetWidth()/8, 0)
		-- elseif value == "Sample" and CombatMetronome.SV.Resources.anchorResourcesToProgressbar then
			-- self.Resources.frame:SetAnchor(RIGHT, GuiRoot, RIGHT, -GuiRoot:GetWidth()/8, -GuiRoot:GetHeight()/6 - CombatMetronome.SV.Progressbar.height - CombatMetronome.SV.Resources.height/2)
		-- end
	-- end
		
	local function Fonts()
		self.Progressbar.timeLabel:SetFont(Util.Text.getFontString(tostring("$("..CombatMetronome.SV.Progressbar.labelFont..")"), CombatMetronome.SV.Progressbar.spellSize, CombatMetronome.SV.Progressbar.fontStyle))
		self.Progressbar.spellLabel:SetFont(Util.Text.getFontString(tostring("$("..CombatMetronome.SV.Progressbar.labelFont..")"), CombatMetronome.SV.Progressbar.spellSize, CombatMetronome.SV.Progressbar.fontStyle))
	end
		
	-- local function HiddenStates()
		-- if self.Resources.showSample then
			-- self.Resources.magLabel:SetHidden(not self.SV.Resources.showMagicka)
			-- self.Resources.stamLabel:SetHidden(not self.SV.Resources.showStamina)
			-- self.Resources.ultLabel:SetHidden(not self.SV.Resources.showUltimate)
			-- self.Resources.hpLabel:SetHidden(not self.SV.Resources.showHealth)
		-- else
			-- self.Resources.magLabel:SetHidden(true)
			-- self.Resources.stamLabel:SetHidden(true)
			-- self.Resources.ultLabel:SetHidden(true)
			-- self.Resources.hpLabel:SetHidden(true)
		-- end
		-- if self.Progressbar.showSample then
			-- self.Progressbar.bar:SetHidden(false)
			-- self.Progressbar.timeLabel:SetHidden(not self.SV.Progressbar.showTimeRemaining)
			-- self.Progressbar.spellLabel:SetHidden(not self.SV.Progressbar.showSpell)
			-- self.Progressbar.bar.backgroundTexture:SetHidden(not CombatMetronome.SV.Progressbar.makeItFancy)
			-- self.Progressbar.bar.borderL:SetHidden(not CombatMetronome.SV.Progressbar.makeItFancy)
			-- self.Progressbar.bar.borderR:SetHidden(not CombatMetronome.SV.Progressbar.makeItFancy)
			-- local edgecolor = CombatMetronome.SV.Progressbar.makeItFancy and {1,1,1,1} or {1,1,1,0}
			-- self.Progressbar.bar.background:SetEdgeColor(unpack(edgecolor))
			-- self.Progressbar.spellIcon:SetHidden(not self.SV.Progressbar.showSpell)
			-- self.Progressbar.spellIconBorder:SetHidden(not self.SV.Progressbar.showSpell)
		-- else
			-- self.Progressbar.bar:SetHidden(not CombatMetronome.SV.Progressbar.dontHide)
			-- self.Progressbar.timeLabel:SetHidden(true)
			-- self.Progressbar.spellLabel:SetHidden(true)
			-- self.Progressbar.bar.backgroundTexture:SetHidden(not (CombatMetronome.SV.Progressbar.makeItFancy and CombatMetronome.SV.Progressbar.dontHide))
			-- self.Progressbar.bar.borderL:SetHidden(not (CombatMetronome.SV.Progressbar.makeItFancy and CombatMetronome.SV.Progressbar.dontHide))
			-- self.Progressbar.bar.borderR:SetHidden(not (CombatMetronome.SV.Progressbar.makeItFancy and CombatMetronome.SV.Progressbar.dontHide))
			-- local edgecolor = CombatMetronome.SV.Progressbar.makeItFancy and {1,1,1,1} or {1,1,1,0}
			-- self.Progressbar.bar.background:SetEdgeColor(unpack(edgecolor))
			-- self.Progressbar.spellIcon:SetHidden(true)
			-- self.Progressbar.spellIconBorder:SetHidden(true)
		-- end
	-- end
	
	local function Anchors()
		self.Progressbar.timeLabel:ClearAnchors()
		self.Progressbar.bar.backgroundTexture:ClearAnchors()
		self.Progressbar.spellIcon:ClearAnchors()
		self.Progressbar.spellIconBorder:ClearAnchors()
		self.Progressbar.spellIconBorder:SetAnchor(CENTER, self.Progressbar.spellIcon, CENTER, 0, 0)
		self.Progressbar.bar.borderR:ClearAnchors()
		self.Progressbar.bar.borderR:SetAnchor(RIGHT, self.Progressbar.bar.background, RIGHT, 0, 0)
		self.Progressbar.bar.borderL:ClearAnchors()
		self.Progressbar.bar.borderL:SetAnchor(LEFT, self.Progressbar.bar.background, LEFT, 0, 0)
		self.Progressbar.spellLabel:ClearAnchors()
		self.Progressbar.spellLabel:SetAnchor(CENTER, self.Progressbar.frame, CENTER, 0, 0)
		self.Progressbar.bar.background:ClearAnchors()
		self.Progressbar.bar.background:SetAnchor(CENTER, self.Progressbar.frame, CENTER, 0, 0)
		if CombatMetronome.SV.Progressbar.barAlign == "Right" then
			self.Progressbar.timeLabel:SetAnchor(LEFT, self.Progressbar.frame, LEFT, (CombatMetronome.SV.Progressbar.height/5), 0)
			self.Progressbar.bar.backgroundTexture:SetAnchor(RIGHT, self.Progressbar.frame, RIGHT, 0, 0)
			self.Progressbar.spellIcon:SetAnchor(LEFT, self.Progressbar.frame, RIGHT, (CombatMetronome.SV.Progressbar.height/10), 0)
			self.Progressbar.bar.align = RIGHT
		elseif CombatMetronome.SV.Progressbar.barAlign == "Left" then
			self.Progressbar.bar.backgroundTexture:SetAnchor(LEFT, self.Progressbar.frame, LEFT, 0, 0)
			self.Progressbar.timeLabel:SetAnchor(RIGHT, self.Progressbar.frame, RIGHT, -(CombatMetronome.SV.Progressbar.height/5), 0) 
			self.Progressbar.spellIcon:SetAnchor(RIGHT, self.Progressbar.frame, LEFT, -(CombatMetronome.SV.Progressbar.height/10), 0)
			self.Progressbar.bar.align = LEFT
		else
			self.Progressbar.bar.backgroundTexture:SetAnchor(CENTER, self.Progressbar.frame, CENTER, 0, 0)
			self.Progressbar.timeLabel:SetAnchor(RIGHT, self.Progressbar.frame, RIGHT, -(CombatMetronome.SV.Progressbar.height/5), 0) 
			self.Progressbar.spellIcon:SetAnchor(RIGHT, self.Progressbar.frame, LEFT, -(CombatMetronome.SV.Progressbar.height/10), 0)
			self.Progressbar.bar.align = CENTER
		end
		
	end
	
	local function Size()
		self.Progressbar.frame:SetDimensions(CombatMetronome.SV.Progressbar.width, CombatMetronome.SV.Progressbar.height)
		self.Progressbar.bar.background:SetDimensions(CombatMetronome.SV.Progressbar.width, CombatMetronome.SV.Progressbar.height)
		self.Progressbar.bar.borderR:SetDimensions(CombatMetronome.SV.Progressbar.width/2, CombatMetronome.SV.Progressbar.height)
		self.Progressbar.bar.borderL:SetDimensions(CombatMetronome.SV.Progressbar.width/2, CombatMetronome.SV.Progressbar.height)
		self.Progressbar.bar.backgroundTexture:SetDimensions(CombatMetronome.SV.Progressbar.width, CombatMetronome.SV.Progressbar.height)
		self.Progressbar.spellIconBorder:SetDimensions(CombatMetronome.SV.Progressbar.height, CombatMetronome.SV.Progressbar.height)
		self.Progressbar.spellIcon:SetDimensions(CombatMetronome.SV.Progressbar.height, CombatMetronome.SV.Progressbar.height)
		if CombatMetronome.SV.Resources.anchorResourcesToProgressbar then
			CombatMetronome.SV.Resources.width = CombatMetronome.SV.Progressbar.width
			CombatMetronome.SV.Resources.height = 50
		end
		self.Resources.frame:SetDimensions(CombatMetronome.SV.Resources.width, CombatMetronome.SV.Resources.height)
		Anchors()
	end
	
	local function BarColors()
		self.Progressbar.bar.background:SetCenterColor(unpack(CombatMetronome.SV.Progressbar.backgroundColor))
		local edgecolor = CombatMetronome.SV.Progressbar.makeItFancy and {1,1,1,1} or {1,1,1,0}
		self.Progressbar.bar.background:SetEdgeColor(unpack(edgecolor))
		self.Progressbar.bar:UpdateSegment(1, {
			color = CombatMetronome.SV.Progressbar.pingColor,
		})
		self.Progressbar.bar:UpdateSegment(2, {
			color = CombatMetronome.SV.Progressbar.progressColor,
			clip = true,
		})
	end
		
	SCENE_MANAGER:RegisterCallback("SceneStateChanged", function(scene, newState)
		if scene:GetName() == "gameMenuInGame" and newState == "hiding" then
			if self.Progressbar.showSample then
				--if CombatMetronome.SV.debug.enabled then CombatMetronome.debug:Print("should've changed visibility on sampleBar") end
				self.Progressbar.showSample = false
				Position("UI")
				HiddenStates()
			end
			if self.Resources.showSample then
				self.Resources.showSample = false
				ResourcesPosition("UI")
				HiddenStates()
			end
		end
	end)
	
	CreateControls()
	Position()
	Size()
	Anchors()
	BarColors()
	Fonts()
	LabelColors()
	HiddenStates()
	Position("UI")
	ResourcesPosition("UI")
	
	return {
		Fonts = Fonts,
		LabelColors = LabelColors,
		HiddenStates = HiddenStates,
		Anchors = Anchors,
		Size = Size,
		BarColors = BarColors,
		CreateControls = CreateControls,
		FadeScenes = FadeScenes,
		Position = Position,
		ResourcesPosition = ResourcesPosition,
	}
		
end