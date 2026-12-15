# Configuration & Admin Management Specification

Status: **Analysis baseline / draft v1**
Reference dataset: localized CTXD client, CN configuration branch.
Purpose: document observed data structures and define a safer, server-authoritative configuration management system for Tam Quốc Truyền Kỳ – Hoa Linh.

> Evidence labels: **CONFIRMED** = directly visible in uploaded source or previously traced consumer code; **INFERENCE** = strongly suggested by structure/usage but not fully proven; **OPEN** = requires consumer/server tracing. CTXD is a reference for analysis, not an implementation template to copy verbatim.

---

## 1. Scope

This document covers four initial configuration domains:

1. Hero catalog and hero variants.
2. Function catalog / feature visibility metadata.
3. Store offers and purchase descriptors.
4. Task definitions and task-chain metadata.

It also defines the first Admin requirements for authoring, validation, versioning, approval, publishing, rollback, and audit.

Out of scope for this pass:
- Full server-side reward grant and purchase transaction implementation.
- Exact meanings of every numeric enum in CTXD.
- Full task completion-condition engine.
- Exact purchase limits/reset periods.
- Localization string dictionary contents.
- Production game balance values for Hoa Linh.

## 2. Source inventory and measured shape

| Source table | Parsed rows | Distinct key / enum facts |
|---|---:|---|
| `hero` | 1,090 | 254 distinct `champ_id`; all 1,090 `id` values unique |
| `func` | 78 | 75 `show=1`, 3 `show=0`; 77 rows have `pic` |
| `store` | 272 | 30 distinct `type` values; 48 rows contain `limit` |
| `task` | 757 | `type` values 3/4/7/14; 188 rows have `next_task_id=0`; no duplicate `id` observed |

All fields in these Lua tables are serialized as quoted strings. The Admin import layer must preserve source text and apply schema-aware parsing; it must not globally coerce every numeric-looking string.

## 3. Hero catalog

### 3.1 Observed fields

Source: `config/source/data/CN/ConfigData_hero.lua`.

| Field | Observed role | Confidence |
|---|---|---|
| `id` | Unique row/variant identifier; used by ID lookup | CONFIRMED |
| `champ_id` | Shared hero identity across multiple rows; indexed separately by client | CONFIRMED |
| `pic` | Art/resource key such as `zhenji`, `zhanghe` | CONFIRMED |
| `name` | Localization key, commonly `fromserver_hero_...` | CONFIRMED |
| `intro` | Localization key for hero description | CONFIRMED |
| `extra_intro` | Additional localization key | CONFIRMED |
| `aptitude` | Numeric-looking quality/aptitude category | CONFIRMED as field; exact scale semantics OPEN |
| `role` | Numeric-looking role/class category | CONFIRMED as field; enum labels OPEN |
| `star` | Variant progression value; sample hero has rows for stars 1–7 | CONFIRMED |
| `nation` | Numeric-looking faction/nation category | CONFIRMED as field; enum labels OPEN |
| `sex` | Numeric-looking sex/gender category | CONFIRMED as field; enum mapping OPEN |
| `if_show` | Display/list visibility flag | INFERENCE, supported by field name and values |
| `if_hero` | Hero-vs-other-entity classification flag | INFERENCE, supported by field name and values |

### 3.2 Identity model

- `id` is the unique configuration-row key.
- `champ_id` groups multiple rows belonging to a shared hero identity.
- Example: the Zhenji rows use `champ_id=1` and have distinct `id` values for star values 1 through 7.
- The data contains 1,090 rows but only 254 distinct `champ_id` values. Therefore the Admin must not model one row as one hero without preserving the parent/variant distinction.
- `hero_evolution` is a related mapping table: it contains `id`, `champ_id`, and `new_id`; observed mappings include base IDs to evolved IDs and later evolution stages. Exact progression eligibility/cost rules are outside this table and remain OPEN.
- `hero_recruitment` links `champ_id` to a `version` and a row `id`; it is a recruitment-pool/configuration relation, not the hero's primary identity. The meanings of version codes require consumer tracing.

