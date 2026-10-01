# GAME DESIGN DOCUMENT — SCRAPLINE (HURDA HATTI)

## 1. High Concept & Fantasy
**ScrapLine** is a single-player, active incremental automation PC game played in a 2D top-down perspective.
The player fantasy is transforming a tedious manual scrap sorting workstation into a roaring, visibly optimized, automated industrial facility.

- **Genre**: Active Incremental / Automation / Casual Factory
- **Platform**: PC (Windows first, Steam-ready architecture)
- **Target Resolution**: 1280x720 (Reference, 16:9)
- **Camera / Perspective**: 2D Top-Down fixed viewport

## 2. Core Gameplay Loop
The fundamental loop relies on tension between manual labor and mechanical automation:
1. **Manual Labor**: Scrap pieces appear in an intake area. The player manually clicks, drags, and sorts pieces into dedicated recycling bins.
2. **Monetization**: Correct deliveries yield instant monetary credits (Credits/Funds).
3. **Machine Acquisition**: Player purchases machinery (starting with the industrial Magnet).
4. **Automation Relieves Labor**: The machine visibly and automatically takes over a specific sorting task (e.g. Iron extraction).
5. **New Bottleneck Emerges**: The player's bottleneck shifts to remaining materials (Copper, Plastic) or processing speed, requiring manual intervention or further upgrades.
6. **Optimization & Expansion**: Player tunes the layout, upgrades throughput, and watches the small scrap workshop evolve into an autonomous recycling line.

## 3. The First 30 Seconds
- **Visual Clarity**: Three distinct bins at the bottom/side (Iron, Copper, Plastic) and a central scrap drop zone.
- **Immediate Affordance**: Scrap items spawn with recognizable shapes, color codes, and iconography:
  - **Iron (Demir)**: Hexagonal / gear-like, metallic dark steel grey with blue-tinted edges (`#5A6978`).
  - **Copper (Bakır)**: Rectangular / cylindrical rod, warm reddish-orange (`#D97443`).
  - **Plastic (Plastik)**: Triangular / polymer shard, vivid synthetic teal/cyan (`#2BB6AF`).
- **First Interaction**: The player hovers over a scrap piece, sees a pick-up highlight, clicks and drags it to the matching bin.
- **Immediate Gratification**: Dropping the scrap into the correct bin produces an instant visual floating credit popup (`+2`, `+3`, or `+1`), a crisp delivery sound effect, and updates the Credit HUD.
- **Forgiving Rejection**: Dropping scrap into the wrong bin bounces it back or rejects it without financial penalty.

## 4. The First 3 Minutes: The "Aha!" Moment
- By ~60–90 seconds of manual sorting, the player accumulates enough credits (~30 credits) to unlock their first machine: **The Scrap Magnet**.
- Upon purchasing the Magnet:
  - The mechanical arm/unit activates with visible state cues.
  - The magnet targets **Iron only**, pulling scrap iron into the Iron receptacle.
  - The player suddenly realizes: *"I used to sort iron by hand. Now the machine does it for me. I can focus on copper and plastic!"*
- This delivers the essential incremental thrill: tangible relief of repetitive strain through automation.

## 5. Materials & Base Economics (Prototype Baseline)
*Note: Values are initial baseline hypotheses and subject to balance validation.*

| Material | Shape / Visual Cue | Base Value | Target Bin | Initial Automation |
| :--- | :--- | :--- | :--- | :--- |
| **Iron** | Hex / Scrap Gear (Grey/Steel) | **2 Credits** | Iron Bin | Extracted by Magnet |
| **Copper** | Rod / Wire Coil (Orange/Copper) | **3 Credits** | Copper Bin | Manual in Phase 1 |
| **Plastic** | Triangle / Polymer (Teal/Cyan) | **1 Credit** | Plastic Bin | Manual in Phase 1 |

## 6. Meaningful Upgrades Design Rule
- **Rule**: Upgrades must alter **what the player physically does** or **how the factory visibly behaves**.
- Never build a game that is just "+5% speed", "+10% yield", "+20% value".
- Upgrades introduce mechanical shifts: automated sorting, physical conveyors, filter gates, compactors, and new material complexities.

## 7. Explicitly Out of Scope (Scope Boundaries)
To keep the 14-day commercial experiment focused and shipping-ready:
- **NO** Multiplayer or networking
- **NO** Open world or procedural generation
- **NO** Live service, microtransactions, or telemetry backend
- **NO** Runtime AI or LLM integrations
- **NO** Complex multi-tier crafting tech trees (keep scrap intake and sorting direct)
- **NO** Massive grid inventory / backpack systems
- **NO** NPC dialogue trees or quest engines
- **NO** Skeletal character animation systems
