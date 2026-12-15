# CTXD Battle Engine — Reverse-Engineering Specification

> Status: working specification, based on the readable Vietnamese-localized Lua client committed in this repository.
> Scope: client battle orchestration and playback. This document does **not** claim to recover the authoritative server-side combat formulas.
> Last reviewed: 2026-12-15.

## 1. Evidence and confidence convention

- **CONFIRMED**: directly visible in the inspected Lua implementation.
- **INFERENCE**: a conclusion supported by multiple client paths, but not proven to describe server internals.
- **OPEN**: requires more source inspection, runtime captures, or server/replay data.

When extending this document, keep these labels. Do not promote an inference to confirmed without new evidence.

## 2. Executive summary

**CONFIRMED:** The normal battle client receives battle snapshots and ordered round/action data through `BattleMgr`, forwards them to `BattleScheduler`, builds round objects through `RoundFactory`, builds action trees through `ActFactory`, and plays those actions through action-player classes.

**CONFIRMED:** A running round is driven by its supplied `roundCmd.actions` array. Root actions are grouped and started in array order. Child actions are also grouped by tree depth/parent relationship; actions in a single group are launched together, and the next group waits for the current group to finish.

**INFERENCE:** For ordinary network battles, the client is primarily a playback/state-presentation consumer of server-supplied battle events. The inspected code reads damage values from action payloads rather than deriving the complete combat formula locally. This does not prove that every battle mode is server-calculated; simulator modes have separate code paths and require separate analysis.

**OPEN:** The actual turn-order policy, speed/tie-break rules, control-skip rules, and authoritative damage/buff calculations are not established by the files inspected so far. Do not implement a fixed `A1 → B1 → A2 → B2` sequence as a verified CTXD rule.

## 3. Main execution pipeline

```text
Network / battle response
        |
        v
BattleMgr.PlayBattle / RecvRoundsData / RecvBattleEndData
        |
        v
BattleScheduler.HandleInitData / HandleRoundsListData / HandleEndData
        |
        v
RoundFactory.CreateRound
        |
        v
RoundBattleRunning.Init
        |  reads roundCmd.actions
        v
ActFactory.CreateAct
        |  recursively reads action.next
        v
Act trees -> ActGroups
        |
        v
BattleScheduler.PlayAct
        |
        v
ActPlayerFactory -> Player<Action> classes
        |
        v
Troop / buff / UI / battlefield presentation updates
```

Key source files:

- [BattleMgr.lua](../battle/BattleMgr.lua)
- [BattleScheduler.lua](../battle/scheduler/BattleScheduler.lua)
- [RoundFactory.lua](../battle/scheduler/round/RoundFactory.lua)
- [RoundBase.lua](../battle/scheduler/round/RoundBase.lua)
- [RoundBattleRunning.lua](../battle/scheduler/round/RoundBattleRunning.lua)
- [ActFactory.lua](../battle/scheduler/action/ActFactory.lua)
- [ActBase.lua](../battle/scheduler/action/ActBase.lua)
- [ActGroup.lua](../battle/scheduler/ActGroup.lua)
- [PlayerBase.lua](../battle/actionPlayer/PlayerBase.lua)
- [ActPlayerFactory.lua](../battle/actionPlayer/ActPlayerFactory.lua)

## 4. BattleMgr: network ingress and requests

### 4.1 Incoming data

**CONFIRMED:** `BattleMgr.PlayBattle(data)` forwards `battleSnap` to `BattleScheduler.HandleInitData`, and then starts the scheduler when a battle snapshot is present. It also forwards macro/story metadata and applies auto/speed settings.

**CONFIRMED:** `BattleMgr.RecvRoundsData(data)` forwards `data.battleRoundList` to `BattleScheduler.HandleRoundsListData` after checking the battle ID. For a macro battle without an initialized battle object, it handles the initial `BATTLE_NEXT` entry specially.

**CONFIRMED:** `BattleMgr.RecvBattleEndData(data)` forwards the end payload to `BattleScheduler.HandleEndData`.

**CONFIRMED:** Simulation data has separate ingress functions: `RecvBattleSimData` and `RecvBattleSimAdvData`, both routed to `BattleSimMgr`.

### 4.2 Ultimate-skill request

**CONFIRMED:** `BattleMgr.CastUltimateSkill(loc, targets, callback)` converts troop locations to compact IDs, sends `skill@cast` (or a battle-mode-specific prefix) with `battleId`, `castUnitId`, and `targetIds`, and waits for a successful network response before updating the local troop's casting presentation.

**INFERENCE:** The client request asks the battle service to cast the ultimate; the inspected method does not itself resolve the ultimate's combat outcome.

Source: [BattleMgr.lua](../battle/BattleMgr.lua), especially `PlayBattle`, `RecvRoundsData`, `RecvBattleEndData`, and `CastUltimateSkill`.

## 5. BattleScheduler: message ordering and round queue

### 5.1 Push/message sequence

**CONFIRMED:** `BattleScheduler` maintains `pushIdxCur`. For non-`Sim` battle types, `CheckPushMessageIdxAndHandleData_` requires `data.id` and only accepts a message when:

```lua
BattleScheduler.pushIdxCur + 1 == data.id
```

On acceptance it advances `pushIdxCur` and calls the supplied handler. Out-of-order or duplicate IDs are dropped by this path.

**CONFIRMED:** `HandleRoundsListData` iterates the received list and routes each round through the same message-index check. `HandleEndData` also uses that check before handling the terminal event.

**CONFIRMED:** Accepted round data is converted by `RoundFactory.CreateRound(data, #rounds + 1)` and appended to `BattleScheduler.rounds`, except the replay-file special case for occupy-cooldown rounds.

### 5.2 Round progression

**CONFIRMED:** The scheduler starts the next queued round when one is available; otherwise it enters a waiting state for additional server data. `OnRoundFinished(roundIdx)` verifies the finishing round index against the current index. A `BATTLE_END` round clears the active battle object; other rounds return the scheduler to waiting.

**CONFIRMED:** `StartNextRound_` increments the current round index and calls `round:Start()`.

### 5.3 What this does and does not mean

- **CONFIRMED:** Message IDs sequence incoming battle events.
- **CONFIRMED:** The scheduler sequences round objects.
- **OPEN:** Message IDs are not evidence of hero turn order. They order server-pushed messages, not necessarily individual hero initiative.
- **OPEN:** Need inspect battle snapshots and captured `roundCmd` payloads to map the server's round/section/side semantics fully.

Source: [BattleScheduler.lua](../battle/scheduler/BattleScheduler.lua).

## 6. Round construction and action scheduling

### 6.1 Round types

**CONFIRMED:** `RoundFactory.CreateRound` selects a round class from `data.type`. It handles battle start/running/next, section start/next, battle end, and other special round types. A `BATTLE_NEXT` event with `battleInfo.side == BOTH` is mapped to a battle-start round; other sides map to a battle-next round.

**OPEN:** Complete semantics for every round type need a dedicated pass through the full factory and all round classes.

