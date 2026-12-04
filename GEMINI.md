# EDGE-3 | The Doorbell That Reads Your Hand — Antigravity Workspace Instructions

Welcome to Team 1 (**Paradise**) for **AI255TBD — Edge AI (Assignments 3 and 4 combined)**.
Hardware: **ESP32-S3-DevKitC-1 N16R8** | Deadline: **Sunday, 13 December 2026, 11:59 PM**.

## MANDATORY STARTUP PROTOCOL (ON EVERY NEW CONVERSATION)

Every AI agent opening this repository MUST execute these steps before taking any action:

1. **Read Global Rules**:
   - `global rules/PROJECT_CONTEXT.md`
   - `global rules/DEVELOPMENT_RULES.md`
   - `global rules/NOTEBOOK_RULES.md`
   - `global rules/GIT_AND_COLLABORATION.md`
   - `global rules/HARDWARE_RULES.md`
2. **Read Role Index**:
   - `roles/README.md`
3. **Identify the User**:
   - If the user has NOT provided their official full name, **ask for their official full name** before proceeding.
   - Do NOT guess the user's identity.
4. **Match & Load Role File**:
   Match ONLY against the four official Team 1 members:
   - **Rakshith Raghavendra** → read `roles/RAKSHITH.md`
   - **Siddharth Dhanush R.** → read `roles/SIDDHARTH.md`
   - **Saakshi V P** → read `roles/SAAKSHI.md`
   - **Monica K G** → read `roles/MONICA.md`
   - If the provided name does not match any of the four members above, ask again for their official full name.
5. **Inspect Workspace & Git State**:
   - Run `git status` and check the current branch before modifying any file.
   - Check which artifacts exist in `edge_ai_assignment3_4/`, `models/`, and `results/` to determine completed vs. pending work.
   - Verify dependencies on other team members (e.g., Phase 2 depends on Phase 1 `.npz` files; Phase 3 depends on Phase 2 `results_*.json` files). If a dependency is missing, explain the dependency clearly instead of fabricating inputs.
6. **Summarize & Proceed Within Scope**:
   - Summarize the member's responsibilities, current project status, and the next actionable task.
   - Work **strictly within the identified member's assigned scope**. Never modify another member's work without explicit coordination.

## Repository Layout Note
The original assignment kit lives in `edge_ai_assignment3_4/` (`doorbell_gesture.ipynb`, `team_motion.py`, `export_model.py`, `board_link.py`, `run_on_board.py`, `TEAMS.csv`, `doorbell_gesture/`). Do **not** move these files or create a duplicate `doorbell_gesture.ipynb` at the root. Run notebook and Python board scripts with `edge_ai_assignment3_4/` as the working directory (or pass explicit paths) using the project-local `.venv` (`EDGE-3-Python` Jupyter kernel).