### 3.3 Data-quality observations

- All `id` values are unique in the inspected CN dataset.
- 254 distinct `champ_id` values exist.
- Observed star values: 1 through 7.
- Observed `if_show` values: 731 rows set to 1 and 359 set to 0.
- Observed `if_hero` values: 1,078 rows set to 1 and 12 set to 0.
- There are records where `name` or descriptive localization fields are absent; the import must allow optional descriptive fields but require identity and gameplay classification fields according to the final schema.

### 3.4 Admin requirements — Heroes

Admin should provide:
- Hero identity list grouped by `champ_id`.
- Variant editor grouped by `id` and `star`.
- Preview of `pic` resource resolution and localized name/description.
- Filters for nation, role, aptitude, star, visibility, and hero classification.
- Related panels for evolution mappings and recruitment-pool membership.
- Validation for duplicate `id`, orphan variant groups, invalid evolution targets, missing resource keys, invalid enum values, and missing required localization keys.

Do not infer the meaning of role/nation/aptitude numeric codes from the number alone. Maintain enum dictionaries with provenance and only enable human-readable labels after the client/server consumer confirms them.

## 4. Function catalog and feature visibility

Source: `config/source/data/CN/ConfigData_func.lua`.

### 4.1 Observed fields

| Field | Observed role | Confidence |
|---|---|---|
| `func_id` | Function identifier; expected lookup key | CONFIRMED |
| `func_name` | Localization key for function name | CONFIRMED |
| `func_desc` | Localization key for description | CONFIRMED |
| `conditions` | Localization-style key in this dataset; not proven to be executable unlock logic | CONFIRMED as stored value; semantics OPEN |
| `pic` | Optional icon/resource key | CONFIRMED |
| `show` | Visibility flag, values 0/1 | CONFIRMED |

### 4.2 Observations and limits

- 78 records exist; 75 have `show=1`, 3 have `show=0`.
- 77 records have `pic`; one row lacks it.
- `func_name`, `func_desc`, and `conditions` contain keys such as `fromserver_func_10001`, `fromserver_func_20001`, and `fromserver_func_30001`.
- This is evidence of localization-key indirection. It does **not** prove that `conditions` contains the actual unlock predicate.
- Prior consumer search found `func` reads in `FunctionNewMgr.lua`, `UnLockMgr.lua`, and `UIPowerAccess.lua`. The complete consumer implementations have not yet been uploaded to this repository, so exact visibility, unlock, and navigation behavior remains OPEN.

### 4.3 Admin requirements — Functions

Admin should separate three concepts that the source appears to conflate or leave implicit:
1. **Catalog metadata:** stable function code, display name, description, icon.
2. **Presentation state:** whether the function appears in a menu, shortcut, or guide.
3. **Unlock policy:** server-evaluated condition expression, with explicit condition type and parameters.

Required features:
- Function catalog with stable immutable code.
- Icon preview and localization-key resolution.
- Separate toggles for catalog active state and player-facing visibility.
- Unlock-policy builder with typed conditions (e.g. player level, quest completion, feature prerequisite), not free-form executable Lua.
- Preview/simulation against a test player profile.
- Validation for duplicate function IDs, missing icon/localization references, circular prerequisites, and references to nonexistent functions or quests.

Do not treat the source `conditions` localization key as the actual unlock rule until the relevant consumer or server code confirms it.

## 5. Store offers

Source: `config/source/data/CN/ConfigData_store.lua`.

### 5.1 Observed fields

| Field | Observed role | Confidence |
|---|---|---|
| `id` | Unique offer/configuration-row identifier | CONFIRMED |
| `type` | Store/category grouping code; values 1–30 | CONFIRMED as grouping field; labels OPEN |
| `items` | Reward/product descriptor | CONFIRMED |
| `times` | Numeric-looking purchase quantity/count parameter | CONFIRMED as field; exact meaning OPEN |
| `cost` | Price descriptor | CONFIRMED |
| `limit` | Optional purchase/eligibility restriction descriptor | CONFIRMED as field; enforcement/reset semantics OPEN |