Source: [RoundFactory.lua](../battle/scheduler/round/RoundFactory.lua).

### 6.2 Running round payload

**CONFIRMED:** `RoundBattleRunning:Init` reads:

- `roundCmd.battleId`
- `roundCmd.round`
- `roundCmd.side`
- `roundCmd.actions`

It iterates `actions` with `ipairs`, creates one root action per entry, and retains them in `actTrees`.

### 6.3 Action tree and group semantics

**CONFIRMED:** `ActBase:InitChildren_` recursively creates child actions from `data.next`.

**CONFIRMED:** `RoundBattleRunning` creates:
1. one root group for each root action;
2. a child group containing the direct children of each parent action;
3. recursively, further groups for each descendant level.

The root groups are appended in the order the root action list is traversed. `RoundBase:StartNextActGroup_` starts the first not-yet-started group and does not advance while the current group or a controller action is active.

**CONFIRMED:** `ActGroup:Start` calls `BattleScheduler.PlayAct` for each not-yet-started action in that group. Thus actions within one group are started together; the group finishes only after every action in it has finished.

**Important interpretation:** Root actions are serialized as groups; siblings at the same child depth under one parent are concurrent at group start. The action tree, not a hard-coded alternating-side loop, is the client playback structure.

Sources: [RoundBattleRunning.lua](../battle/scheduler/round/RoundBattleRunning.lua), [RoundBase.lua](../battle/scheduler/round/RoundBase.lua), [ActBase.lua](../battle/scheduler/action/ActBase.lua), [ActGroup.lua](../battle/scheduler/ActGroup.lua).

## 7. Action model and payload fields

### 7.1 Common action fields

**CONFIRMED:** `ActBase` reads compact source and destination troop IDs (`srcId`, `destId`), maps them to client troop locations, and recursively reads `next` child actions.

**CONFIRMED:** An action has lifecycle flags (`started`, `finished`, `childrenFinished`), a parent pointer, child list, group/round indices, related actions, and an associated player while running.

### 7.2 Skill action

**CONFIRMED:** `ActSkill` reads `skillType`, `skillId`, `name`, `pic`, `destId`, and optional `target`. It normalizes some NPC, ultimate, and chariot skill IDs. It classifies target selection from target strings into categories including single, row, all, random, and self.

**OPEN:** This is client-side classification for presentation/selection behavior. The exact target-resolution algorithm and priority/retarget rules still require skill-effect, helper, and runtime data inspection.

Source: [ActSkill.lua](../battle/scheduler/action/ActSkill.lua).

### 7.3 Damage / recovery action

**CONFIRMED:** `ActFactory` maps a `HURT` payload with `hp >= 0` to `ActHurt`; a negative `hp` payload maps to `ActRecover`.

**CONFIRMED:** `ActHurt` reads:
- `hp` as the damage value used by the playback layer;
- `crit` as the critical-hit marker;
- `extraHp` as extra damage;
- `reduceHp` as damage reduction;
- `equipEffect` as a list of equipment-effect identifiers.

**CONFIRMED:** `GenerateMulitDamage` distributes the supplied total damage and reduction over a number of display hits. It may use randomness to vary per-hit display amounts while preserving the aggregate. It also positions the critical hit according to `multiHitCritAt`.

**INFERENCE:** These fields are outcome data consumed by the client, not enough to reconstruct the authoritative damage formula. Do not use `GenerateMulitDamage` as the game's base damage formula.

Sources: [ActFactory.lua](../battle/scheduler/action/ActFactory.lua), [ActHurt.lua](../battle/scheduler/action/ActHurt.lua).

### 7.4 Buff action

**CONFIRMED:** `ActAddBuff` reads `buffId` and `uId`, then constructs a buff object from the action payload.

**OPEN:** Buff duration, stack policy, trigger timing, cleanse/immunity precedence, and stat modifiers need to be traced through `data/Buff.lua`, `data/BattleBuff.lua`, `data/BuffCmd.lua`, `buffCmdPlayer`, `BuffEffectTable.lua`, and `SkillEffectTable.lua`.

Source: [ActAddBuff.lua](../battle/scheduler/action/ActAddBuff.lua).

## 8. Action players and timing

**CONFIRMED:** `BattleScheduler.PlayAct` obtains a player from `ActPlayerFactory.CreateActPlayer(act)`, initializes it, and calls `player:Run(act, ...)`.

**CONFIRMED:** `PlayerBase:Run` binds the action to the player, calls `act:Start`, then runs the player implementation. `FinishAct_` finishes the action and releases any round-control lock registered by that player.

**CONFIRMED:** A player can call `ControlRoundWithAct_` to register its action as a controller action on the round. While controller actions remain, the round does not start its next action group.

**CONFIRMED:** `PlayerMultiHitSupported` reads multi-hit count, per-hit delays, and an optional `controlMultiHitByPlayer` flag from the parent player's `skillInfo`. It executes the configured number of hit callbacks unless the multi-hit is controlled by another player.

**INFERENCE:** This is a playback synchronization mechanism. It is not proof that a controlled/stunned hero is skipped in the server's turn-order calculation.

Sources: [PlayerBase.lua](../battle/actionPlayer/PlayerBase.lua), [PlayerMultiHitSupported.lua](../battle/actionPlayer/PlayerMultiHitSupported.lua).

## 9. Simulation path is separate

**CONFIRMED:** `BattleMgr` routes `RecvBattleSimData` and `RecvBattleSimAdvData` to `BattleSimMgr`. The normal round/action pipeline and simulation pipeline must therefore be studied separately.

**OPEN:** Inspect `simulator/BattleSimMgr.lua`, `BattleSimView.lua`, and any simulation-specific data/config classes before concluding whether local simulation computes outcomes or merely displays server results.

## 10. Current verified conclusions

| Topic | Current result | Status |
|---|---|---|
| Normal battle ingress | BattleMgr forwards snapshots/rounds/end data to scheduler | CONFIRMED |
| Push sequence | Non-Sim path accepts only next sequential message ID | CONFIRMED |
| Round source | Running round reads `roundCmd.actions` | CONFIRMED |
| Root action order | Root groups are scheduled in root-action array order | CONFIRMED |
| Sibling child actions | Actions in a group are launched together | CONFIRMED |
| Nested actions | Built recursively from `next` | CONFIRMED |
| Damage value | `hp` is consumed as an action outcome value | CONFIRMED |
| Base damage formula | Not found in inspected playback classes | OPEN |
| Hero initiative / speed order | Not established | OPEN |
| Control-skip policy | Not established | OPEN |
| Buff duration/stack/trigger rules | Not yet traced end-to-end | OPEN |
| Ultimate request | Sent to server via `skill@cast` (mode-specific prefixes) | CONFIRMED |
| Local simulation | Separate `BattleSimMgr` path exists | CONFIRMED; internals OPEN |

## 11. Next source files to inspect

Prioritize files already present in the localized Lua source tree:

1. **Simulation and battle state**
   - `battle/simulator/BattleSimMgr.lua`
   - `battle/simulator/BattleSimView.lua`
   - `battle/data/Battle.lua`
   - `battle/data/Troop.lua`

2. **Buff lifecycle and status control**
   - `battle/data/Buff.lua`
   - `battle/data/BattleBuff.lua`
   - `battle/data/BuffCmd.lua`
   - `battle/buffCmdPlayer/BuffCmdAbstractPlayer.lua`
   - `battle/config/BuffEffectTable.lua`

3. **Skill definitions and effect semantics**
   - `battle/config/SkillEffectTable.lua`
   - `battle/BattleHelper.lua`
   - `battle/BattleConstants.lua`
   - `battle/config/BattleConfig.lua`
   - `battle/config/HeroConfig.lua` (verify actual repository path before use)

4. **Action semantics**
   - `battle/scheduler/action/ActDodge.lua`
   - `battle/scheduler/action/ActRecover.lua`
   - `battle/scheduler/action/ActRemoveBuff.lua`
   - `battle/scheduler/action/ActDie.lua`
   - `battle/actionPlayer/PlayerHurt.lua`
   - `battle/actionPlayer/PlayerAddBuff.lua`
   - `battle/actionPlayer/PlayerRemoveBuff.lua`

5. **Runtime evidence**
   - Capture representative `battleRoundList` / `roundCmd.actions` payloads from a permitted local test/replay.
   - Compare at least one ordinary attack, one ultimate, one multi-target skill, one control effect, one revive, and one battle-end sequence.

## 12. Rules for implementing the webgame engine

Until stronger evidence is available:

1. Model the server/event result as an ordered action tree, not as a fixed alternating A/B turn loop.
2. Keep the distinction between root action sequence and parallel sibling actions.
3. Separate authoritative combat resolution from presentation playback.
4. Treat supplied damage/status values as resolved outcomes when replaying source-compatible battle logs.
5. Keep formulas (initiative, hit, crit, defense, damage, buff duration) in independent modules so they can be replaced when verified.
6. Preserve an evidence tag and source reference for every imported rule.
7. Do not hard-code an unverified stun/skip-turn rule from the client playback controller mechanism.

## 13. Change log

- 2026-12-15: Initial specification from inspection of BattleMgr, BattleScheduler, RoundFactory, RoundBase, RoundBattleRunning, ActFactory, ActBase, ActGroup, ActSkill, ActHurt, PlayerBase, and PlayerMultiHitSupported.


## 14. Follow-up analysis: simulation test harness, battle state, grid, and buffs

### 14.1 Simulation manager is a test-mode controller, not a local combat formula engine

**CONFIRMED:** `BattleSimMgr` defines three UI/test modes: `NONE`, `WHEEL`, and `SOLO`. Its `StartWheel` and `StartSolo` methods send test requests (`test@tickBattle` or `test@battle`) and update queue/win counters from server responses. `RunAdv` sends parameters to `test@smallMoniBattle` (aptitude, breakthrough level, awakening, treasure IDs/level, failure count, group count).

**CONFIRMED:** `WatchBattle` delegates playback to `BattleMgr.WatchBattle(..., BattleType.Sim)` when a battle ID exists, or to `BattleMgr.PlayerReplayFile` when a replay file exists.

**INFERENCE:** The inspected `BattleSimMgr.lua` is a test orchestration/UI layer and does not itself implement the combat-resolution algorithm. This narrows, but does not settle, the question of where simulation outcomes are calculated: the server-side test endpoints and any other simulator modules remain uninspected.

Source: [BattleSimMgr.lua](../battle/simulator/BattleSimMgr.lua).

### 14.2 Battle snapshot and troop schema

**CONFIRMED:** `Battle:Init` creates attacker and defender side records from the battle snapshot. Side-level fields include name, max HP, force/player identifiers, army ID, player level, fight power, portrait, captain name, duplicate-army flag, kill count, and headframe.

**CONFIRMED:** Each side's troop list is built from `attacker` / `defender` entries using `Troop:InitWithTroopData`; optional chariots are initialized separately. Each side also receives a list of battle-wide troop buffs from `attTroopBuffList` / `defTroopBuffList`.

**CONFIRMED:** A normal troop payload is consumed for fields including position, side/attacker flag, IDs, hero name/ID/portrait/sex, aptitude, star, quality, awakening, soldier name/ID/action, level, HP/max HP, SP/max SP, terrain type/value, initial buffs, skill ID/type/target metadata, boss/helper/NPC flags, display flag, and kill count.

**CONFIRMED:** Skill initialization normalizes some NPC skill IDs (IDs at or above 1,000,000 are divided by 1,000), looks up `first_intro` in `BattleMgr.SkillsConfig`, then passes the skill ID through `BattleHelper.ConvertSkill`. Resource troops are assigned an ordinary resource-troop skill; other troops are assigned the ultimate skill type.

**CONFIRMED:** Troop buff state is stored by unique buff ID (`uId`). `AddBuff` rejects a buff whose ID is already in the troop's `buffsRemoved` history; `RemoveBuff` removes the active entry, clears its owner location, and records its ID in that history. `RemoveAllBuffs` records all currently active IDs before clearing the active map.

Sources: [Battle.lua](../battle/data/Battle.lua), [Troop.lua](../battle/data/Troop.lua).

### 14.3 Formation coordinate systems

**CONFIRMED:** `BattleConfig` defines a standard formation grid of 5 rows × 5 columns per side (`ROW_COUNT = 5`, `COLUMN_COUNT = 5`), with defender locations offset by 25. It separately defines compact positions of 3 × 3 per side, with defender compact locations offset by 9.

**CONFIRMED:** `ConverMiniLoc2Loc` converts compact position IDs into the standard 5-column coordinate system while preserving the side. `GetSide`, `GetRow`, and `GetColumn` derive side and grid coordinates from the standard location ID.

**CONFIRMED:** `ROW_FIGHTING_MINI = 2` is used by `IsFighting` to identify the first two rows as the fighting rows in this coordinate model.

**Implementation note:** Keep compact incoming position IDs separate from canonical 5×5 battle locations in the webgame. Do not assume the compact 3×3 payload means the entire battle uses only nine slots per side.

Source: [BattleConfig.lua](../battle/config/BattleConfig.lua).

### 14.4 Buff representation and command categories

**CONFIRMED:** `Buff:Init` reads `buffId`, unique ID `uId`, total rounds (`round`), and current rounds (`curRound`). It builds a list of buff commands from three payload categories:
- `status`: semicolon-separated status tokens;
- `attr`: semicolon-separated attribute modifiers;
- `linkIds`: linked target locations, combined with `linkType`.

**CONFIRMED:** `BuffCmd` represents each command as one of `STATUS`, `ATTR`, or `LINKING`. Attribute payloads are parsed into attribute name, increase/decrease direction, and value; percentage-style values are converted from the supplied numeric representation. A special `stl` prefix is parsed as a stolen-attribute command.

