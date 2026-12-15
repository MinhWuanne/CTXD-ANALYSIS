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

1. Trace server-side handlers to confirm the authoritative store response schema, refresh/reset policy, purchase transaction semantics, and special mystery-store rules. The client model, category registry, and all four store views are now uploaded and consumer-traced.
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

1. Inspect relevant store views and server handlers to confirm presentation-only fields, response schemas, refresh/reset policy, and authoritative purchase semantics; `StoreData.lua` and `StoreConstant.lua` are now uploaded and traced.
2. Trace server-side handlers (if available) for `getList`, `buy`, `task@getList`, `task@getRewards`, and nation-task endpoints.
3. Inspect all four type-14 task rows and their UI/model consumers to determine the exact guided-task semantics.
4. Inspect localization and navigation consumers for `conditions`, `intro`, `access`, and `next_task_id`.
5. Verify task graph integrity and identify whether `next_task_id` supports linear progression only or server-selected branching.
6. Inspect daily activity-level definitions and reward claim state transitions.



### 14.6 Store module trace: category routing, transport, cache mutation, and validation

**Sources:** `StoreMgr.lua`, `StoreData.lua`, `StoreConstant.lua`, and `ConfigData_store.lua`.

#### Category registry and routing

The client declares store category IDs in `StoreConstant.lua`:

| ID | Constant | Observed role |
|---:|---|---|
| 0 | `none` | No active store |
| 1 | `blackStore` | Black market |
| 2 | `imperialDisposableStore` | Imperial one-time store |
| 3 | `imperialStore` | Imperial store |
| 4 | `nationDisposableStore` | Nation one-time store |
| 5 | `nationStore` | Nation store |
| 6 | `awakeningStore` | Awakening store |
| 7 | `chamberDisposableStore` | Chamber one-time store |
| 8 | `chamberStore` | Chamber store |
| 9 | `landMineWarDisposableStore` | Land-mine-war one-time store |
| 10 | `landMineWarStore` | Land-mine-war store |
| 11 | `warCraftStore` | War-craft store |
| 12 | `mysteryStore` | Hero-soul / mystery store |
| 13 | `tokenStore` | Military-order store |
| 14 | `gossipStore` | Hero-awakening store |
| 15 | `chariotStore` | Chariot store |
| 16 | `GloryStore` | Glory store |
| 18 | `CrossServiceArena` | Cross-server arena store |
| 19 | `CrossServiceNationTask` | Cross-server nation-task store |
| 20 | `CrossServiceNationTaskET` | Cross-server special-soul store |
| 21 | `HeroStarStore` | Hero-star store |
| 22 | `ArenaCelebrateStore` | Arena celebration store |
| 23 | `GoldSoul` | Gold-soul store |
| 24–28 | `GreenSuits` through `RedSuits` | Five suit/fortune-item quality stores |
| 29 | `Corps` | Corps store |

There is no declared ID 17. Do not infer a missing category from the numeric gap.

`GetTypes(type)` returns the set of tabs/categories presented for an entry point:
- A fixed set of single-category entry points returns only the requested type. This set includes black market, awakening, mystery, war-craft, imperial one-time, gossip, land-mine-war one-time, glory, arena-celebration, and corps.
- For `GloryStore`, when `PlayerData.startServerDay >= 20`, category 20 (`CrossServiceNationTaskET`) is appended. When the same day condition holds and feature `JJXT` is enabled, category 23 (`GoldSoul`) is also appended.
- `CrossServiceArena` returns categories 18, 19, and 22.
- Other categories default to the requested type followed by `type - 1`.
- The `GreenSuits` entry point is a special case returning categories 24, 25, 26, 27, and 28.
- `CheckType` currently returns its input unchanged; it performs no filtering or validation.

`StoreMgr.SetEnterTypes` stores this result in `validStoreTypes`. `SwitchShopType` selects a category, then requests its list. Mystery and hero-star stores can use a dedicated mystery-store view; dialog mode opens a dedicated dialog view. Store entry points and tab categories are therefore distinct concepts and must not be collapsed into one enum in Hoa Linh.

The category registry attempts to become read-only by installing `__newindex`. This only intercepts writes to absent keys; existing keys can still be overwritten. Treat the client table as conventionally constant, not as a robust immutable registry.

#### Observed transport contracts

