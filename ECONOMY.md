# ECONOMY & PROGRESSION MODEL — SCRAPLINE

> [!WARNING]
> **STATUS: EXPERIMENTAL — NOT VALIDATED**
> All economic values, tick rates, and costs herein are initial prototype hypotheses. They will be adjusted based on actual playtest timings and session pacing.

## 1. Material Values & Pacing Hypotheses

| Material | Delivery Value | Spawn Weight | Expected Frequency | Rationale |
| :--- | :--- | :--- | :--- | :--- |
| **Iron** | **2 Credits** | 50% | High | Primary bread-and-butter scrap. Primary target for first automation (Magnet). |
| **Copper** | **3 Credits** | 25% | Medium | Higher-value scrap requiring careful manual routing in early phase. |
| **Plastic** | **1 Credit** | 25% | Medium | Low-value bulk scrap, easily piling up and creating early clutter. |

## 2. Machine & Automation Costs

| Machine / Upgrade | Cost | Target Unlocked Time | Behavior |
| :--- | :--- | :--- | :--- |
| **Scrap Magnet** | **30 Credits** | 60 – 180 seconds | Automatically detects, attracts, and deposits Iron into the Iron bin. Frees player to focus on Copper and Plastic. |
| *(Future) Conveyor Belt* | *TBD (~75 Credits)* | *Day 3 Scope* | *Continuous directional stream towards sorting chutes.* |
| *(Future) Sorter Gate* | *TBD (~150 Credits)* | *Day 4 Scope* | *Splits combined conveyor flow by material type.* |

## 3. Playtest & Balance Telemetry Record

- **Hypothesis**: Player reaches 30 credits in 60 to 180 seconds by manually sorting ~12–15 scrap items.
- **Observed Actual Time to Magnet**:
  - Run 1 (Simulated Deterministic Pacing Test): **67.32 seconds** (15 items sorted, average 4.48s per manual sort cycle under weighted distribution 50% Fe / 25% Cu / 25% PET).
  - Run 2 (Manual Playtest): *Pending human physical feel validation on Laptop.*
- **Clutter / Bottleneck Notes**:
  - When Iron is automated, Copper and Plastic remain on the board, naturally directing player attention to the un-automated materials.
