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
