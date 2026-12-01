function StackTracker:BuildUI(skill)
	local attributes = self.SKILL_ATTRIBUTES[skill]
	local sv = CombatMetronome.SV.StackTracker[skill]
	local isUnlocked = CombatMetronome.SV.StackTracker.isUnlocked
	local size = sv.indicatorSize
	local distance = size/5
	local multiplier = attributes.multiplier or 1
	
	------------------------------
	---- Build TopLevelWindow ----
	------------------------------
	
	-- if not stacksWindow then
		-- local stacksWindow = Util.Controls:NewFrame(self.name..skill.."StackTrackerWindow")
		local stacksWindow = WINDOW_MANAGER:CreateTopLevelWindow(self.name..skill.."StackTrackerWindow")
		stacksWindow:SetHandler( "OnMoveStop", function(...)
			sv.xOffset = stacksWindow:GetLeft()
			sv.yOffset = stacksWindow:GetTop()
		end)
		stacksWindow:SetDimensions((size*attributes.iMax+distance*(attributes.iMax-1)), size*multiplier)
		stacksWindow:SetMouseEnabled(true)
		stacksWindow:SetMovable(sv.isUnlocked)
		stacksWindow:SetClampedToScreen(true)
		stacksWindow:SetHidden(true)
		-- stacksWindow:SetDrawTier(DT_HIGH)
	-- end
		
	local function Position(value)
		stacksWindow:ClearAnchors()
		if value == "UI" then
			stacksWindow:SetAnchor(TOPLEFT, GuiRoot, TOPLEFT, sv.xOffset, sv.yOffset)
		-- elseif value == "Sample" then
			-- stacksWindow:SetAnchor(RIGHT, GuiRoot, RIGHT, -GuiRoot:GetWidth()/8, GuiRoot:GetHeight()/6)
		end
	end
		
	-----------------------------
	---- Generate Indicators ----
	-----------------------------
	
	local indicator = {}

	local function GetIndicator(i)
	
	-----------------------------
	---- Build new indicator ----
	-----------------------------
		
		local stackIndicator = WINDOW_MANAGER:CreateControl(self.name..skill.."StackIndicator"..tostring(i), stacksWindow, CT_CONTROL)
	
		local icon = WINDOW_MANAGER:CreateControl(self.name..skill.."StackIcon"..tostring(i), stackIndicator, CT_TEXTURE)
		icon:ClearAnchors() 
		icon:SetAnchor(TOPLEFT, stackIndicator, TOPLEFT, 0, 0) 
		icon:SetDesaturation(0.1)
	
		local frame = WINDOW_MANAGER:CreateControl(self.name..skill.."StackFrame"..tostring(i), stackIndicator, CT_TEXTURE)
		frame:ClearAnchors()
		frame:SetAnchor(TOPLEFT, stackIndicator, TOPLEFT, 0, 0)
		-- frame:SetTexture("esoui/art/champion/actionbar/champion_bar_slot_frame_disabled.dds")
		frame:SetTexture("/esoui/art/actionbar/abilityframe64_up.dds")
	
		local highlight = WINDOW_MANAGER:CreateControl(self.name..skill.."StackHighlight"..tostring(i), stackIndicator, CT_TEXTURE)
		highlight:ClearAnchors()
		highlight:SetAnchor(TOPLEFT, stackIndicator, TOPLEFT, 0, 0)
		highlight:SetDesaturation(0.4)
		highlight:SetTexture("/esoui/art/actionbar/actionslot_toggledon.dds")
		highlight:SetColor(unpack(attributes.highlight))
		
		local highlightAnimation = WINDOW_MANAGER:CreateControl(self.name..skill.."StackHighlightAnimation"..tostring(i), stackIndicator, CT_TEXTURE)
		highlightAnimation:ClearAnchors()
		highlightAnimation:SetTexture("/esoui/art/actionbar/abilityhighlight_mage_med.dds")
		highlightAnimation:SetDrawTier(DT_HIGH)
		highlightAnimation:SetColor(unpack(attributes.highlightAnimation))
		
		local highlightAnimationTimeline = ANIMATION_MANAGER:CreateTimelineFromVirtual("StackReadyLoop", highlightAnimation)
		highlightAnimation:SetHidden(true)
		
	------------------------------
	---- Highlighting Handler ----
	------------------------------
		
		local function Activate()
			icon:SetColor(1,1,1,0.8)
			highlight:SetAlpha(0.8)
		end

		local function Deactivate()
			icon:SetColor(0.1,0.1,0.1,0.7)
			highlight:SetAlpha(0)
		end
		
		local function Animate()
			--if CombatMetronome.SV.debug.enabled then CombatMetronome.debug:Print(tostring(highlightAnimationTimeline:GetDuration())) end
			-- highlightAnimation:SetHidden(false)
			highlightAnimationTimeline:PlayFromStart()
			--if CombatMetronome.SV.debug.enabled then CombatMetronome.debug:Print("Animation should've started") end
		end
		
		local function StopAnimation()
			highlightAnimationTimeline:Stop()
			-- highlightAnimation:SetHidden(true)
			--if CombatMetronome.SV.debug.enabled then CombatMetronome.debug:Print("Animation should've stopped") end
		end
		
		local function SetAnimationHidden(value)
			highlightAnimation:SetHidden(value)
		end
		
		local controls = {
		stackIndicator = stackIndicator,
		frame = frame,
		icon = icon,
		highlight = highlight,
		highlightAnimation = highlightAnimation,
		highlightAnimationTimeline = highlightAnimationTimeline,
		}
		return {
		stacksWindow = stacksWindow,
		controls = controls,
		Activate = Activate,
		Deactivate = Deactivate,
		Animate = Animate,
		StopAnimation = StopAnimation,
		SetAnimationHidden = SetAnimationHidden,
		}
	end

	for i =1,attributes.iMax*multiplier do 
		indicator[i] = GetIndicator(i)
	end
	
		------------------------
		---- Timer Controls ----
		------------------------
		
	local function CreateTimerControls()
		local windowWidth = stacksWindow:GetWidth()
		local timer = WINDOW_MANAGER:CreateControl(self.name..skill.."BuffTimer", stacksWindow, CT_LABEL)
		timer:SetDrawTier(DT_HIGH)
		timer:SetColor(unpack(attributes.highlight))
		timer:SetAlpha(1)
		timer:SetFont(Util.Text.getFontString(tostring("$(BOLD_FONT)"), size*multiplier, "outline"))
		timer:SetHidden(not (isUnlocked and sv.showTimer))
		timer:SetText("2.5s")
		
		local timerBarBackdrop = WINDOW_MANAGER:CreateControl(self.name..skill.."TimerBarBackdrop", stacksWindow, CT_BACKDROP)
		timerBarBackdrop:SetDrawTier(DT_HIGH)
		timerBarBackdrop:SetCenterColor(0.06, 0.06, 0.06, 0.7)
		timerBarBackdrop:SetEdgeTexture("/esoui/art/miscellaneous/borderedinsettransparent_edgefile.dds", 128, 16, size/2)
		timerBarBackdrop:SetHidden(not (isUnlocked and sv.showTimerBar))
		
		local timerBar = WINDOW_MANAGER:CreateControl(self.name..skill.."TimerBar", stacksWindow, CT_STATUSBAR)
		timerBar:SetDrawTier(DT_HIGH)
		local r,g,b,a = unpack(attributes.highlight)
		timerBar:SetColor(r,g,b,0.35)
		timerBar:SetHidden(not (isUnlocked and sv.showTimerBar))
		timerBar:SetValue(0.5)
		
		local timerBarGloss = WINDOW_MANAGER:CreateControl(self.name..skill.."TimerBarGloss", timerBar, CT_TEXTURE)
		timerBarGloss:SetDrawTier(DT_HIGH)
		timerBarGloss:SetAlpha(0.9)
		timerBarGloss:SetTexture("/esoui/art/unitattributevisualizer/gamepad/gp_attributebar_dynamic_fill_gloss.dds")
		timerBarGloss:SetTextureCoords(0, 1, 0.5, 0.36)
		timerBarGloss:SetHidden(not (isUnlocked and sv.showTimerBar))
		
		local timerBarTimer = WINDOW_MANAGER:CreateControl(self.name..skill.."TimerBarTimer", timerBar, CT_LABEL)
		timerBarTimer:SetDrawTier(DT_HIGH)
		timerBarTimer:SetAlpha(1)
		timerBarTimer:SetFont(Util.Text.getFontString(tostring("$(BOLD_FONT)"), size*0.7, "outline"))
		timerBarTimer:SetHidden(not isUnlocked and sv.showTimer)
		timerBarTimer:SetText("2.5s")
				
		local function TimerBarOrientation(orientation)
			timerBar:ClearAnchors()
			if orientation == "LEFT" then
				timerBar:SetAnchor(LEFT, timerBarBackdrop, LEFT, size*0.075, 0)
			else
				timerBar:SetAnchor(RIGHT, timerBarBackdrop, RIGHT, -size*0.075, 0)
			end
		end
		
		local function TimerBarAnchors()
			timer:ClearAnchors()
			timer:SetAnchor(LEFT, stacksWindow, RIGHT, 2*distance, 0)
			timerBarBackdrop:ClearAnchors()
			timerBarBackdrop:SetAnchor(TOP, stacksWindow, BOTTOM, 0, distance*multiplier)
			timerBarGloss:SetAnchorFill(timerBar)
			timerBarTimer:ClearAnchors()
			timerBarTimer:SetAnchor(CENTER, timerBarBackdrop, CENTER, 0, 0)
			TimerBarOrientation(sv.timerBarOrientation)
		end
				
		return {
		stacksWindow = stacksWindow,
		timer = timer,
		timerBar = timerBar,
		timerBarGloss = timerBarGloss,
		timerBarBackdrop = timerBarBackdrop,
		timerBarTimer = timerBarTimer,
		TimerBarOrientation = TimerBarOrientation,
		TimerBarAnchors = TimerBarAnchors,
		}
	end
	
	local tracker = ZO_HUDFadeSceneFragment:New(stacksWindow) 
	local function FadeScenes(value)
		if value == "UI" then
			SCENE_MANAGER:GetScene("hud"):AddFragment(tracker)
			SCENE_MANAGER:GetScene("hudui"):AddFragment(tracker)
		elseif value == "NoUI" then
			SCENE_MANAGER:GetScene("hud"):RemoveFragment(tracker)
			SCENE_MANAGER:GetScene("hudui"):RemoveFragment(tracker)
		elseif value == "Sample" then
			SCENE_MANAGER:GetScene("gameMenuInGame"):AddFragment(tracker)
		elseif value == "NoSample" then
			SCENE_MANAGER:GetScene("gameMenuInGame"):RemoveFragment(tracker)
		end
	end
		
	if attributes.duration then
		local timerControls = CreateTimerControls()
		indicator.timer = timerControls.timer
		indicator.timerBar = timerControls.timerBar
		indicator.timerBarGloss = timerControls.timerBarGloss
		indicator.timerBarBackdrop = timerControls.timerBarBackdrop
		indicator.timerBarTimer = timerControls.timerBarTimer
		indicator.TimerBarOrientation = timerControls.TimerBarOrientation
		indicator.TimerBarAnchors = timerControls.TimerBarAnchors
	end
	
	-----------------------
	---- Changing Size ----
	-----------------------
	
	local function ApplySize(size)
		local dis = size/5
		stacksWindow:SetDimensions((size*attributes.iMax+dis*(attributes.iMax-1)), size*multiplier)
		
		for i=1,attributes.iMax*multiplier do 
			indicator[i].controls.frame:SetDimensions(size,size)
			indicator[i].controls.highlight:SetDimensions(size,size)
			indicator[i].controls.icon:SetDimensions(size,size)
			indicator[i].controls.highlightAnimation:SetAnchor(TOPLEFT, stackIdicator, TOPLEFT, math.floor(size/20), math.floor(size/20))
			indicator[i].controls.highlightAnimation:SetAnchor(BOTTOMRIGHT, stackIndicator, BOTTOMRIGHT, size-math.floor(size/20), size-math.floor(size/20))
			
			-- Applying correct distances
			
			if i <= attributes.iMax then
				local xOffset = (i-1)*(size+dis)
				indicator[i].controls.stackIndicator:ClearAnchors()
				indicator[i].controls.stackIndicator:SetAnchor(TOPLEFT, stacksWindow, TOPLEFT, xOffset, 0)
			else
				local xOffset = (i-attributes.iMax-1)*(size+dis)
				indicator[i].controls.stackIndicator:ClearAnchors()
				indicator[i].controls.stackIndicator:SetAnchor(TOPLEFT, stacksWindow, TOPLEFT, xOffset, size+dis)
			end
		end
		
			-- Timer Controls
			
		if indicator.timer then
			local width = stacksWindow:GetWidth()
			indicator.timer:SetDimensions(size*multiplier*1.5, size*multiplier)
			indicator.timer:SetFont(Util.Text.getFontString(tostring("$(BOLD_FONT)"), size*multiplier, "outline"))
			indicator.timerBar:SetDimensions(width-size*0.15, size*0.85)
			indicator.timerBarBackdrop:SetDimensions(width, size)
			indicator.timerBarBackdrop:SetEdgeTexture("/esoui/art/miscellaneous/borderedinsettransparent_edgefile.dds", 128, 16, size/2)
			indicator.timerBarTimer:SetFont(Util.Text.getFontString(tostring("$(BOLD_FONT)"), size*0.7, "outline"))
			-- indicator.timerBarFrame:SetDimensions(stacksWindow:GetWidth(), size)
			
			indicator.TimerBarAnchors()
		end
	end
	indicator.ApplySize = ApplySize
	
	-- local function ApplyDistance(distance, size) 
		-- for i=1,attributes.iMax*multiplier do
			-- if i <= attributes.iMax then
				-- local xOffset = (i-1)*(size+distance)
				-- indicator[i].controls.stackIndicator:ClearAnchors()
				-- indicator[i].controls.stackIndicator:SetAnchor(TOPLEFT, stacksWindow, TOPLEFT, xOffset, 0)
			-- else
				-- local xOffset = (i-attributes.iMax-1)*(size+distance)
				-- indicator[i].controls.stackIndicator:ClearAnchors()
				-- indicator[i].controls.stackIndicator:SetAnchor(TOPLEFT, stacksWindow, TOPLEFT, xOffset, size+distance)
			-- end
		-- end
	-- end
	-- indicator.ApplyDistance = ApplyDistance
	
	local function ApplyIcon()
		if skill == "GF" then
			attributes.graphic = attributes.icon[Util.Stacks.morphs.GF]
		elseif skill == "FS" then
			attributes.graphic = attributes.icon[Util.Stacks.morphs.FS]
		end
		for i=1,attributes.iMax*multiplier do
			indicator[i].controls.icon:SetTexture(attributes.graphic)
		end
	end
	indicator.ApplyIcon = ApplyIcon
	
	local function ApplyAlpha()
		for i=1,attributes.iMax*multiplier do 
			indicator[i].controls.frame:SetAlpha(sv.alpha)
			indicator[i].controls.highlight:SetAlpha(sv.alpha*0.2)
			indicator[i].controls.icon:SetAlpha(sv.alpha)
			indicator[i].controls.highlightAnimation:SetAlpha(sv.alpha*0.8)
		end
		if indicator.timer then
			indicator.timer:SetAlpha(sv.alpha)
			indicator.timerBar:SetAlpha(sv.alpha)
			indicator.timerBarBackdrop:SetAlpha(sv.alpha)
			indicator.timerBarGloss:SetAlpha(sv.alpha)
			indicator.timerBarTimer:SetAlpha(sv.alpha)
		end
	end
	indicator.ApplyAlpha = ApplyAlpha
	
	local function Hide(value)
		for i=1,attributes.iMax*multiplier do 
			indicator[i].controls.stackIndicator:SetHidden(value)
			indicator[i].controls.icon:SetHidden(value)
			indicator[i].controls.frame:SetHidden(value)
			indicator[i].controls.highlight:SetHidden(value)
		end
		if indicator.timer then
			-- local hideTimer = value or ((CombatMetronome.StackTracker.timers and CombatMetronome.StackTracker.timers[skill] == nil) and not sv.isUnlocked)
			indicator.timer:SetHidden(value or not sv.showTimer or (CombatMetronome.StackTracker.stacks[skill] == 0 and not isUnlocked))
			indicator.timerBar:SetHidden(value or not sv.showTimerBar or (CombatMetronome.StackTracker.stacks[skill] == 0 and not isUnlocked))
			indicator.timerBarGloss:SetHidden(value or not sv.showTimerBar or (CombatMetronome.StackTracker.stacks[skill] == 0 and not isUnlocked))
			indicator.timerBarBackdrop:SetHidden(value or not sv.showTimerBar or (CombatMetronome.StackTracker.stacks[skill] == 0 and not isUnlocked))
			indicator.timerBarTimer:SetHidden(value or not sv.showTimerBar or sv.showTimer or (CombatMetronome.StackTracker.stacks[skill] == 0 and not isUnlocked))
		end
	end
	
	Position("UI")
	
	SCENE_MANAGER:RegisterCallback("SceneStateChanged", function(scene, newState)
		if scene:GetName() == "gameMenuInGame" and newState == "hiding" and self.showSampleTracker then
			self.showSampleTracker = false
			Position("UI")
			FadeScenes("NoSample")
		end
	end)

	return {
	stacksWindow = stacksWindow,
	indicator = indicator,
	FadeScenes = FadeScenes,
	Position = Position,
	Hide = Hide,
	}
end