`StoreData.lua` defines these request signatures and mutable parameter templates:

| Client operation | Network signature | Parameter fields |
|---|---|---|
| Check buy list | `store@checkBuyList` | `types` |
| Enter/load store | `store@enterStore` | `type` |
| Buy offer | `store@buyItem` | `storeId`, `num` |
| Refresh store | `store@refresh` | `type` |

The normal list flow sends `store@enterStore` with the selected category ID. On success, the client expects:
- `refreshTime`, `canRefresh`, and `cost` for refresh presentation;
- `items`, where each row contains nested `item`, a `cost` array, `storeId`, `boughtTimes`, `maxTimes`, `pass`, `limit`, `hasNum`, optional `countdownTime`, and optional `chariotNotice`;
- `resource`, an array of balances keyed by `type` and `itemId`, with `num` and `name`;
- top-level `countdownTime`, passed into item normalization.

The nested `item` fields copied by the client include `itemId`, `type`, `num`, `pic`, `quality`, `name`, `intro`, `introAdditional`, `expireDays`, `price`, `rare`, and `heroInfo`. These are observed client expectations, not a complete server schema guarantee.

A purchase sends `store@buyItem` with `storeId` and `num`. The client treats `UserDefine.MsgRecvOK` as success and does not inspect a purchase response payload before updating its local cache. A refresh sends `store@refresh` with the current list request's category ID; on success it expects refresh metadata, `items`, and `resource`.

The check-buy-list method expects a response map keyed by category ID and maps values into the current tab order. However, `StoreMgr.LoadViewTopButtonInfo` currently derives red-point values locally through `RedPointMgr.GetStoreState("store" .. type)`; its network check-buy-list call is commented out in the inspected source. Do not assume that the declared check-buy-list protocol is active in this screen path.

#### Client-side item normalization and filtering

- Item rows are normalized into `itemInfo` plus a separate `buyInfo` cost-line array.
- The visible list is filtered through `CheckStoreItem`, which excludes keys present in `StoreConstant.GetLimitItems()`. When feature `JJXT` is disabled, the client adds the suppression key `101_5510`.
- Items are sorted by `storeId` in descending order.
- The client derives a shared `isShowTimesTip` flag if offer maximum purchase counts differ, or if the common maximum is not 1; when set, it marks every visible offer to display a count label.
- The client sets `canBuy` using `maxTimes ~= boughtTimes`, not a greater-than-or-equal comparison.
- `GetLeftBuyNumByIdx` returns `maxTimes - boughtTimes`, except `maxTimes == 0` is treated as one remaining purchase. This is client presentation behavior; the meaning of zero and unlimited/one-time semantics require server confirmation.

#### Purchase and refresh state transitions

1. `StoreMgr.TryToBuyItemByIndex` checks the locally calculated remaining count.
2. It calls `StoreData.CheckValidByIndex` to compare each cost line against the cached resource balances. It has special UI paths for selected store categories that allow quantity selection.
3. `StoreMgr.Buy` resolves the selected row's `storeId`, sets `num` (default 1), queues a callback, and invokes `LoadBuyData`.
4. On a successful network status, `LoadBuyData` calls `UpdateBoughtData` using the requested quantity. The client increments local `boughtTimes`, optionally increments `hasNum` by the per-offer item quantity, recalculates `canBuy`, and subtracts each cost line multiplied by purchase quantity from the cached resource balance.
5. The manager then refreshes the relevant item and currency presentation. Token-store purchases instead trigger a full list reload.
6. Refresh checks cached `canRefresh`, compares the diamond balance with the cached refresh cost, and may show a confirmation dialog. The server response replaces refresh metadata, items, and resource balances.

These are optimistic local cache mutations after a success status. They do not establish the server's transaction order, inventory grant format, idempotency behavior, or whether the response can partially fail.

#### Correctness risks observed in the client

