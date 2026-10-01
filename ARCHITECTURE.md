# ARCHITECTURE & TECHNICAL SPECIFICATION — SCRAPLINE

## 1. High-Level Dependency Graph
```
        [ Static Definitions / Economy Rules ]
                          ↓
                 [ GameState / Rules ]
                          ↑
                 [ GameSession ]
                 ↑             ↓
      Commands   │             │ Completed Results / State Events
                 │             ↓
        [ Input / UI ]    [ View / Audio / Visual Feedback ]
```

### Dependency Direction Rules
1. **Unidirectional Control Flow**:
   - `Input` & `UI` send **intent / commands** upwards to `GameSession`.
   - `GameSession` evaluates commands against `GameState` and static rules.
   - `GameState` is the **single authoritative owner** of runtime variables (Credits, Unlocked Machines, Inventory Counts).
   - Once mutations succeed, `GameSession` notifies views, UI presenters, and audio feedback players with event results.
2. **Authority & Separation**:
   - **UI NEVER modifies money or game state directly**.
   - `Audio` and `Visual Feedback` (juice, screenshake, popups) are strictly consumers of game events. They have **zero** authority over game state.
   - The UI label showing `$30` is purely a projection of `GameState.credits`.

## 2. Architectural Principles (Strict Constraints)
- **NO Autoloads at Bootstrap**: Everything is instantiated in the scene tree (`main.tscn`) or managed via explicit dependency injection through parents/children.
- **NO Global EventBus**: No generic `Events.emit_signal(...)` singletons. Signals are connected explicitly between known nodes (e.g. `ScrapBin` to `GameSession`, `GameSession` to `HUD`).
- **NO Service Locator**: Components receive references via `@export` or explicit `initialize(game_state)` calls.
- **Deterministic Physics**: For sorting and scrap manipulation, avoid heavy non-deterministic `RigidBody2D` with impulse chaotic stacking. Use `Area2D` and `Node2D` with tweening or kinematic movement for crisp, predictable sorting.
- **Single-Writer Rule for Scrap Items**: A `ScrapItem` has a deterministic lifecycle state (`SPAWNED`, `DRAGGED`, `REJECTED`, `COLLECTED`, `DESTROYED`). It can only be collected **once**. Once marked for collection, its collision and collection trigger are immediately deactivated to prevent race conditions.
- **No Runtime AI / LLM APIs / Network Backends**: Everything executes locally and synchronously on the client.

## 3. Core Component Responsibilities (Implemented in Main Scene)

### `GameSession` (`scenes/main.gd` or `systems/game_session.gd`)
- Orchestrates tick/process updates.
- Spawns scrap items at defined intervals into the workbench area.
- Handles delivery validation: validates that scrap item of type X dropped onto bin of type Y is legitimate.
- Executes payouts: invokes state mutations on `GameState`.
- Emits feedback signals (`scrap_delivered`, `scrap_rejected`, `credits_changed`).

### `GameState` (`systems/game_state.gd`)
- Pure data and rule-enforcing object (not a global singleton).
- Stores:
  - `credits: int`
  - `unlocked_automations: Dictionary` (e.g. `{"magnet": false}`)
- Provides strictly validated mutators:
  - `add_credits(amount: int) -> void`
  - `can_afford(cost: int) -> bool`
  - `try_purchase(cost: int, item_id: String) -> bool`

### `ScrapItem` (`scenes/scrap_item.tscn` & `.gd`)
- Visual representation and mouse interaction handler (`Area2D`).
- Properties:
  - `material_type: String` ("iron", "copper", "plastic")
  - `state: ItemState` (`IDLE`, `DRAGGED`, `DELIVERING`, `REJECTED`)
  - `base_value: int`
- Handles drag events, boundary clamping, snap-back on cancellation/rejection.

### `ScrapBin` (`scenes/scrap_bin.tscn` & `.gd`)
- Receptacle area (`Area2D`).
- Properties:
  - `accepted_type: String` ("iron", "copper", "plastic")
- Visuals: bin highlight when matching dragged scrap enters its zone.

### `ScrapMagnet` (`scenes/magnet.tscn` & `.gd`)
- Automation machine node.
- State: `INACTIVE` (unpurchased), `SEARCHING`, `ATTRACTING`, `DELIVERING`.
- Queries available iron items that are in `IDLE` state (never steals an item being dragged by player).
- Pulls iron scrap into the iron bin, triggers delivery via the authoritative `GameSession`.

## 4. Anti-Patterns Forbidden in Codebase
- ❌ Putting economy formulas into UI scripts.
- ❌ Accessing parent nodes via fragile string paths like `get_node("../../HUD/Label")`.
- ❌ Creating empty placeholder classes/scripts before they are needed.
- ❌ Modifying static resource files at runtime to store player save data.