**CONFIRMED:** Some status tokens carry parameters, including levels for several shield/evolution statuses and SP for the seal status. The client tracks mutable state for selected statuses (e.g. shield broken/charges and seal SP/broken state).

**CONFIRMED:** `BuffCmd:AbsorbDamage` contains client-side absorption checks for fire, water, earth, metal, and magic shield statuses. Water shield absorbs ultimate damage; earth shield absorbs non-ultimate damage; metal/magic shield consume a level on the first hit of a multi-hit sequence when a level remains. Fire shield absorbs damage while its state is handled as breakable.

**CONFIRMED:** `BuffCmd:ResistDamageForOther` handles white-tiger shield charges, seal, and male/female sword statuses. The white-tiger shield consumes a level on the first hit; seal and sword states are marked broken on the first hit.

**CONFIRMED:** `BuffCmd:Break` marks fire and magic shields broken. `ChangeSP` changes the seal status's internal SP.

**Important limit:** These methods establish client-side status bookkeeping and presentation hooks. They do not prove the complete server-side damage precedence, shield stacking order, or all immunity/cleanse rules.

Sources: [Buff.lua](../battle/data/Buff.lua), [BuffCmd.lua](../battle/data/BuffCmd.lua).

### 14.5 Buff command player and action coupling

**CONFIRMED:** `BuffCmdPlayerFactory.CreatePlayer` chooses a specialized presentation/player class based on command type and status. It has specialized players for several shield types, seal, evolution, sword, taunt, bloodthirsty, disappearance, and selected linking effects; other statuses fall back to generic status/linking players. Attribute commands use an attribute player.

**CONFIRMED:** `BuffCmdAbstractPlayer` loads presentation metadata from `BuffEffectTable.buff`, keyed by status, attribute, or linking type, and optionally specializes it by buff ID. It preloads configured effects, attaches effects to troop/hero display layers, manages listeners, and disposes those effects when the buff presentation ends.

**CONFIRMED:** `PlayerAddBuff` adds the buff to the troop entity, starts the corresponding buff-command players, and coordinates associated child actions:
- HP increase attributes can trigger a matching `RECOVER` child action.
- HP decrease attributes can trigger a matching `HURT` child action.
- SP increase/decrease attributes can trigger matching SP or ultimate-ready/end child actions.
- stun, silence, or chaos applied while a troop is casting can interrupt its ultimate cast presentation.
- stun, silence, chaos, or disappearance can trigger an ultimate-skill-end child action.
- burning/bleeding statuses can trigger a matching hurt child action.
- shift-location and evolution statuses can trigger their corresponding child action types.

**CONFIRMED:** `PlayerRemoveBuff` removes the buff and processes associated child actions. Breaking a breakable buff can trigger child hurt/dodge/evade actions using hit timing/effect metadata; shift-location and evolution removals can also trigger related child actions.

**CONFIRMED:** `PlayerRecover` applies a recover amount only if the troop is not dead, unless the action is explicitly marked as revive. `PlayerDie` avoids reapplying death if the troop is already dead and may play a killer SP child action.

**Interpretation:** The battle action stream contains not only visible attacks but also state-transition actions nested under buff application/removal. A faithful replay engine must preserve these child actions and their parent-child ordering instead of deriving all secondary effects from the buff name alone.

Sources: [BuffCmdPlayerFactory.lua](../battle/buffCmdPlayer/BuffCmdPlayerFactory.lua), [BuffCmdAbstractPlayer.lua](../battle/buffCmdPlayer/BuffCmdAbstractPlayer.lua), [PlayerAddBuff.lua](../battle/actionPlayer/PlayerAddBuff.lua), [PlayerRemoveBuff.lua](../battle/actionPlayer/PlayerRemoveBuff.lua), [PlayerRecover.lua](../battle/actionPlayer/PlayerRecover.lua), [PlayerDie.lua](../battle/actionPlayer/PlayerDie.lua).

### 14.6 Additional action semantics

**CONFIRMED:** `ActRecover` interprets a negative `hp` payload as a positive recovery amount (`recover = -hp`). This is consistent with the factory's mapping of negative-HP `HURT` payloads to recovery actions.

**CONFIRMED:** `ActDodge` is a typed action consumed by `PlayerDodge`, which uses the multi-hit-supported player base and delegates each dodge event to the target troop entity.

**CONFIRMED:** `ActRemoveBuff` carries both `buffId` and unique `uId`; the runtime removal path uses `uId` to find and remove the exact active buff instance.

Sources: [ActRecover.lua](../battle/scheduler/action/ActRecover.lua), [ActDodge.lua](../battle/scheduler/action/ActDodge.lua), [ActRemoveBuff.lua](../battle/scheduler/action/ActRemoveBuff.lua), [PlayerDodge.lua](../battle/actionPlayer/PlayerDodge.lua).

## 15. Updated verified conclusions

| Topic | Updated result | Status |
|---|---|---|
| Simulation manager | Test orchestration/UI; sends test requests and delegates battle viewing | CONFIRMED |
| Simulation combat formula | Not present in inspected BattleSimMgr; server/other simulator modules remain open | OPEN |
| Battle snapshot | Builds attacker/defender records, troop lists, chariots, and side-wide buffs | CONFIRMED |
| Troop payload | Carries hero, soldier, HP/SP, terrain, skill, buff, and display metadata | CONFIRMED |
| Formation | Standard 5×5 per side; compact 3×3 IDs map into canonical locations | CONFIRMED |
| Buff commands | Status, attribute, and linking categories | CONFIRMED |
| Buff damage absorption | Several shield/status checks implemented client-side | CONFIRMED as client logic; server precedence OPEN |
| Buff-triggered actions | Add/remove buff players coordinate nested hurt/recover/SP/ultimate/shift actions | CONFIRMED |
| Hero configuration source | Located outside battle subtree at common/config; not yet committed to this repository | OPEN |

## 16. Next source files and questions

1. Inspect `BattleSimView.lua` to document the test UI, data counters, queue behavior, and any further server endpoints.
2. Locate and commit shared configuration from `app/common/config/HeroConfig.lua` and determine which `ConfigData_hero.lua` variant the localized client actually loads (`CN` or `NHK`). Do not copy both large data variants until the loader path/selection is established.
3. Trace `BuffEffectTable.lua` selectively by status/buff IDs, not by copying its entire visual-effect catalogue into the combat rules.
4. Inspect the remaining specialized buff players for exact behavior of shields, seal, taunt, evolution, and linking.
5. Inspect the authoritative battle snapshot/replay payloads for examples of buff add/remove, shield absorption, revive, dodge, and multi-hit action trees.


## 17. Localized APK configuration branch selection

### 17.1 Evidence collected from the Vietnamese-localized package

**CONFIRMED:** The decoded localized APK Manifest is `C:\\CTXD_ANALYSIS\\decoded_manifest\\AndroidManifest.xml`. Its application metadata contains `android.app.lib_name = QQSG` and AndroidX startup entries, but no `build_channel` metadata entry.