### 5.2 Descriptor grammar observed

Examples in the dataset:
- Item/reward descriptors: `item,1021,5`, `gold,100000`, `soul,300`, `token,2,1`, `randomWeight,3001`, `dynamic,1`.
- Cost descriptors: `diamond,10`, `repute,1500`, `contribute,1500`, `item,5500,1`, and other currency identifiers.
- Limit descriptors: `official,20`, `forceLv,1`, `playerLevel,48`, `storeLv,1`, `kindom,1;canBuyToken,3`.

These are compact string protocols, not plain labels. A comma-separated descriptor may contain a resource type and one or more parameters; semicolon-separated limit strings can encode multiple constraints. Exact arity and semantics must be traced before importing into a production schema.

### 5.3 Admin requirements — Store

Admin should provide:
- Offer list filtered by store category/type, item, currency, and status.
- Structured product/reward builder (resource type + resource ID + quantity).
- Structured price builder (currency/resource + amount).
- Purchase-limit builder supporting multiple typed constraints.
- Explicit purchase count/quantity field with documented semantics.
- Start/end schedule, region/server scope, player eligibility, and publication status for Hoa Linh.
- Preview of final offer as seen by the player.
- Transaction-safe validation: price must be nonnegative; reward quantity positive; referenced item/currency must exist; limit policy must be internally consistent.

For Hoa Linh, do not store arbitrary delimiter strings as the canonical database model. Store normalized typed records and generate client-compatible payloads only at the adapter boundary if needed.

**Critical security rule:** the client may display price and offer details, but the server must independently validate price, eligibility, purchase limits, currency deduction, and reward grant in one atomic transaction. Client-supplied price or reward values are never authoritative.

## 6. Task definitions

Source: `config/source/data/CN/ConfigData_task.lua`.

### 6.1 Observed fields

| Field | Observed role | Confidence |
|---|---|---|
| `id` | Unique task-definition identifier | CONFIRMED |
| `type` | Task category/type code | CONFIRMED as enum field; labels OPEN |
| `sub_type` | Secondary task classification | CONFIRMED as enum field; labels OPEN |
| `intro` | Localization key for task text | CONFIRMED |
| `access` | Navigation/action descriptor; examples name client managers/scenes | INFERENCE |
| `next_task_id` | Link to a subsequent task; 0 used as terminal/no-next marker in observed rows | CONFIRMED as link field; full chain semantics OPEN |
| `name` | Optional localization key, present only in a small subset of rows | CONFIRMED |

### 6.2 Observed distribution

- 757 rows.
- `type=3`: 134 rows.
- `type=4`: 447 rows.
- `type=7`: 172 rows.
- `type=14`: 4 rows.
- `next_task_id=0`: 188 rows.
- No duplicate `id` values observed.
- 675 rows have an `access` descriptor.
- Examples of `access` prefixes include `WorldScene`, `EmperorCityScene`, `ChapterMgr`, `SacrificeMgr`, `HeroMgr`, `EquipmentMgr`, `ChargeMgr`, and `StoreMgr`.

The values in `access` appear to describe where/how the client can navigate to a relevant feature. They must not be executed as arbitrary method names on the server. The enum meanings for `type` and `sub_type` remain OPEN.

### 6.3 Task relationships

- `next_task_id` indicates a directed task relationship and can be used to construct task chains.
- The Admin must detect missing target IDs, self-links, cycles, and invalid cross-chain transitions.
- A task chain is not necessarily a simple linear sequence; this must be checked against the task manager and server response logic.
- The `access` field is presentation/navigation metadata and should be separated from task completion predicates.
- Completion conditions and rewards are not fully represented by the observed fields in this table; likely additional server payloads or other tables are involved. Do not invent them from `intro` or `access`.

### 6.4 Admin requirements — Tasks