- `SetRequestParams` mutates shared module-level request parameter tables and does not clear old fields before applying new ones. Category and purchase quantity values can therefore persist between calls or data-manager instances. A server/client implementation should construct a fresh immutable request object per operation.
- `SetRequestParams` indexes `requestInfos[params.name]` without validating that the operation exists; an unknown name can cause a nil dereference.
- `CheckValidByIndex` only changes the result to insufficient when it finds a matching cached resource line with an inadequate balance. A missing matching resource line is not explicitly rejected. Its special diamond/gold override checks `data.name` on the wrapper row rather than the normalized `data.itemInfo.name`, so the intended override may not execute.
- The affordability check subtracts one unit of cost, while the purchase flow can request a quantity greater than one. Quantity-scaled affordability is not established by this method.
- `GetLeftBuyNumByIdx` and `canBuy` use client-cached counters and cannot enforce concurrent purchase limits.
- `UpdateBoughtData` assumes `item_idx`, `itemDatas`, `costDatas`, and all relevant cost lines remain valid when the callback executes. Stale responses or overlapping requests could invalidate these assumptions.
- `RefreshData` reuses the category from the mutable list request template. This is another reason request state must be isolated per operation.
- The client considers a successful transport status sufficient to mutate counters and costs; it does not reconcile authoritative post-purchase balances or granted items from a response payload in this method.

These are reverse-engineering findings about the legacy client, not recommendations to reproduce its behavior.

#### Hoa Linh requirements

- Define a normalized `StoreCategory` registry with explicit `entryPoint` to `tabCategory` relationships, feature gates, server-day gates, and deterministic ordering. Avoid arithmetic category inference such as `type - 1`.
- Define typed `StoreOffer`, `StoreOfferCostLine`, `StoreOfferRewardLine`, `PurchaseLimitPolicy`, `StoreSchedule`, and `StoreRefreshPolicy` records. Preserve legacy IDs only as import/source identifiers.
- Build each API request from a fresh DTO with strict schema validation; never reuse mutable parameter templates across requests.
- The purchase API must validate offer availability, eligibility, quantity bounds, all cost lines, stock, and all applicable limits on the server. Debit costs, grant rewards, update counters, and write the transaction ledger in one database transaction.
- Require an idempotency key for purchase attempts. Enforce uniqueness at the transaction boundary to prevent duplicate charges/rewards after retries.
- Persist the exact offer/config version, unit prices, quantity, currency debits, reward grants, player, server, and transaction outcome.
- Return an authoritative purchase receipt including resulting balances, granted rewards, updated purchase counters, and limit/stock state. The client should reconcile from this receipt instead of locally synthesizing authoritative state.
- Model refresh as a separate server-authoritative transaction with explicit refresh currency, cost, eligibility, reset window, and refresh counter. The client-side `canRefresh` flag is advisory only.
- Add tests for stale category state, missing currency rows, multi-currency costs, quantity greater than one, concurrent final-slot purchases, duplicate idempotency keys, refresh-limit races, and config changes during an in-flight purchase.

#### Evidence still open

- The client code does not prove whether `maxTimes == 0` means unlimited, one purchase, or a special server-defined behavior.
- The reset period and semantics of `refreshTime`, `canRefresh`, and `countdownTime` require server handlers and store-view inspection.
- The exact meaning of `pass`, `limit`, `hasNum`, `price`, and `times` remains incomplete.
- Server-side validation, concurrency control, transaction atomicity, retry/idempotency, and reward-grant behavior cannot be established from these client consumers.
- The dynamic store-category conditions are client-observed presentation rules; server eligibility and availability must be traced independently.


### 14.7 Store view trace: presentation modes, quantity selection, and client-side defects

**Sources:** `StoreView.lua`, `StoreDialogView.lua`, `StoreMysteryView.lua`, `StoreBuyNumCheckView.lua`, `StoreMgr.lua`, `StoreData.lua`, and `StoreConstant.lua`.

#### Presentation modes and routing

The store manager selects among three presentation modes:

- **Standard store:** `StoreView` renders a horizontally scrollable item box, category tabs, red-point indicators, currency rows, refresh controls, purchase-limit labels, and sold-out/locked states.
- **Dialog store:** `StoreDialogView` renders the store inside a dialog. It supports an injected `item_func` callback; when supplied, that callback receives the zero-based item index, normalized row data, UI control, and view instance, and replaces the default item renderer.
- **Mystery / hero-star store:** `StoreMysteryView` is selected for category 12 (`mysteryStore`) and category 21 (`HeroStarStore`) when no explicit view override is supplied. It uses a dedicated six-slot layout and reads additional fields from the raw list response retained as `refreshData._data`.

