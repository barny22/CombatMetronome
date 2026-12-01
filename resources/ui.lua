CombatMetronome = CombatMetronome or {Resources = {}, SV = {Resources = {}}}
local cm = CombatMetronome
local res = cm.Resources
local sv = cm.SV.Resources

local wm = WINDOW_MANAGER

-- local MIN_WIDTH = 50
-- local MAX_WIDTH = GuiRoot:GetWidth()
-- local MIN_HEIGHT = 10
-- local MAX_HEIGHT = GuiRoot:GetHeight()

function res:CreateControls()
	-------------------------
	---- Resource Labels ----
	-------------------------
	
	if not self.frame then
		self.frame = wm:CreateTopLevelWindow(cm.name.."ResourcesFrame")
		-- self.frame:SetDimensionConstraints(MIN_WIDTH, MIN_HEIGHT, MAX_WIDTH, MAX_HEIGHT)
		self.frame:SetHandler("OnMoveStop", function(...)
			sv.xOffset = self.frame:GetLeft()
			sv.yOffset = self.frame:GetTop()
		end)
		self.frame:SetHandler("OnResizeStop", function(...)
			sv.width = self.frame:GetWidth()
			sv.height = self.frame:GetHeight()
		end)

		self.ultLabel = wm:CreateControl(cm.name.."UltLabel", self.frame, CT_LABEL)
		self.ultLabel:SetText("")

		self.stamLabel = wm:CreateControl(cm.name.."StamLabel", self.frame, CT_LABEL)
		self.stamLabel:SetText("")

		self.magLabel = wm:CreateControl(cm.name.."MagLabel", self.frame, CT_LABEL)
		self.magLabel:SetText("")

		self.hpLabel = wm:CreateControl(cm.name.."HPLabel", self.frame, CT_LABEL)
		self.hpLabel:SetText("")
	end
	
	--------------------------
	---- Execute Reminder ----
	--------------------------
	
	if not self.executeFrame then
		self.executeFrame = wm:CreateTopLevelWindow(cm.name.."ExecuteFrame", "")
		self.executeFrame:ClearAnchors()
		self.executeFrame:SetAnchor(TOPLEFT, GuiRoot, TOPLEFT, sv.executeX, sv.executeY)
		self.executeFrame:SetUnlocked(sv.unlockExecuteReminder)
		self.executeFrame:SetHidden(not sv.unlockExecuteReminder)
		self.executeFrame:SetWidth(sv.executeWidth)
		self.executeFrame:SetHeight(sv.executeHeight)
		-- self.executeFrame:SetDimensionConstraints(MIN_WIDTH, MIN_HEIGHT, MAX_WIDTH, MAX_HEIGHT)
		self.executeFrame:SetDimensions(sv.executeWidth, sv.executeHeight)
		self.executeFrame:SetHandler("OnMoveStop", function(...)
			sv.executeX = self.executeFrame:GetLeft()
			sv.executeY = self.executeFrame:GetTop()
		end)
		self.executeFrame:SetHandler("OnResizeStop", function(...)
			sv.executeHeight = self.executeFrame:GetHeight()
			self.executeLabel:SetFont(cm.getFontString(sv.executeHeight))
			sv.executeWidth = self.executeLabel:GetWidth()
			self.executeLabel:ClearAnchors()
			self.executeLabel:SetAnchor(TOPLEFT, self.executeFrame, TOPLEFT, 0, -sv.executeHeight/10)
		end)
		self.executeLabel = self.executeLabel or WINDOW_MANAGER:CreateControl(cm.name.."ExecuteLabel", self.executeFrame, CT_LABEL)
		self.executeLabel:SetText("EXECUTE!")
		self.executeLabel:ClearAnchors()
		self.executeLabel:SetAnchor(TOPLEFT, self.executeFrame, TOPLEFT, 0, -sv.executeHeight/10)
		self.executeLabel:SetHidden(not sv.unlockExecuteReminder)
	end
	
	--------------------
	---- FadeScenes ----
	--------------------
	
	local fragment = ZO_HUDFadeSceneFragment:New(self.frame)
	SCENE_MANAGER:GetScene("hud"):AddFragment(fragment)
	SCENE_MANAGER:GetScene("hudui"):AddFragment(fragment)
end
	
function res:ApplyAnchors()
	if not self.frame then return end
	
	self.hpLabel:ClearAnchors()
	if sv.reticleHp then
		self.hpLabel:SetAnchor(LEFT, GuiRoot, CENTER, 40, 0)
	else
		self.hpLabel:SetAnchor(BOTTOMRIGHT, self.frame, BOTTOMRIGHT, 0, 0)
	end
	self.magLabel:ClearAnchors()
	self.stamLabel:ClearAnchors()
	local magActive, stamActive
	magActive = sv.showMagicka or (sv.coralBahsei and self.bahseiActive)
	stamActive = sv.showStamina or (sv.coralBahsei and self.coralActive)
	if sv.reticleMagStam then
		if magActive and (not stamActive) then
			self.magLabel:SetAnchor(RIGHT, GuiRoot, CENTER, -40, 0)
		elseif stamActive and (not magActive) then
			self.stamLabel:SetAnchor(RIGHT, GuiRoot, CENTER, -40, 0)
		else
			self.magLabel:SetAnchor(TOPLEFT, GuiRoot, CENTER, -80, 0)
			self.stamLabel:SetAnchor(BOTTOMLEFT, GuiRoot, CENTER, -80, 0)
		end
	else
		if magActive and (not stamActive) then
			self.magLabel:SetAnchor(LEFT, self.frame, LEFT, 0, 0)
		elseif stamActive and (not magActive) then
			self.stamLabel:SetAnchor(LEFT, self.frame, LEFT, 0, 0)
		else
			self.magLabel:SetAnchor(TOPLEFT, self.frame, TOPLEFT, 0, 0)
			self.stamLabel:SetAnchor(BOTTOMLEFT, self.frame, BOTTOMLEFT, 0, 0)
		end
	end
	self.ultLabel:ClearAnchors()
	self.ultLabel:SetAnchor(BOTTOM, self.frame, BOTTOM, 0, 0)
	self.frame:ClearAnchors()
	if sv.anchorResourcesToProgressbar then
		self.frame:SetAnchor(BOTTOM, cm.Progressbar.frame, TOP, 0, 0)
		self.frame:SetWidth(cm.Progressbar.frame:GetWidth())
		self.frame:SetHeight(50)
	else
		self.frame:SetAnchor(TOPLEFT, GuiRoot, TOPLEFT, sv.xOffset, sv.yOffset)
		self.frame:SetWidth(sv.width)
		self.frame:SetHeight(sv.height)
	end
end
	
function res:ApplyFont()
	self.hpLabel:SetFont(cm.getFontString(sv.healthSize))
	self.magLabel:SetFont(cm.getFontString(sv.magSize))
	self.stamLabel:SetFont(cm.getFontString(sv.stamSize))
	self.ultLabel:SetFont(cm.getFontString(sv.ultSize))
	self.executeLabel:SetFont(cm.getFontString(sv.executeHeight))
end
	
function res:ApplyColors()
	self.hpLabel:SetColor(unpack(sv.healthColor))
	self.magLabel:SetColor(unpack(sv.magColor))
	self.stamLabel:SetColor(unpack(sv.stamColor))
	self.ultLabel:SetColor(unpack(sv.ultColor))
	self.executeLabel:SetColor(unpack(sv.executeColor))
end

function res:BuildUI()
	self:CreateControls()
	self:ApplyAnchors()
	self:ApplyColors()
	self:ApplyFont()
end