Admin should provide:
- Task catalog with filters for type, subtype, ID, and publication state.
- Chain/graph visualization using `next_task_id`.
- Localized text preview.
- Typed navigation target selector instead of raw `access` strings.
- Separate task activation, availability window, and player eligibility policy.
- Completion-condition editor and reward editor backed by explicit schemas (to be specified after tracing server payloads).
- Validation for duplicate IDs, missing next-task targets, cycles, orphan tasks, invalid enum values, broken navigation targets, missing localization keys, and unreachable chains.
- Dry-run simulation for a test player, including progression from one task to the next.

## 7. Cross-domain relationships

| Relationship | Evidence | Admin handling |
|---|---|---|
| Hero identity → hero variants | `champ_id` groups multiple `hero.id` rows | Parent/child editing |
| Hero → evolution mapping | `hero_evolution.champ_id/new_id` | Referential integrity and graph validation |
| Hero → recruitment pool | `hero_recruitment.champ_id/version` | Pool membership editor |
| Function → unlock policy | `func.conditions` localization key; consumer code still needed | Keep metadata and policy separate |
| Store offer → item/currency | `items` and `cost` descriptors | Foreign-key validation to item/currency catalogs |
| Store offer → limit policy | optional `limit` descriptor | Typed multi-rule editor |
| Task → next task | `next_task_id` | Graph and chain validation |
| Task → navigation target | `access` descriptor | Typed route registry |

## 8. Proposed Hoa Linh configuration data model

Canonical model (conceptual; final physical schema follows database design):

- `config_pack`: id, code, version, region, environment, game_build_min, game_build_max, status, checksum, created_by, approved_by, published_at.
- `config_release`: immutable snapshot reference, pack version, schema version, release notes, checksum.
- `hero_definition`: stable hero code, localization keys, resource key, nation, role, sex, aptitude, visibility/classification flags.
- `hero_variant`: hero definition ID, variant code, star/tier, progression attributes, status.
- `hero_evolution_rule`: source hero/variant, target hero/variant, requirements, costs, order.
- `recruitment_pool_entry`: pool ID, hero reference, weight/rate, availability window, region.
- `function_definition`: stable function code, name/description keys, icon key, display metadata.
- `feature_unlock_rule`: function reference, typed condition group, priority, effective window.
- `store_offer`: stable offer code, category, title key, availability, schedule, status.
- `store_offer_reward`: offer reference, resource type/reference, quantity.
- `store_offer_price`: offer reference, currency type/reference, amount.
- `store_purchase_limit`: offer reference, typed limit rule, limit value, reset policy.
- `task_definition`: stable task code, type/subtype, text keys, navigation target, status.
- `task_transition`: source task, target task, transition condition/order.
- `task_condition`: task reference, typed completion predicate, parameters.
- `task_reward`: task reference, resource type/reference, quantity.
- `localization_entry`: locale, key, text, review status.
- `asset_reference`: resource key, asset path, asset type, checksum, availability.
- `config_audit_log`: actor, action, entity, before/after snapshot, timestamp, reason.
- `config_approval`: release, author, reviewer, decision, timestamp, comment.

All configuration entities must have immutable internal primary keys and stable business codes. Published releases are immutable; edits create a new draft version.

## 9. Admin workflows and permissions

### 9.1 Workflow

1. Create a draft config pack.
2. Import or create records.
3. Validate schema and cross-references.
4. Preview affected player-facing screens and progression.
5. Run simulation/test fixtures.
6. Submit for review.
7. Reviewer approves or rejects with comment.
8. Publish an immutable release.
9. Monitor errors/metrics.
10. Roll back by activating a prior release; never mutate a published snapshot.

### 9.2 Role model

- **Viewer:** read configuration and release history.
- **Editor:** create/edit drafts and run validation.
- **Reviewer:** approve/reject drafts; cannot approve their own changes.
- **Publisher:** activate approved releases and roll back.
- **Super Admin:** manage permissions and emergency controls.

Sensitive economy settings, store prices, paid offers, reward grants, and progression multipliers require stronger approval and audit policies.

