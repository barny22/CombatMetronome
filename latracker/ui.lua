CombatMetronome = CombatMetronome or {LATracker{}, SV = {LATracker = {}}}
local cm = CombatMetronome
local lat = cm.LATracker
local sv = cm.SV.LATracker

function lat:BuildUI()
	if not lat.frame then
		lat.frame = Util.Controls:NewFrame(self.name.."Frame")
		lat.frame:SetDimensionConstraints(50, 10, 300, 60)
		lat.frame:SetHeight(sv.height)
		lat.frame:SetWidth(sv.width)
		lat.frame:SetAnchor(TOPLEFT, GuiRoot, TOPLEFT, sv.xOffset, sv.yOffset)
	end
	
	lat.label = lat.label or WINDOW_MANAGER:CreateControl(self.name.."Label", lat.frame, CT_LABEL)
	lat.label:SetHidden(true)
	lat.label:SetText("")
	lat.label:ClearAnchors()
	lat.label:SetAnchor(CENTER, lat.frame, CENTER, 0, 0)
	
	lat.frame:SetHandler("OnMoveStop", function(...)
		sv.xOffset = lat.frame:GetLeft()
		sv.yOffset = lat.frame:GetTop()
	end)
	lat.frame:SetHandler("OnResizeStop", function(...)
		sv.width = lat.frame:GetWidth()
		sv.height = lat.frame:GetHeight()
		lat.ApplyFont()
	end)
end

function lat.ApplyFont()
	lat.label:SetFont(cm.createFontString(lat.frame:GetHeight()))
end

lat.ApplyFont()