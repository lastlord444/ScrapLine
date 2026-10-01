# SCRAPLINE (Hurda Hattı)

An active incremental automation PC game developed in Godot Engine 4.7.2 Standard.

---

## 1. Overview
ScrapLine puts the player in charge of an industrial recycling line. Starting with purely manual drag-and-drop material sorting, the player earns credits, purchases modular automation equipment (beginning with the industrial scrap magnet), and systematically eliminates manual labor bottlenecks to construct an autonomous recycling powerhouse.

- **Genre**: Single-player Active Incremental / Automation / Casual Factory
- **Commercial Target**: 10-minute free demo → ~45–60 minute paid alpha / mini-game (\$4.99 target hypothesis)
- **Engine**: Godot Engine 4.7.2 Standard (official stable win64)
- **Language**: GDScript
- **Renderer**: Compatibility
- **Reference Resolution**: 1280x720 (16:9 fixed viewport)

---

## 2. Infrastructure & Machine Separation

| Component | Host / System | Core Responsibilities |
| :--- | :--- | :--- |
| **Local Dev Laptop** | Lenovo LOQ (Windows 11, RTX 4050, 40GB RAM) | Real Godot Editor GUI, visual playtesting, game feel validation, sound tuning, Windows release builds. |
| **VPS Antigravity** | Remote Linux/Cloud VPS | Headless AI coding sessions, continuous documentation, script generation, automated test execution, Git pushes. |
| **GitHub** | `lastlord444/ScrapLine` | Single source of truth for all source code, scenes, resources, configs, and dev docs. |
| **Google Drive** | Stream Files mode (`GameDev\ScrapLine`) | Heavy binary assets (raw PSD, Blender, video captures, store marketing, packaged builds). Repository is strictly decoupled from Drive. |

---

## 3. Project Structure
```text
C:\Dev\ScrapLine\
├── assets\
│   ├── art\              # Lightweight runtime sprites & UI textures
│   ├── audio\
│   │   ├── music\        # BGM tracks
│   │   └── sfx\          # Sound effects (drop, pickup, coin, magnet hum)
│   └── fonts\            # UI typography
├── data\
│   └── economy_config.gd # Authoritative economy costs and values
├── scenes\
│   ├── main.tscn         # Primary game orchestrator scene
│   ├── main.gd           # GameSession logic
│   ├── scrap_item.tscn   # Interactive draggable scrap piece (Area2D)
│   ├── scrap_item.gd     # Scrap state machine and drag interaction
│   ├── scrap_bin.tscn    # Drop target bin (Area2D)
│   ├── scrap_bin.gd      # Bin validation & highlight logic
│   ├── magnet.tscn       # Scrap Magnet automation machine
│   └── magnet.gd         # Magnet autonomous search and attraction
├── systems\
│   └── game_state.gd     # Authoritative runtime state (credits, unlocks)
├── ui\
│   ├── hud.tscn          # Credit counter, status, notifications
│   └── hud.gd            # HUD presenter logic
├── tests\
│   └── test_runner.gd    # Automated headless verification test suite
├── project.godot         # Godot project definition
├── README.md             # This document
├── GAME_DESIGN.md        # Core gameplay loop and design constraints
├── ARCHITECTURE.md       # Component dependency graph and architectural rules
├── DEVELOPMENT_RULES.md  # Non-negotiable coding and workflow rules
├── AGENTS.md             # AI handoff and task instructions
├── ECONOMY.md            # Balance, pricing hypotheses, and telemetry
├── TEST_PLAN.md          # Acceptance test matrix
├── RELEASE_CHECKLIST.md  # Pre-release verification protocol
├── CHANGELOG.md          # Version history
└── THIRD_PARTY_NOTICES.md# Third-party licenses
```

External Scratch & Build Directory:
`C:\Dev\ScrapLineWork\` (Exports, screenshots, staging, logs - outside Git).

---

## 4. How to Open, Run, and Test

### Opening in Godot Editor
1. Launch Godot 4.7.2 Standard.
2. Select **Import**, browse to `C:\Dev\ScrapLine\project.godot`, and click **Import & Edit**.

### Running from Command Line (Laptop or VPS)
```powershell
# Run the game in standalone debug window
& "C:\Users\musab\Downloads\Compressed\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --path "C:\Dev\ScrapLine"

# Run automated headless tests
& "C:\Users\musab\Downloads\Compressed\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --path "C:\Dev\ScrapLine" --headless -s res://tests/test_runner.gd
```

---

## 5. Status & Roadmap

### CURRENT STATUS
- **Phase A (Environment)**: Completed. Godot 4.7.2 Standard, Git 2.52, GitHub CLI 2.86, Python 3.11, uv 0.11, Google Drive installed.
- **Phase B (Repo & Docs)**: Completed. Full architectural and design documentation published.
- **Phase C (Godot Bootstrap)**: Completed. Clean Godot 4.7.2 project initialized.
- **Phase D (Manual Sorting)**: Fully implemented and verified.
- **Phase E (First Automation — Magnet)**: Fully implemented and verified.

### CURRENT MILESTONE
- **MILESTONE 1**: Manual Scrap Sorting Loop + First Industrial Automation (Scrap Magnet).

### KNOWN LIMITATIONS
- Procedural/placeholder visual art used for rapid prototype verification.
- Conveyors, secondary sorters, and multi-tier tech trees are scheduled for subsequent milestones.

### NEXT MILESTONE
- **MILESTONE 2 (Day 3)**: Conveyor Belt + Second Automation Bottleneck (Automated intake feeding and split sorting).

---

## 6. How a New AI Agent Takes Over
1. Clone the repository: `git clone https://github.com/lastlord444/ScrapLine.git`.
2. Read `AGENTS.md` first.
3. Review `GAME_DESIGN.md`, `ARCHITECTURE.md`, and `DEVELOPMENT_RULES.md`.
4. Inspect `git status` and `git log -n 5`.
5. Check the `CURRENT NEXT TASK` in `AGENTS.md` and proceed with the specified feature branch.