## 10. Validation and release gates

A release cannot publish unless:
- All required fields and types validate.
- Primary keys and stable codes are unique.
- All foreign references resolve.
- Enum values exist in a versioned enum registry.
- Localization keys and asset references resolve for required locales/builds.
- Task graph and hero evolution graph pass cycle/target checks.
- Store reward and cost definitions are valid and server-side enforceable.
- No unsupported executable expressions or raw Lua snippets are present.
- A schema migration/compatibility check passes.
- The release checksum and immutable snapshot are generated.

Warnings may be allowed for optional art/text fields, but missing gameplay-critical references are blocking errors.

## 11. Runtime architecture and security

- Admin writes drafts only; it does not directly mutate live game state.
- API validates authorization and draft operations.
- Config service validates, versions, snapshots, and publishes packs.
- Game server loads an immutable, versioned config snapshot.
- Client receives only fields needed for presentation and interaction.
- Server remains authoritative for unlocks, task completion, purchase checks, currency changes, rewards, hero progression, and all competitive outcomes.
- Publish should be atomic: all game-server instances switch to the same release version or remain on the previous version.
- Every player transaction should record the config version used for the decision.
- Keep environment endpoints, credentials, signing keys, and secrets outside game configuration data.

## 12. Open investigations before implementation

1. Upload `StoreData.lua` and `StoreConstant.lua`, then inspect their parsers, store type routing, response contracts, and refresh/reset behavior.
2. Trace server-side handlers for feature unlock grants, store listing/purchase, ordinary task progress/reward claims, and nation/cross-server task endpoints.
3. Inspect localization dictionaries for `fromserver_hero_*`, `fromserver_func_*`, and `fromserver_task_*` to distinguish display keys from rule identifiers.
4. Trace item and currency definitions to validate every store reward/cost reference.
5. Inspect all four config task rows with `type == "14"` and their consumers to establish the complete guided-task lifecycle.
6. Determine whether `next_task_id` is a strict linear edge or supports server-selected branching; validate all task graph references.
7. Confirm whether CN and other regional tables share schemas and whether data IDs remain stable across regions.

## 13. Current implementation decision

Proceed with **Admin + server configuration foundation first**. Implement the generic config-pack, draft, validation, approval, audit, publish, and rollback infrastructure before building specialized hero/store/task screens. Do not hard-code CTXD enum assumptions into the new engine. Resolve each enum through consumer tracing and explicit Hoa Linh design decisions.

## 14. Consumer-traced behavior: feature unlocks, stores, and tasks (CONFIRMED / PARTIAL)

This section records behavior verified from the uploaded client consumers. It deliberately separates static configuration from player-specific state returned by the server.

### 14.1 Feature catalog and unlock state

**Sources:** `ConfigData_func.lua`, `FunctionNewMgr.lua`, `UnLockMgr.lua`, and `UIPowerAccess.lua`.

- The function catalog contains 78 rows and exposes the fields `func_id`, `func_name`, `func_desc`, `conditions`, `pic`, and `show`.
- `UnLockMgr.Init()` loads the catalog through `Config.GetData("func")`.
- The actual unlocked set is initialized separately by `UnLockMgr.InitList(list)`, whose input is server-provided player state. A server push with `data.num` appends the corresponding `funcId` to this local set and removes matching lock marks.
- `GetUnLockState(funcid)` checks membership in that server-provided set; `-1` is treated as always unlocked.
- `conditions` is used as the text shown when a locked control is selected. The inspected consumer does not parse it as a rule expression.
- `FunctionNewMgr` receives newly unlocked function records individually. It joins each pushed `itemId` to `func.func_id`; a matching catalog row with `show == 0` is queued for the unlock announcement UI. This is presentation behavior, not the authoritative unlock decision.
- `UIPowerAccess` requests `player@getStrongerWays`. Its response supplies per-entry fields including `accessTips`, `formPointName`, `opened`, `limitFunc`, `type`, `itemId`, and `pic`. The client uses `limitFunc` to look up the explanatory `conditions` string and uses `opened` to select the UI state.

