# CHANGELOG — SCRAPLINE

All notable changes to the ScrapLine project will be documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

## [Unreleased]

## [0.1.0] - 2026-10-01
### Added
- Project bootstrap with Godot 4.7.2 Standard (Compatibility Renderer, 1280x720).
- Core documentation suite: `README.md`, `GAME_DESIGN.md`, `ARCHITECTURE.md`, `DEVELOPMENT_RULES.md`, `AGENTS.md`, `ECONOMY.md`, `TEST_PLAN.md`, `RELEASE_CHECKLIST.md`, `THIRD_PARTY_NOTICES.md`.
- Unidirectional architecture: `GameState` (authoritative credits & unlocks), `GameSession` (spawning, collision validation, delivery handling).
- Manual Scrap Sorting:
  - 3 material types: Iron (hex), Copper (rod), Plastic (triangle) with distinct shapes and color coding.
  - Interactive drag-and-drop mechanism using Area2D and deterministic physics snapping.
  - 3 dedicated receptacle bins with hover highlights and rejection logic.
  - Dynamic visual floating text popups for credit rewards (`+2`, `+3`, `+1`).
  - Credit HUD presenter updating on `credits_changed` signals.
- First Automation — The Scrap Magnet:
  - Purchasable for 30 credits via UI store button.
  - Autonomous iron detection and magnetic attraction to the Iron bin.
  - Preserves manual sorting for Copper and Plastic.
  - Authoritative delivery validation preventing duplicate payouts.
