CombatMetronome = CombatMetronome or {}
local cm = CombatMetronome

-- common menu strings
ZO_CreateStringId("CM_menu_general_settings", "General settings")

-- General menu
ZO_CreateStringId("CM_menu_g_name", zo_strformat("<<1>> - General", cm.name))
ZO_CreateStringId("CM_menu_g_display_name", zo_strformat("<<1>> - General", cm.displayName))
ZO_CreateStringId("CM_menu_g_account_wide", "Account Wide")
ZO_CreateStringId("CM_menu_g_account_wide_TT", "Check for account wide addon settings")
ZO_CreateStringId("CM_menu_g_automatic_sv", "Automatic SV cleanup")
ZO_CreateStringId("CM_menu_g_fonts_header", "Font settings")
ZO_CreateStringId("CM_menu_g_fonts", "Label font")
ZO_CreateStringId("CM_menu_g_fonts_TT", "Font that is used for labels")
ZO_CreateStringId("CM_menu_g_font_style", "Font style")
ZO_CreateStringId("CM_menu_g_font_style_TT", "Font style that is used for labels",)
ZO_CreateStringId("CM_menu_dbg_enable", "Enable debugging")
ZO_CreateStringId("CM_menu_dbg_timestamps", "Print timestamps")
ZO_CreateStringId("CM_menu_dbg_timestamps_TT", "Include timestamps in debug messages")
ZO_CreateStringId("CM_menu_dbg_options", "Debug options")
ZO_CreateStringId("CM_menu_dbg_ability_tracker", "Ability tracker")
ZO_CreateStringId("CM_menu_dbg_at_triggers", "Debug ability tracker triggers")
ZO_CreateStringId("CM_menu_dbg_at_trigger_timer", "Ability trigger timer")
ZO_CreateStringId("CM_menu_dbg_at_trigger_timer_TT", "The goal is to set it as low as possible and still have all the spells triggered")
ZO_CreateStringId("CM_menu_dbg_at_current_event", "Debug ability tracker currentEvent")
ZO_CreateStringId("CM_menu_dbg_at_queued_event", "Debug ability tracker queuedEvent")
ZO_CreateStringId("CM_menu_dbg_at_ability_used", "Debug ability tracker AbilityUsed() function")
ZO_CreateStringId("CM_menu_dbg_at_ability_wl_add", "Add ability ID to debug whitelist")
ZO_CreateStringId("CM_menu_dbg_at_ability_wl_remove", "Delete from ability whitelist")
ZO_CreateStringId("CM_menu_dbg_audio", "Audio")
ZO_CreateStringId("CM_menu_dbg_audio_tick_tock_triggers", "'Tick' & 'Tock' triggers")



-- Light Attack Tracker
-- settings
ZO_CreateStringId("CM_LA_general_TT", "Lets you track your light attacks, to better analyze your parses")
ZO_CreateStringId("CM_LA_hideInPVP", "Hide la tracker in PVP Zones")
ZO_CreateStringId("CM_LA_hideInPVP_TT", "Hides la tracker in PVPZones to keep UI clean")
ZO_CreateStringId("CM_LA_unlock", "Unlock light attack tracker")
ZO_CreateStringId("CM_LA_unlock_TT", "Enable moving the tracker label")
ZO_CreateStringId("CM_LA_choice", "What to track")
ZO_CreateStringId("CM_LA_choice_TT", "Define whether tracker should be displaying light attacks per second, time between light attacks, or nothing at all")
ZO_CreateStringId("CM_LA_choice_timeBetweenLA", "Time between light attacks")
ZO_CreateStringId("CM_LA_choice_nothing", "Nothing")
ZO_CreateStringId("CM_LA_timeTilHiding", "Time until tracker hides after a fight")
ZO_CreateStringId("CM_LA_timeTilHiding_TT", "This is the amount of seconds the tracker will keep displaying your values after a fight is finished. If set to '0' tracker will always be visible.")
ZO_CreateStringId("CM_LA_record", "Show LA record after fight")
ZO_CreateStringId("CM_LA_record_TT", "Gives you a small record of duration of the fight, la/s and the total amount of light attacks")

-- report
ZO_CreateStringId("CM_LA_record_combatEnd", "End of combat")
ZO_CreateStringId("CM_LA_record_combatDuration", "You've been in combat for <<1>>s")
ZO_CreateStringId("CM_LA_record_numLA", "Total amount of light attacks: <<1>>")
ZO_CreateStringId("CM_LA_record_las", "This equals to <<1>> la/s")

-- debug messages
ZO_CreateStringId("CM_dbg_migrating_sv", "Migrating saved variables")