**Hoa Linh requirements:**
- Model feature definitions separately from per-player unlock grants.
- Store unlock predicates as typed, versioned rules evaluated by the game server; do not treat localized `conditions` text as executable logic.
- Represent unlock events idempotently and persist the grant source, timestamp, actor/system, and config version.
- Keep announcement policy (whether and how to show an unlock notification) separate from the unlock itself.
- Validate that every feature reference used by access entries resolves to a feature definition.

### 14.2 Store catalog and purchase flow

**Sources:** `ConfigData_store.lua` and `StoreMgr.lua`.

The CN store table contains 272 rows. Its observed fields are:

| Field | Observed representation | Current interpretation |
|---|---|---|
| `id` | Numeric-looking string | Static offer/row identifier |
| `type` | Numeric-looking string | Store category/type selector; 30 distinct values occur |
| `items` | Comma-delimited string | Reward descriptor; observed prefixes include `randomWeight`, `gold`, `item`, and `soul` |
| `times` | Numeric-looking string | Quantity/count parameter; exact server meaning remains open |
| `cost` | Comma-delimited string | Currency/resource descriptor; 22 distinct prefixes occur |
| `limit` | Optional comma-delimited string | Purchase restriction descriptor; observed prefixes include `official`, `forceLv`, `nga`, `contend`, `kindom`, `playerLevel`, and `storeLv` |

The consumer establishes the following request flow:

1. `StoreMgr.SetEnterTypes(type)` delegates category selection to `StoreConstant.GetTypes(type)`.
2. Selecting a category sends a list request represented by `{name = "getList", type = curStoreType}` through `StoreData:LoadListDatas()`.
3. The UI is populated from returned item, currency, and refresh data.
4. Before purchase, the client checks remaining purchase count and calls `CheckValidByIndex(index)`. Some store categories permit selecting a purchase quantity.
5. A purchase request is represented by `{name = "buy", storeId = ..., num = ...}` and sent through `StoreData:LoadBuyData()`.
6. The client refreshes item/currency presentation only after the data manager reports success.
7. Refresh operations use the data manager's refresh path and display a limit/cost confirmation when required.

**Important boundary:** `StoreData.lua`, `StoreConstant.lua`, and the server implementation were not included in the uploaded consumer set at the time of this analysis. Therefore the exact transport envelope, server response schema, store-type mapping, reset windows, limit semantics, and meaning of `times` are not yet confirmed. Client-side checks are UX safeguards only; the server must revalidate stock, eligibility, limits, currency, price, and reward grant atomically.

**Hoa Linh requirements:**
- Normalize offers, reward bundles, currency costs, eligibility predicates, purchase limits, reset policies, and store placement into typed entities.
- Use explicit reward/cost line items rather than comma-delimited strings.
- Define whether an offer is single-purchase, quantity-based, refreshable, time-limited, or stock-limited.
- Make purchase processing transactional and idempotent; persist the price/config version actually charged.
- Treat all client-calculated affordability and remaining-count values as advisory.

### 14.3 Task catalog and player task lifecycle

**Sources:** `ConfigData_task.lua`, `MissionMgr.lua`, `MissionViewMgr.lua`, and `WRwjxMgr.lua`.

The CN task table contains 757 rows with observed fields `id`, `type`, `sub_type`, `intro`, `access`, `next_task_id`, and optional `name`. Observed `type` distribution is 3: 134 rows, 4: 447 rows, 7: 172 rows, and 14: 4 rows. Observed `sub_type` values are 0 and 1. Every row has a `next_task_id` field; the inspected CN data uses `0` as a terminal sentinel, and every non-zero target resolves within the 757-row table. The four type-14 records form the observed chain `15001 -> 15002 -> 15003 -> 15004 -> 0`. These raw config `type` values must not be conflated with the player task-list request types below.

The mission client defines a separate task-list type enum:
- 3 = main task;
- 4 = achievement task;
- 5 = daily task;
- 10 = branch task.