**CONFIRMED:** The localized Lua `constant_config.lua` sets the packaged default:

```lua
ConstantConfig.buildChannel = "701"
```

**CONFIRMED:** `ClientLocalData.Init()` calls `org/cocos2dx/lua/AppActivity.getManifestValue("build_channel", callback)`. Its Lua callback only overwrites `ConstantConfig.buildChannel` when the returned string has positive length and is not `"null"`.

**CONFIRMED:** `ProductLine.lua` assigns `ProductLine.UseNation = "Vietnam"` only for channels `411` and `412`. The branch for `701` does not assign `UseNation`.

**CONFIRMED:** `ConfigData.lua` loads a regional configuration only when `ProductLine.UseNation` matches a recognized region; otherwise it loads `src.app.common.config.data.CN.ConfigData.lua`.

### 17.2 Working source-selection decision

**WORKING BASELINE — CN:** For this reverse-engineering project, use the CN configuration branch as the baseline dataset. This follows the packaged Lua default `701`, the absence of a `build_channel` entry in the decoded Manifest, and the loader's CN fallback when `UseNation` is unset.

**Qualification:** The Java implementation of `getManifestValue()` was located in `smali_classes5/org/cocos2dx/lua/AppActivity.smali`, but the complete method body has not yet been inspected. Therefore, the runtime return value and any non-Manifest/native override are not yet independently confirmed. The CN branch is the agreed working baseline for analysis; do not describe the runtime channel as conclusively proven until that method is checked.

### 17.3 Next configuration task

1. Inspect the complete `getManifestValue(Ljava/lang/String;I)Ljava/lang/String;` method in `AppActivity.smali` if runtime certainty is needed.
2. Trace `ConfigData.lua` includes from the CN branch.
3. Locate the shared `HeroConfig.lua` and CN hero data files under `app/common/config`.
4. Commit only the files actually loaded by the selected CN branch; do not import the unrelated NHK dataset.



## 18. CN hero database and presentation configuration

### 18.1 Files and data roles

**CONFIRMED:** The following CN-branch files are committed under `config/common`:

- `HeroConfig.lua`: client-side hero presentation metadata and lookup/normalization functions.
- `data/CN/ConfigData_hero.lua`: tabular hero records.
- `data/CN/ConfigData_hero_evolution.lua`: directed mapping from one champion ID to its evolved ID.
- `data/CN/ConfigData_hero_recruitment.lua`: recruitment-list records.

### 18.2 ConfigData_hero schema and observed cardinalities

**CONFIRMED:** The parsed CN hero table contains 1,090 records and 254 distinct `champ_id` values. Each record uses these fields:

`id`, `champ_id`, `pic`, `if_show`, `if_hero`, `sex`, `intro`, `extra_intro`, `aptitude`, `role`, `star`, `nation`, and `name`.

**CONFIRMED:** Observed raw enum values in this file:

- `role`: 1, 2, 3.
- `star`: 1 through 7.
- `aptitude`: 3 through 9.
- `sex`: 1, 2.
- `if_hero`: 0, 1.
- `if_show`: 0, 1.

**CONFIRMED:** The file contains 242 distinct champion IDs with at least one `if_hero = "1"` record and 12 distinct IDs with `if_hero = "0"`. It contains 142 distinct IDs with at least one `if_show = "1"` record and 113 with `if_show = "0"`. These are overlapping per-ID sets, not mutually exclusive counts; one champion can have multiple star/record rows with differing field values.

**CONFIRMED:** Example: `champ_id = "1"` (pic `zhenji`) has seven records, stars 1–7, with record IDs 11–17. This demonstrates that `champ_id` identifies the champion family while `id` distinguishes individual table rows/variants. Do not assume `id` is interchangeable with `champ_id`.

**OPEN:** Semantic labels for `role`, `aptitude`, `nation`, `sex`, `if_hero`, and recruitment `version` are not yet established. Preserve raw values until matching enum definitions or consuming code are inspected. The `intro`, `extra_intro`, and `name` fields are localization keys (e.g. `fromserver_hero_40004`), not localized display strings.

### 18.3 Evolution mapping and ID normalization

**CONFIRMED:** `ConfigData_hero_evolution.lua` contains 70 directed `champ_id -> new_id` mappings. Several IDs form multi-stage chains, for example:

- `2 -> 502 -> 802`
- `38 -> 538 -> 838`
- `37 -> 537 -> 837 -> 81`
- `66 -> 866 -> 83`
- `44 -> 844 -> 84`

**CONFIRMED:** `HeroConfig.CheckChampId(champId)` scans the evolution table for a row whose `new_id` equals the supplied ID. When found, it replaces the ID with that row's `champ_id` and recursively repeats until no prior evolution mapping is found. Thus this function normalizes an evolved ID back through its evolution ancestry to the earliest/base ID for presentation lookup.

**Implementation consequence:** Keep the actual owned/current champion ID separate from the normalized presentation/base ID. Do not overwrite the player's evolved ID merely because the client uses the base ID to retrieve portrait, sprite, offsets, scale, flip, particle, or voice metadata.

### 18.4 HeroConfig presentation API

**CONFIRMED:** `HeroConfig.TARGET` defines nine presentation contexts:

| Key | Value | Source comment |
|---|---:|---|
| DEFAULT | 1 | Default/story/battle |
| HEROFATE | 2 | Fate |
| Recharge | 3 | Recharge |
| Creature | 4 | Animated image |
| Card | 5 | Growth card |
| CircleCard | 6 | Circular portrait |
| God | 7 | Gold-hero pavilion |
| FinalGod | 8 | Divine-hero hall |
| BattleResult | 9 | Battle result |

**CONFIRMED:** `heroData` contains 130 presentation entries. Records include `champId`, `hero_name`, `pic`, per-target `x`, `y`, `scale`, and `flipX` arrays, plus `particle`, `randsound`, and `pittura`. Some entries include alternate `_hw` or `_jp` position/scale arrays for product-line presentation variants.

**CONFIRMED:** Lookup methods include `IsHeroDataExist`, `GetName`, `GetPos`, `GetPic`, `GetScale`, `GetFlipX`, `GetParticle`, `GetHeroRandSound`, `GetHeroPittura`, `GetHeroDataByID`, `GetAllHeroId`, and `CheckChampId`. Most ID-based presentation lookups normalize through `CheckChampId` first.

**Important boundary:** `HeroConfig.lua` is a presentation/asset-layout configuration, not the authoritative source for combat attributes or skill formulas. The `ConfigData_hero` table is a separate data layer. Do not derive battle stats from sprite offsets, scale, or presentation metadata.

### 18.5 Recruitment table

**CONFIRMED:** `ConfigData_hero_recruitment.lua` contains 140 records with 140 distinct `champ_id` values. Observed raw `version` values and record counts are: 3 (46), 4 (31), 13 (24), and 14 (39).