The presentation mode is not itself a store category. Dialog mode is also available through `OpenDialogStoreView`, while the dedicated mystery view is selected by category in `StoreMgr.Start`.

#### Standard and dialog item presentation

Both standard and dialog renderers consume the normalized `itemInfo` and `buyInfo` structures:

- Item identity, name, quality, icon, and descriptive metadata are rendered from `itemInfo`.
- One or two cost lines can be shown in the standard view. The dialog renderer uses the first cost line in its default item presentation.
- `pass` controls whether the item is presented as eligible; when false, the UI shows the server-provided `limit` text and disables or blocks the normal purchase interaction.
- `maxTimes` and `boughtTimes` drive remaining-purchase labels and sold-out presentation. A zero maximum suppresses the count label in these views.
- Some category-specific items expose `chariotNotice`; the standard view can show a confirmation before proceeding and stores a one-shot confirmation callback.
- Standard and dialog views use different item-label conventions and slightly different sold-out presentation. These are presentation differences, not evidence of different purchase authority.

The standard view has explicit direct-purchase buttons for a category subset; other categories use the item-info click registration path. The direct-button category list is not identical to the category list that opens the quantity selector in `StoreMgr.TryToBuyItemByIndex`. In particular, `ArenaCelebrateStore` appears in the manager's quantity-selector list but not in the standard view's direct-button list. Treat these as separate UI routing rules, not as a single canonical category capability map.

#### Quantity-selection workflow

`StoreMgr.TryToBuyItemByIndex` opens `StoreBuyNumCheckView` for these categories:

- `landMineWarStore` (10)
- `gossipStore` (14)
- `GloryStore` (16)
- `CrossServiceArena` (18)
- `CrossServiceNationTask` (19)
- `CrossServiceNationTaskET` (20)
- `chariotStore` (15)
- `GoldSoul` (23)
- `ArenaCelebrateStore` (22)
- suit stores 24–28

For these categories, the manager copies the selected item and global resource rows, then constructs a per-item `prices` array from the offer's `buyInfo` cost lines. The quantity dialog receives the offer, cost rows, a post-purchase callback, and a request callback that ultimately calls `StoreMgr.Buy(index, num, callback)`. Other categories call `StoreMgr.Buy(index)`, which defaults to quantity 1.

`StoreBuyNumCheckView` computes a client-side maximum quantity by taking the minimum of the affordable quantity across cost lines:
- For diamond and gold, it reads the current balance through `ValueModify`.
- For other resources, it reads the matching balance copied into `cost_info`.
- It divides each available balance by the corresponding unit price, floors the result, takes the minimum, and caps it at `MAX_BUY_NUM` when that value is positive.
- `MAX_BUY_NUM` is initialized from `item_info.limit` or, if absent, `item_info.maxTimes`.

The slider and displayed total price are client-side calculations. They are not authoritative purchase validation. The actual request still sends `storeId` and `num` to the store purchase endpoint.

#### Mystery and hero-star store behavior

The dedicated view consumes additional raw response fields beyond the common normalized item/resource model:

- `items`: up to six displayed offers, each with nested `item`, `cost`, `boughtTimes`, and `maxTimes`, plus observed flags such as `hasFriendShip`, `inFormation`, and `isMustNeed`.
- `freeFreshTimes` and `freeFreshMaxTimes`: displayed free-refresh counters.
- `leftCount`: remaining refresh count for the mystery store presentation.
- `freshCoin`: refresh-token/currency presentation value.
- `leftAddTime`: countdown until a timed reload; when it expires, the view requests the store list again.
- `resource`: the displayed store currency balance.

The mystery view separately tracks offers containing heroes and offers marked as currently in formation. Before refreshing, it can show sequential confirmation prompts warning that hero or item opportunities may be skipped. These warnings are client UX behavior; server eligibility and refresh outcomes remain unverified.

Mystery-store purchase handling differs from the common path:
- The manager overrides the local affordability result for category 12.
- The item button applies a diamond spending limit helper when the first cost line is diamond, then proceeds to the common purchase manager.
- After a successful purchase, the mystery view displays the reward and reloads the store list.
- Hero-star store presentation reuses the mystery view but changes currency/icon/text and hides some mystery-specific refresh controls.

The client code does not establish whether these flags are authoritative, how free refreshes are consumed, or how the server selects replacement offers.

