# MANDATORY DEVELOPMENT RULES — SCRAPLINE

All agents (local AI assistants, remote VPS instances, pair programmers) must strictly comply with these rules.

## 1. Mandatory Workflow For Every Task
Before touching code or executing tasks, follow this exact sequence:
1. Read `AGENTS.md`.
2. Read `GAME_DESIGN.md`.
3. Read `ARCHITECTURE.md`.
4. Read `DEVELOPMENT_RULES.md`.
5. Check `git status` and verify a clean working directory.
6. Read and understand the existing code in the relevant subsystems.
7. Formulate a focused, incremental plan.
8. Implement a single, cohesive feature or fix.
9. Launch and execute the game locally or via CLI/test suite.
10. Check logs and terminal output for parse errors, warnings, and stack traces.
11. Test the specific acceptance criteria thoroughly.
12. Inspect `git diff` to ensure no accidental changes or debug junk leaked in.
13. Create an atomic, conventional Git commit on the proper feature branch.
14. Report the concrete outcome with evidence.

## 2. Hard Prohibitions (Zero Tolerance)
- ❌ **NEVER rewrite the whole game in a single prompt**. Always take small, verifiable, incremental steps.
- ❌ **NEVER modify working systems silently**. If an existing mechanism works, preserve its contract.
- ❌ **NO unsolicited refactoring**. Solve the task at hand. Do not rename classes or rearchitect folders just because you prefer another style.
- ❌ **NO unnecessary dependencies or external plugins**. Do not add addons/plugins without explicit mandate.
- ❌ **NO unjustified Autoloads or EventBusses**. Autoloads hide dependencies. Keep dependencies explicit in the scene tree.
- ❌ **UI NEVER touches credits or game state**. UI is strictly an input trigger and visual presenter.
- ❌ **NO hardcoded scattered economy numbers**. Keep material rewards and machine costs centralized in `data/economy_config.gd`.
- ❌ **NEVER commit cache, binaries, or secrets**:
  - Never commit `.godot/` directory.
  - Never commit export executables (`.exe`, `.pck`).
  - Never commit screenshots, screen recordings, or temporary files.
  - Never commit API keys, credentials, or personal tokens.
- ❌ **NEVER declare "DONE" without running the game**. If an environment cannot run the display, you must explicitly report:
  `IMPLEMENTED - VISUAL VALIDATION REQUIRED`
  and prove compilation / headless pass.

## 3. Git Discipline
- Default branch is `main`.
- Create focused feature branches:
  - `feat/manual-sort`
  - `feat/magnet`
  - `feat/conveyor`
- Do NOT create `develop` branch or complex GitFlow hierarchies.
- Write conventional commits: `feat: ...`, `fix: ...`, `chore: ...`, `docs: ...`.
- Clean branch before merging to `main`.
