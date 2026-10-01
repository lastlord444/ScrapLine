# RELEASE CHECKLIST — SCRAPLINE

Before distributing or archiving any build of ScrapLine, verify each item:

- [ ] **1. Clean Git Working Tree**: `git status` reports working tree clean.
- [ ] **2. Engine Match**: Engine used matches official Godot 4.7.2 Standard x86_64.
- [ ] **3. Export Template Integrity**: Export template version exactly matches the engine build.
- [ ] **4. Build Location**: Build executed strictly outside the repository to `C:\Dev\ScrapLineWork\exports\current\`.
- [ ] **5. Independent Execution**: Launch and run the exported `.exe` standalone without the editor running.
- [ ] **6. Versioning & Commit Hash**:
  - Version number updated in `project.godot` (e.g. `v0.1.0-dev`).
  - Git commit hash tagged and referenced in build notes.
- [ ] **7. Secrets & Sensitive Data**: Verify `.env`, API credentials, local config tokens are absent from the exported `.pck`.
- [ ] **8. Debug & MCP Stripping**: Ensure no internal MCP scripts, debug inspector hooks, or scratch files are included in the export profile.
- [ ] **9. Drive Archival**:
  - Pack standalone build into zip: `YYYY-MM-DD_v<version>_<type>_windows.zip`.
  - Copy exclusively verified zip archives to `<GameDrive>\GameDev\ScrapLine\Builds\Demo\` (or `Alpha\`).