**OPEN:** The meanings of recruitment `version` values and the exact relationship between recruitment record `id`, hero-table `id`, and `champ_id` require inspection of the recruitment UI/logic and enum/config consumers.

### 18.6 Next hero-data analysis

1. Find consumers of `ConfigData.GetData("hero")`, especially code that selects records by `champ_id`, `id`, `star`, `role`, and `aptitude`.
2. Find enum/localization definitions for the raw hero fields before assigning Vietnamese labels.
3. Trace recruitment UI/logic to explain `version` and record selection.
4. Trace evolution UI/logic to establish resource costs, requirements, and progression constraints; the mapping table alone only proves ID relationships.
5. Locate the other CN tables for hero attributes, skills, growth, breakthrough, awakening, equipment/treasure interactions, and formation bonuses. Keep combat formulas separate from presentation metadata.


## 19. CN shared configuration loader and progression tables

### 19.1 CN loader inventory

**CONFIRMED:** `config/common/data/CN/ConfigData.lua` initializes `ConfigData` and requires the following CN modules, in this order:

1. `ConfigData_c.lua`
2. `ConfigData_experience.lua`
3. `ConfigData_func.lua`
4. `ConfigData_hero.lua`
5. `ConfigData_item_access_info.lua`
6. `ConfigData_kindom.lua`
7. `ConfigData_soldier.lua`
8. `ConfigData_world_city.lua`
9. `ConfigData_world_city_road.lua`
10. `ConfigData_fog.lua`
11. `ConfigData_official.lua`
12. `ConfigData_store.lua`
13. `ConfigData_random_name.lua`
14. `ConfigData_treasure_lvlup.lua`
15. `ConfigData_token.lua`
16. `ConfigData_task.lua`
17. `ConfigData_resources_pic.lua`
18. `ConfigData_tips.lua`
19. `ConfigData_hero_recruitment.lua`
20. `ConfigData_item_transfer.lua`
21. `ConfigData_camp_city_road.lua`
22. `ConfigData_camp_city.lua`
23. `ConfigData_campaign.lua`
24. `ConfigData_guide_task.lua`
25. `ConfigData_jl_exp.lua`
26. `ConfigData_wanted_task_group.lua`
27. `ConfigData_push_message.lua`
28. `ConfigData_troop_buff.lua`
29. `ConfigData_camp_fog.lua`
30. `ConfigData_kfkingdom_division.lua`
31. `ConfigData_decoration_up_lv.lua`
32. `ConfigData_hero_evolution.lua`
33. `ConfigData_skill_evolution.lua`
34. `ConfigData_version.lua`
35. `ConfigData_nation_buff_domain.lua`
36. `ConfigData_gem_stone_lv_exp_and_activate.lua`

**Implementation consequence:** The CN configuration branch is a collection of separately named data modules loaded by a common entry point. The new project should preserve this separation at the domain/schema level, but should not execute imported Lua as server configuration. Convert verified source data into validated, versioned records with explicit schemas and provenance.

### 19.2 Newly inspected CN tables

The following files have been committed under `config/common/data/CN/` and inspected for table shape and record count.

| Source table | Records | Fields | Confirmed role / limitation |
|---|---:|---|---|
| `ConfigData_c.lua` | 185 | `id`, `intro`, `param`, `type` | Generic keyed parameters; each `param` requires consumer tracing before assigning semantics |
| `ConfigData_experience.lua` | 191 | `level`, `exp`, `champ_exp`, `reward` | Level-indexed experience and reward configuration; exact distinction between `exp` and `champ_exp` requires consumer tracing |
| `ConfigData_skill_evolution.lua` | 133 | `id`, `skill_id`, `new_skill_id` | Directed skill-ID replacement/evolution mappings; requirements and costs are not encoded in these three fields |
| `ConfigData_soldier.lua` | 24 | `id`, `type`, `intro`, `action_name` | Soldier type/action presentation mapping; combat stats are not present in this table |
| `ConfigData_treasure_lvlup.lua` | 141 | `id`, `exp` | Treasure-level experience thresholds/cost curve; consuming code must establish exact interpretation |
| `ConfigData_troop_buff.lua` | 14 | `id`, `type`, `debuff`, `name`, `pic`, `intro`, optional `param` | Troop-level buff catalogue metadata and parameter strings; not the complete runtime battle-buff implementation |
| `ConfigData_decoration_up_lv.lua` | 278 | `id`, `quality`, `lv`, `active_attr`, `exp` | Decoration level/quality progression and attribute activation markers; attribute payload/effect still requires related tables and consumers |
| `ConfigData_jl_exp.lua` | 151 | `id`, `exp` | Experience progression curve; exact subsystem denoted by `jl` remains OPEN |
 
**CONFIRMED:** The inspected Lua table fields are serialized as strings in the source, including numeric-looking IDs and values. The new database/import layer must parse numeric fields deliberately according to a per-field schema; do not globally coerce every string to a number because fields such as localization keys, action names, and compound parameter expressions are textual.

### 19.3 Evidence boundaries and unresolved semantics

- **CONFIRMED:** `ConfigData.lua` loads the above modules plus 27 additional modules listed in §19.1.
- **CONFIRMED:** `ConfigData_skill_evolution` contains the source and destination skill identifiers, but does not itself prove evolution prerequisites, resource consumption, or battle effects.
- **CONFIRMED:** `ConfigData_troop_buff` includes human-readable localization keys, icon identifiers, a debuff flag, type IDs, and optional compact parameter strings.
- **OPEN:** The consumer code for each table has not yet been traced end-to-end. In particular, the meanings of `ConfigData.c.type/param`, `experience.exp/champ_exp`, `jl_exp`, soldier `type`, decoration `active_attr`, and troop-buff parameter tokens remain unverified.
- **OPEN:** These tables do not establish the complete hero base-stat model, skill damage formula, troop initiative, or authoritative battle resolution.

### 19.4 Admin/configuration-system implications

The following are **design requirements for the Hoa Linh reimplementation**, not claims about CTXD's original server architecture:

1. Each imported configuration family must have its own schema, validation rules, and version.
2. Admin editing must operate on structured fields rather than raw Lua text or opaque serialized blobs.
3. Compound source fields such as `param` must be parsed into typed domain structures only after their grammar and consumers are understood; preserve the original raw value for traceability.
4. Every imported record should retain source provenance: APK branch (CN working baseline), source file, source record ID, import batch, and review status.
5. Configuration changes should be staged, validated, diffed, approved, and published as an immutable version. Game servers should pin or explicitly migrate to a published configuration version.
6. Runtime player state and mutable inventory/progression must be stored separately from static game-balance configuration.
7. Admin actions that alter live economy, player state, or published balance data require permission checks and audit events.

### 19.5 Next analysis pass

