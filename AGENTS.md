# AGENTS.md — AI AGENT PROTOCOL & HANDOFF

## 1. Project Objective & Context
- **Project**: SCRAPLINE (Hurda Hattı)
- **Objective**: 14-day commercial experiment. Build an active incremental automation game leading to a 10-minute free demo and ~\$4.99 short commercial release.
- **Current Milestone**: MILESTONE 1 — Bootstrap & First Automation (Manual Sort + Magnet).

## 2. Mandatory Reading Sequence
Every AI session / subagent MUST read documents in this exact order:
1. `AGENTS.md` (this file)
2. `GAME_DESIGN.md`
3. `ARCHITECTURE.md`
4. `DEVELOPMENT_RULES.md`
5. `ECONOMY.md`

## 3. Source of Truth
- **Source Code & Scenes**: Git repository at `C:\Dev\ScrapLine` (origin: GitHub `lastlord444/ScrapLine`).
- **Game Design & Economy**: `GAME_DESIGN.md` and `ECONOMY.md`.
- **Architectural Rules**: `ARCHITECTURE.md`.
- **Large Assets & Master Audio**: Google Drive (`<GameDrive>\GameDev\ScrapLine`).

## 4. Working & Temp Files Location
- All exports, screenshots, test play logs, and asset drafts must go to:
  `C:\Dev\ScrapLineWork\`
- **NEVER** write runtime or build artifacts into the Git working tree.

## 5. Non-Negotiable Operational Rules
- **Single-Writer Rule**: Only one agent or developer touches state-mutating code at a time.
- **Test Before Done**: Never close a task without executing the Godot project and verifying console/parse logs.
- **No Unauthorized Architecture Redesign**: Do not introduce Autoloads, EventBuses, external frameworks, or rewrite established systems.
- **Feature Branching**: Work on `feat/<feature-name>` branches, test, and merge into `main`.

## 6. Machine Roles
- **Local Laptop (Lenovo LOQ)**: Primary runtime execution, Godot Editor, game feel validation, visual & audio polish.
- **VPS Antigravity**: Autonomous code implementation, headless tests, Git synchronization, automated task queuing.

---

## CURRENT NEXT TASK
**DAY 3 — CONVEYOR + SECOND AUTOMATION BOTTLENECK**
- **Prerequisite Status**: Bootstrap, Manual Sorting (Phase D), and Scrap Magnet (Phase E) are 100% completed, verified via automated acceptance test suite, and merged to `main`.
- **Immediate Next Goal**: Implement continuous conveyor intake feed from left workbench boundary and introduce the second sorting bottleneck (conveyor congestion + sorter split gates).
