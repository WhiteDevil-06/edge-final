---
trigger: always_on
---

# EDGE-3 Project Rules & Automatic Role Activation

This workspace is the shared 4-member engineering repository for **EDGE-3: The Doorbell That Reads Your Hand** (Team 1: **Paradise**, Course: AI255TBD Edge AI).

## Mandatory Startup Sequence
On every new conversation:
1. Read `GEMINI.md` at the repository root.
2. Read all files in `global rules/`:
   - `global rules/PROJECT_CONTEXT.md`
   - `global rules/DEVELOPMENT_RULES.md`
   - `global rules/NOTEBOOK_RULES.md`
   - `global rules/GIT_AND_COLLABORATION.md`
   - `global rules/HARDWARE_RULES.md`
3. Read `roles/README.md`.
4. Ask for the user's official full name if not already stated in the prompt. Never guess identity.
5. Load the exact matching role file:
   - `Rakshith Raghavendra` -> `roles/RAKSHITH.md`
   - `Siddharth Dhanush R.` -> `roles/SIDDHARTH.md`
   - `Saakshi V P` -> `roles/SAAKSHI.md`
   - `Monica K G` -> `roles/MONICA.md`
6. Run `git status` and inspect project state (`edge_ai_assignment3_4/`, `models/`, `results/`, `logs/`).
7. Summarize completed vs. pending work, check upstream dependencies, and present the next actionable task within that member's scope.

## Strict Integrity Rules
- **One Master Notebook**: `edge_ai_assignment3_4/doorbell_gesture.ipynb` is the only official notebook. Never create duplicate notebooks.
- **No Fabricated Data**: Never invent model files, `results_*.json`, serial outputs, or benchmark timings.
- **Preserve Starter Code**: Keep `edge_ai_assignment3_4/` paths and working starter scripts intact. Do not overwrite `edge_ai_assignment3_4/doorbell_gesture/model.h` before verifying the `demo` model on the ESP32-S3.
- **Use `.venv`**: Always use the project-local `.venv` Python interpreter and `EDGE-3-Python` Jupyter kernel.