1. Inspect the shared configuration access layer (for example `ConfigData.GetData`, lookup/index builders, and reload logic) to learn how tables are indexed and consumed.
2. Trace the consumers of `experience`, `skill_evolution`, `soldier`, `treasure_lvlup`, `troop_buff`, `decoration_up_lv`, and `jl_exp`.
3. Inspect the remaining CN modules in §19.1, prioritizing hero stats/skills, item/equipment, progression, tasks/rewards, city/world, and economy.
4. Build an asset/UI inventory from the CTXD source tree separately from the data and battle specifications. Record screen identifiers, resource paths, UI component classes, navigation entry points, and functional dependencies.
5. Keep the master Hoa Linh architecture specification separate from source reverse-engineering notes: the latter records evidence; the former records the new system's implementation decisions and accepted requirements.


## 20. Configuration consumers mapped to game modules

### 20.1 Consumer evidence from the localized Lua source

The following direct references were found by searching the extracted localized `assets/src` tree:

| Configuration key | Consumer file | Confirmed usage context |
|---|---|---|
| `skill_evolution` | `app/battle/BattleHelper.lua` | Iterates the evolution pairs while handling skill IDs |
| `jl_exp` | `app/equipment/view/TabEquipRefine.lua` | Reads the table into local `xml` for equipment refinement UI |
| `treasure_lvlup` | `app/equipment/view/TabTreasureStrength.lua` | Assigns table to `self.treasureExp` for treasure strengthening |
| `experience` | `app/hero/view/HeroLvUpgradeView.lua` | Reads the table for hero level-up UI |
| `soldier` | `app/hero/view/TabHeroAttr.lua` | Loads soldier data in the hero attribute tab |
| `soldier` | `app/worldbase/control/WArmyMgr.lua` | Loads soldier definitions for world-army management |
| `soldier` | `app/worldpve/control/PArmyMgr.lua` | Loads soldier definitions for PvE army management |
| `decoration_up_lv` | `app/suits/view/TabSuitsLv.lua` | Reads the table for suit/decoration level progression |
| `c` | `app/worldbase/control/WSendMgr.lua` | Reads generic configuration entries in world send management |

**CONFIRMED:** These references establish that the listed configuration families are consumed by hero progression, equipment refinement, treasure strengthening, suit progression, battle skill-ID handling, and world-army/PvE army systems.

**OPEN:** The search output does not show the full consumer functions, surrounding conditions, formulas, resource costs, or server request payloads. Do not infer exact progression costs or battle semantics from the table access alone.

### 20.2 Domain map for the Hoa Linh reimplementation

The following is a proposed reimplementation domain map derived from the confirmed consumer locations; it is not a claim that CTXD uses the same server architecture:

- Hero Progression: hero experience and level-up requirements.
- Skill Evolution: mapping from old skill IDs to evolved skill IDs, with prerequisites/costs to be established from additional consumers.
- Army and Soldier Catalog: shared soldier definitions used by world-army and PvE army managers, and referenced by the hero attribute tab.
- Equipment Refinement: refinement experience progression.
- Treasure Strengthening: treasure experience progression.
- Suit/Decoration Progression: quality/level/experience and attribute activation.
- World Army Dispatch: generic `c` configuration lookup in the send-manager flow.
- Battle Skill Compatibility: battle helper's use of skill-evolution mappings.

### 20.3 Important configuration-loader gap

**OPEN:** The first search did not locate the implementation of `Config.GetData` or the generic configuration access layer. The consumer code calls `Config.GetData(...)`, while the CN data modules assign tables to `ConfigData.<table>`. The bridge between these two layers—module initialization, key normalization, indexing, caching, and lookup behavior—must be located before specifying an equivalent server-side repository/API contract.

### 20.4 Next inspection

1. Locate the source file that defines `Config.GetData` and any initialization/index-building code.
2. Inspect the complete consumer functions in the nine files listed above, including adjacent helper methods and server request calls.
3. Trace `troop_buff` consumers by searching for buff IDs, icon/name keys, and the table's configuration registration mechanism; absence of a direct `GetData("troop_buff")` match does not prove the table is unused.
4. Keep UI behavior, client-side presentation, and authoritative server rules as separate evidence categories.


## 21. Config access layer (CONFIRMED)

Source: `config/common/Config.lua` (uploaded from localized client source).

### 21.1 Initialization and data registry

- `require "src.app.common.config.ConfigData"` loads the aggregate config-data module.
- `Config.xml = ConfigData or {}` assigns the aggregate registry to the Config access layer.
- `Config.Init()` builds two hero lookup tables:
  - `Config.tHERO_ID = Config.GetDataWithId("hero", "id")`
  - `Config.tCHAMP_ID = Config.GetDataWithId("hero", "champ_id")`

### 21.2 Access methods

- `Config.GetData(key)` returns `Config.xml[key]` directly. It does not clone, validate, or guard against a missing key.
- `Config.GetDataWithId(key, id)`:
  1. Reads the source table through `GetData`.
  2. Checks whether the first row contains the requested field, using `tostring(id)`.
  3. Iterates with `ipairs`.
  4. Builds a new lookup table keyed by `v[tostring(id)]`, with each value pointing to the original row.
- Duplicate keys overwrite earlier rows because assignment is performed in iteration order.
- The lookup table itself is rebuilt on every call; this implementation contains no general-purpose index cache.
- The implementation assumes a non-empty array-like table. Missing data or an empty table can fail before a controlled error is returned.

### 21.3 Evidence-based limitations

- CONFIRMED: only hero ID and champ_id indexes are explicitly retained by `Config.Init()`.
- CONFIRMED: other callers of `GetDataWithId` receive newly constructed lookup tables unless the caller stores them.
- OPEN: exact startup ordering and the call site for `Config.Init()`.
- OPEN: whether any upstream loader normalizes row keys, validates duplicate IDs, or guarantees non-empty arrays.
- OPEN: whether server-side authoritative configuration uses the same schema or different data sources.

### 21.4 Hoa Linh design implications (proposal, not CTXD behavior)

Implement a typed configuration registry with:
- schema validation before activation;
- explicit primary and alternate indexes;
- duplicate-key and missing-key diagnostics;
- immutable, versioned config snapshots;
- cached indexes built once per config version;
- atomic publish/rollback and audit history in Admin;
- separation between client presentation data and server-authoritative gameplay parameters.

Do not reproduce CTXD's silent overwrite behavior for duplicate IDs. Treat duplicate primary keys as a publish-blocking validation error.


## 22. Configuration domains and regional selection (CONFIRMED)

Sources: `config/source/data/CN/ConfigData.lua`, `config/source/ConfigData.lua`, `config/source/ProductLine.lua`, `config/source/GameConfig.lua`, and `config/source/StaticData.lua`.

### 22.1 CN configuration module inventory

The CN loader requires 36 data modules (excluding the loader itself):

- Core/general: `c`, `func`, `tips`, `version`, `random_name`, `push_message`.
- Heroes and combat: `hero`, `hero_evolution`, `skill_evolution`, `soldier`, `troop_buff`.
- Progression/equipment: `experience`, `jl_exp`, `treasure_lvlup`, `decoration_up_lv`, `gem_stone_lv_exp_and_activate`.
- Items/economy: `item_access_info`, `item_transfer`, `store`, `token`.
- Tasks/content: `task`, `guide_task`, `wanted_task_group`, `campaign`.
- World/map: `world_city`, `world_city_road`, `fog`, `kindom`, `official`, `kfkingdom_division`, `nation_buff_domain`.
- Camp/PVE map: `camp_city`, `camp_city_road`, `camp_fog`.
- Presentation resources: `resources_pic`.