#### Refresh and post-purchase presentation

Standard and dialog views render refresh cost, a timer, and the server-provided `canRefresh` flag. The standard view suppresses refresh for selected categories, including glory, cross-server arena, special-soul, and gold-soul stores. The dialog view has a simpler refresh presentation. The mystery view has its own timed reload and refresh-confirmation flow.

After a successful common purchase, `StoreMgr.RefreshBuyNum` asks the active view to redraw the purchased row and currency. Token-store purchases trigger a full list reload. Mystery-store purchases display a simple reward and reload the list. These callbacks are presentation synchronization; the underlying data manager still performs client-side cache mutation described in section 14.6.

#### Confirmed client defects and correctness risks

The following issues are directly visible in the inspected client source:

1. **Dialog currency refresh references an undefined variable.** `StoreDialogView:ShowCurrencyByNum(data)` selects `data[1]`, but writes `num` to the label without defining it. The common post-purchase callback invokes this method with the updated currency rows, so the dialog currency display path is defective.
2. **Quantity selector does not enforce its configured maximum in the setter.** `GetCanBuyNum` calculates and caps `can_buy_num`, but `SetBuyNum_` contains a commented-out `MAX_BUY_NUM` clamp. `Buy_` only checks the selected quantity against `can_buy_num`. The client-side maximum is therefore not consistently enforced at the slider setter boundary.
3. **Quantity affordability is presentation-only.** The quantity dialog calculates affordable quantity from local balances and unit prices. The common `CheckValidByIndex` method checks one unit, and the server must validate the full requested quantity and every cost line.
4. **Quantity callback contains a suspicious identifier.** The local completion callback invokes `self.callback(item_type, special_item_type, item_id, num, self.args_back)`; `special_item_type` is not defined in this view's inspected scope. The currently injected store callback may ignore the extra argument, but the default callback contract is not reliable.
5. **Dialog resource rendering assumes at least one resource row.** Both dialog and standard refresh rendering read the first resource row without an explicit empty-array guard. The dialog currency refresh also has the undefined-variable defect above.
6. **Mystery view assumes a specialized response shape.** It dereferences fields such as `freeFreshTimes`, `leftCount`, `items`, and `resource[1]`. Missing or partial payloads can break rendering unless the server contract guarantees them.

These are client implementation defects or assumptions. They do not prove that the server accepts invalid purchases or mishandles currency.

#### Hoa Linh requirements

- Model presentation mode separately from store category and expose explicit per-category capabilities such as quantity selection, refresh, multi-currency pricing, custom item renderer, and special warning requirements.
- Use a single typed offer DTO for standard and dialog views, with a separate typed mystery-store response DTO for refresh counters, timers, special flags, and six-slot presentation.
- Treat client-computed affordable quantity and remaining purchase count as hints only. The server must validate requested quantity, all unit costs, total costs, eligibility, inventory/stock, and purchase limits atomically.
- Return a purchase receipt containing authoritative balances, rewards, counters, and updated offer availability. All views should reconcile from the receipt or a refreshed authoritative snapshot.
- Validate empty resource lists, absent optional fields, unknown currency types, and malformed special-store payloads without crashing the UI.
- Make quantity-selector maximums explicit in the server response and enforce them both in UI controls and, critically, in the server transaction.
- Replace callback queues with request correlation IDs or explicit operation results so out-of-order responses cannot refresh the wrong row or view.
- Add automated tests for each presentation mode, category capability mapping, multi-currency quantity calculation, zero/negative price rejection, max-quantity enforcement, missing resource rows, dialog currency refresh, and mystery-store timer/refresh transitions.

#### Evidence still open

- The server-side response schemas and authoritative meanings of `pass`, `limit`, `maxTimes`, `boughtTimes`, `hasNum`, `countdownTime`, `leftCount`, `freeFreshTimes`, `freshCoin`, and `leftAddTime`.
- Whether category-specific quantity selection is a deliberate business rule or only a legacy UI routing decision.
- The server's handling of quantity greater than one, concurrent final purchases, retry/idempotency, and atomic multi-currency deduction.
- The exact rules for mystery-store offer generation, free refresh consumption, warning flags, and hero-star store behavior.
- Whether the dialog currency rendering defect is masked by other UI refresh behavior in production.