Player task states are:
- 1 = not accepted;
- 2 = in progress;
- 3 = finished and reward already claimed;
- 4 = failed.

The observed protocol and state flow:

- List request: `task@getList` with `{type = taskType}`; successful responses expose `data.tasks`. Daily-task responses additionally populate `dailyLive`.
- Progress push: `push@taskRequestChange` carries task type, task VID, request ID, current value, required value, request name, and completion state. The client updates the matching request in its cached task.
- Task-state push: `push@taskChange` replaces/updates the task record for the relevant task type and task VID.
- Reward request: `task@getRewards` with `{type = taskType, vid = vid}`; successful responses expose `rewardList`.
- Daily activity progress uses `push@dailyLiveness`; activity chest rewards use `task@getDailyTaskBoxReward` with the configured activity-level ID.
- Task UI data is cached by task type and task VID; the client uses server state and completion flags to determine actionable/red-point presentation.

`WRwjxMgr` separately loads `Config.GetData("task")` and indexes rows whose config `type == "14"` by config `id`. It receives guided-task progress objects containing `taskId`, `taskVid`, and `requestList`. Its visibility is gated by player level (shown in a level window above 11 and below 20; cleared at level 20 or above). This confirms that task config type 14 is consumed by a dedicated world-guidance path, not by the four mission list types as a simple one-to-one enum.

**Hoa Linh requirements:**
- Separate immutable task definitions from per-player task instances and progress events.
- Model task objectives as typed predicates with explicit target, current progress, completion policy, and reset scope.
- Model task transitions as a directed graph. Validate missing targets, unintended cycles, unreachable definitions, and ambiguous branching.
- Keep task acceptance, completion, reward claim, failure, and expiry as server-authoritative state transitions.
- Make reward claims idempotent and transactional; never infer claim eligibility from a client completion flag.
- Separate ordinary missions, guided/world tasks, nation tasks, and cross-server activities into explicit task domains while sharing reusable objective/reward primitives.

### 14.4 Nation and cross-server task domains

**Sources:** `WNTaskMgr.lua`, `NationTaskUIMgr.lua`, `NationTaskMgr.lua`, `KfgzTaskMgr.lua`, `KfyzTaskMgr.lua`, and `AllStarGameTaskMgr.lua`.

- The world task manager consumes nation-task snapshots and push events, including task ID, turn/task state, request progress, and edict progress.
- Edict data includes a request list, serial/serial ceiling, completion state, and a separate state value used by red-point logic.
- Edict retrieval is routed to different request namespaces for normal nation, cross-country, cross-server expedition, and other modes (for example `nation@getEdictTask`, `cross@nation@getEdictTask`, and `yz@nation@getEdictTask`).
- Nation-task UI managers subscribe to distinct push namespaces for normal, cross, expedition, and other regional modes.
- Cross-server expedition reward claiming is represented by `yz@getNationTaskReward` with `{target = id}`.
- The inspected manager files mostly coordinate views and push-driven state; they do not establish the authoritative scoring, scheduling, matching, or reward rules.

**Design boundary:** These activities should be separate domain modules with server-owned schedules, scopes, participants, rounds, scoring, and reward ledgers. Do not fold them into the ordinary `task_definition` table solely because the UI labels all of them as tasks.

### 14.5 Remaining evidence required

1. Upload and inspect `StoreData.lua`, `StoreConstant.lua`, and relevant store views to confirm store type routing, request envelopes, response fields, and refresh behavior.
2. Trace server-side handlers (if available) for `getList`, `buy`, `task@getList`, `task@getRewards`, and nation-task endpoints.
3. Inspect all four type-14 task rows and their UI/model consumers to determine the exact guided-task semantics.
4. Inspect localization and navigation consumers for `conditions`, `intro`, `access`, and `next_task_id`.
5. Verify task graph integrity and identify whether `next_task_id` supports linear progression only or server-selected branching.
6. Inspect daily activity-level definitions and reward claim state transitions.