The repository directory listing contains the loader and all 36 required CN module files. This confirms the CN loader's declared dependency set is present in the uploaded tree.

### 22.2 Regional data selection

The top-level `ConfigData.lua` selects a regional loader using `ProductLine.UseNation`:
- Taiwan -> HK
- Korea -> KOR
- Vietnam -> VN
- Indonesia -> IDN
- Singapore -> XM
- Japan -> JP
- America -> EN
- Otherwise -> CN

In `ProductLine.lua`, build channels 411/412 set `UseNation = "Vietnam"`; build channel 701 follows the default branch and does not assign a regional nation. Therefore the known localized package channel 701 resolves to the CN loader, consistent with the selected CN analysis baseline.

### 22.3 Runtime product/server routing

`GameConfig.lua` maps build-channel groups to product IDs and configures the file-server host. For example, channel 701/702 maps to product_id 70; the Vietnam 411/412 group maps to product_id 41. This is a separate concern from the regional Lua data loader: channel-to-product routing and nation-specific config selection are related through build-channel values but are not the same mechanism.

Operational caution: endpoint values in the reverse-engineered client are historical client configuration and must not be reused as Hoa Linh production infrastructure.

### 22.4 Separate XML static-data loader

`StaticData.lua` is a distinct data path:
- XML files are loaded from `Data/Game/Config/`.
- `GetStaticData(file)` lazily loads each XML file on first access.
- Parsed rows are cached in `StaticData.xml[file]`.
- XML attributes are copied into row tables as string properties.

This means CTXD has at least two configuration domains to inventory independently:
1. Lua table modules loaded through `ConfigData` / `Config`.
2. XML static tables loaded lazily through `StaticData`.

### 22.5 Hoa Linh architecture implications (proposal)

Admin configuration should distinguish:
- deployment/server routing (environment, region, server group);
- regional content packs and locale;
- gameplay balance tables;
- static content and presentation metadata;
- client-only resources versus server-authoritative rules.

Use explicit environment and region records rather than implicit build-channel conditionals. Keep endpoints and credentials in deployment secrets/configuration, never in game balance tables. Each published config pack should declare schema version, region, compatible game build, content checksum, and activation status.

## 23. Feature unlock, store, and task consumer trace (CONFIRMED / PARTIAL)

Sources are the uploaded consumer files under `analysis/consumers/app/` and CN tables under `config/source/data/CN/`. This section records client-observed contracts only; it does not claim access to server implementation.

### 23.1 Feature unlock state is server-owned

- `UnLockMgr` loads static feature metadata from `Config.GetData("func")`, but initializes the player's unlocked feature list separately from a server-provided list.
- Unlock pushes carry the feature identifier in `data.num`; the client appends it to the local unlocked set and removes matching lock marks.
- `GetUnLockState` is a membership check, with `-1` treated as always unlocked.
- The `conditions` field is displayed as explanatory text. No expression evaluator is present in the inspected consumer.
- `FunctionNewMgr` matches pushed `itemId` to `func_id`; catalog `show == 0` determines whether the unlock announcement is queued.
- `UIPowerAccess` obtains stronger-way recommendations from `player@getStrongerWays`; the response includes unlock/presentation metadata such as `opened` and `limitFunc`.

### 23.2 Store operations are delegated to StoreData

- Store category selection is delegated to `StoreConstant.GetTypes`.
- List loading is initiated with `name = "getList"` and the selected store `type`.
- Purchase is initiated with `name = "buy"`, a server-facing `storeId`, and requested `num`.
- The client performs preliminary checks for remaining purchase count, eligibility/cost, and quantity selection. It refreshes the displayed inventory/currency after a successful data-manager response.
- The CN static store table has 272 records and fields `id`, `type`, `items`, `times`, `cost`, and optional `limit`. `type` has 30 distinct values. Reward, cost, and limit descriptors are encoded as strings.
- `StoreData.lua` and `StoreConstant.lua` were not present in the uploaded consumer directory, so exact parsing, response shape, reset windows, and store category mapping remain OPEN.

### 23.3 Ordinary mission protocol

The client defines task-list types 3 (main), 4 (achievement), 5 (daily), and 10 (branch), with player states 1 (not accepted), 2 (in progress), 3 (finished and reward claimed), and 4 (failed).

- `task@getList` accepts a task type and returns `data.tasks`; daily task data also includes `dailyLive`.
- `push@taskRequestChange` updates an objective/request by `taskVid` and `requestId`, including current and required progress.
- `push@taskChange` updates task-level state.
- `task@getRewards` accepts `type` and `vid`; the successful response exposes `rewardList`.
- Daily activity uses `push@dailyLiveness` and `task@getDailyTaskBoxReward`.

The static task table is a separate domain: 757 rows with `id`, `type`, `sub_type`, `intro`, `access`, `next_task_id`, and optional `name`. Its raw config type distribution (3/4/7/14) is not the same enum as the mission list type values. In particular, `WRwjxMgr` selects config rows where `type == "14"` and indexes them by `id` for guided world-task presentation. Every CN task row has a `next_task_id`; `0` is used as a terminal sentinel, and all non-zero targets resolve within the table. The four type-14 rows form `15001 -> 15002 -> 15003 -> 15004 -> 0`.

### 23.4 Nation and cross-server activities

Nation task managers are driven by server snapshots and push events. The inspected code routes edict retrieval through normal, cross-server, and expedition namespaces, and uses a separate reward endpoint for expedition rewards. These managers establish client-visible fields and event names, but not the authoritative scheduling, round resolution, scoring, eligibility, or reward calculation.

### 23.5 Battle/game-server implications

1. Feature definitions, per-player unlock grants, and unlock announcement policy must be separate entities.
2. Store purchase must be validated and committed atomically by the game server; client affordability/limit checks are advisory only.
3. Task definitions, player task instances, objective progress, transitions, and reward claims must be separate records/services.
4. Task reward claims and store purchases must be idempotent and transactionally coupled to currency/inventory ledgers.
5. Nation and cross-server activities require separate server-owned domain state and schedules, even if they reuse common objective and reward primitives.
6. Keep the original client protocol names as reverse-engineering evidence only. Hoa Linh should expose versioned, typed APIs rather than reproduce undocumented transport envelopes.

### 23.6 Open evidence

- Upload `StoreData.lua` and `StoreConstant.lua` to determine exact store category mapping and response parsing.
- Trace server handlers for store, ordinary task, unlock, and nation-task requests.
- Inspect the four type-14 task definitions and the corresponding model/view consumers.
- Determine whether `next_task_id` supports branching and whether task progression is server-selected.
