# World of Whatever

**No plans? Roll with it.**

MasterRed · WoW: Forever · Interface 16001 · v0.1.0-beta

An adventure generator for the indecisive adventurer. Roll a character-aware activity, accept it and collect achievements in an account-wide adventure journal.

## Features
- Seven filters: Whatever, Questing, Professions, Exploration, Dungeons, Gold and Chaos. Four estimated time budgets (15/30/60/120 minutes).
- Uses the character's level, faction, class, current zone, visible quest log, learned profession ranks and client-recommended dungeon list; filters known dungeon lockouts and avoids immediately rerolling the same suggestion when alternatives exist.
- Dynamic quest, profession skill, zone and carried-money objectives, plus creative honor-system adventures and optional class/group dungeon challenges.
- 58 achievement definitions, Renown, account-wide trophy journal and 100 recent adventure records. Active adventures are stored separately per character and survive reload.
- Tracked objectives require evidence from readable game events or state. Dungeon completion, creative challenges and optional bonuses are self-confirmed and labeled; no hidden-data circumvention.
- Parchment/gold interface, adventure card, progress, reroll, accept, claim, bonus and abandon controls.

## Installation
Extract `WorldOfWhatever` into `World of Warcraft/_forever_/Interface/AddOns/`. Restart WoW or `/reload`. Run `/whatever` or `/wowever`.

| Command | Action |
|---|---|
| `/whatever` | Open/close adventure window |
| `/whatever roll` | Roll within current filters |
| `/whatever accept` | Accept current eligible roll |
| `/whatever finish` | Claim a completed tracked objective |
| `/whatever confirm` | Confirm a completed honor-system adventure |
| `/whatever abandon` | Abandon active adventure |
| `/whatever help` | Commands |

Choose a category and time budget on the Roll tab. An accepted adventure is locked until completed or abandoned. A tracked objective is checked before awarding completion. Bonuses are optional honor-system confirmations. Dungeon restrictions must be agreed by the group and abandoned if they compromise normal play. The addon never disables abilities, auto-queues, moves the character, posts messages or automates gameplay.

Zone level bands are approximate Classic suggestions; travel access, custom Forever level scaling, quest availability and playtime may differ. The dungeon pool uses client recommendations, not a guarantee of access. The pool is empty if the client does not provide recommendations. Quest activities use current incomplete quest log entries, not a comprehensive database of unaccepted quests. Profession skill goals need readable learned ranks; at a cap only honor-system profession activities appear. Gold measures an observed increase in carried balance, not actual profits. The current bonus challenges are self-confirmed, not automatically verified.

## Validation before public release
1. Try several characters across levels/factions, including one without professions. Check that the level, skills and dungeon list match the character.
2. Roll each category at every budget. Test no candidates, rerolls, changed eligibility before acceptance and a profession at its skill cap.
3. Accept a quest goal, progress objectives/turn in; verify completion is awarded only once. Test a canceled quest and reload.
4. Gain profession points, visit an eligible zone, increase money; inspect progress. Verify that unknown data does not grant completion.
5. Accept an honor-system dungeon and Hunter/Warlock challenge; confirm it is explicitly labeled and optional.
6. Switch characters during an active adventure and return. Check account-wide achievements, character-specific progress, history and Renown.
7. Inspect the UI at different scales and check long quest/zone names.

## Development
`sh tests/run.sh` runs Lua 5.1 syntax and luacheck checks (the mock-client regression suite is not yet in this repository). The development package was exercised in a Lua 5.3 mock runtime, not the actual WoW client. CI runs Lua 5.1 on every push and PR. The release workflow creates a GitHub release only on a `v*` tag after tests pass. CurseForge project ID and publishing credentials must be configured separately before store publishing. No Wago setup is required.

MIT. Written for MasterRed; no third-party addon code or datasets required. Uses client icons only. No gameplay automation, no telemetry.
