# EDGE-3 | The Doorbell That Reads Your Hand

**Course**: AI255TBD — Edge AI (Assignments 3 & 4 Combined)  
**Team**: Team 1 — **Paradise**  
**Hardware**: ESP32-S3-DevKitC-1 N16R8  
**Submission Deadline**: Sunday, 13 December 2026, 11:59 PM

## Team Members & Roles
1. **Rakshith Raghavendra** — Phase 1: Dataset & Model Development (`roles/RAKSHITH.md`)
2. **Siddharth Dhanush R.** — Phase 2: Embedded Deployment — Part A (`roles/SIDDHARTH.md`)
3. **Saakshi V P** — Phase 2: Embedded Deployment — Part B (`roles/SAAKSHI.md`)
4. **Monica K G** — Phase 3: Hardware Performance & Optimization (`roles/MONICA.md`)

## Quick Start
1. **Set up Python 3.10–3.12 virtual environment**:
   - Windows PowerShell: `.\setup_venv.ps1`
   - Linux/macOS: `bash setup_venv.sh`
2. **Open in Google Antigravity**:
   - Start a new conversation and state your official full name (e.g., `Rakshith Raghavendra`).
   - Antigravity automatically loads `GEMINI.md`, `.agents/rules/edge3-project.md`, `global rules/`, and your role file from `roles/`.
3. **Run the Master Notebook**:
   - Open `edge_ai_assignment3_4/doorbell_gesture.ipynb` using the `EDGE-3-Python` kernel.
   - Do **not** create duplicate notebooks.

## Repository Structure
- `GEMINI.md` & `.agents/rules/edge3-project.md` — Persistent Antigravity instructions and automatic role activation
- `global rules/` — Shared project context, development, notebook, Git, and hardware rules
- `roles/` — Individual member role specs and `INDIVIDUAL_PROMPTS.md`
- `edge_ai_assignment3_4/` — Authoritative assignment kit (`doorbell_gesture.ipynb`, `team_motion.py`, `export_model.py`, `board_link.py`, `run_on_board.py`, `TEAMS.csv`, `doorbell_gesture/`)
- `models/` — Verified `.npz` model artifacts
- `results/` — Verified `results_*.json` hardware measurements
- `report/` — Final PDF report assets and Q1–Q13 answers
- `documentation/` — Architecture, execution guide, and contribution tracker
- `logs/` — Setup, debugging, and LLM interaction logs
