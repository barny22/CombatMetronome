local beta = true

CombatMetronome = CombatMetronome or {}
local cm = CombatMetronome

cm.name = "CombatMetronome"
cm.version = {
	["patch"] = 2,
	["major"] = 0,
	["minor"] = 0,
}
cm.API = GetAPIVersion()
cm.beta = beta,
cm.donations = "https://buymeacoffee.com/barnyteso"
cm.feedback = "https://www.esoui.com/portal.php?&id=386"
cm.author = "|c2a52beb|rarny"
cm.versionString = string.format("%s.%s.%s", cm.version.patch, cm.version.major, cm.version.minor)
cm.versionCheck = tonumber(string.format("%s%02d%02d", cm.version.patch, cm.version.major, cm.version.minor))

if beta then
	cm.website = "https://www.esoui.com/downloads/info3987-CombatMetronomeGCDTracker-beta.html"
else
	cm.website = "https://www.esoui.com/downloads/info2373-CombatMetronomeGCDTracker.html"
end

local function Init()
	
end

local function OnAddOnLoaded(_,name)
	if name ~= cm.name then return end
	
	EVENT_MANAGER:UnregisterForEvent(cm.name.."load", EVENT_ADD_ON_LOADED)

	Init()
end

EVENT_MANAGER:RegisterForEvent(cm.name.."load",	EVENT_ADD_ON_LOADED, OnAddOnLoaded)