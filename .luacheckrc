std = "lua51"
max_line_length = false
exclude_files = { "tests/**", ".release/**", ".lua/**", ".luarocks/**" }
-- Our own globals.
globals = { "WorldOfWhateverDB", "SLASH_WORLDOFWHATEVER1", "SLASH_WORLDOFWHATEVER2", "SlashCmdList" }
-- WoW API.
read_globals = { "C_LFGInfo", "C_QuestLog", "C_SkillInfo", "CreateFrame", "GetInstanceInfo", "GetMoney", "GetNumSubgroupMembers", "GetRealZoneText", "InCombatLockdown", "IsInGroup", "UIParent", "UnitClass", "UnitFactionGroup", "UnitFullName", "UnitGUID", "UnitLevel", "UnitName", "date", "issecretvalue", "time" }
-- Intentional: empty branch skips spell-ID metadata; tabs/a are reserved locals.
ignore = { "542", "241/tabs", "211/a" }
