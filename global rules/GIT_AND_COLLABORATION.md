# Git and Collaboration Rules

1. **Single Repository**: All four members collaborate in one shared GitHub repository.
2. **Branching Strategy**:
   - `main` — Protected integration branch; only merge verified, tested work.
   - `feature/rakshith-phase1` — Tasks 1–5 & model `.npz` generation.
   - `feature/siddharth-deployment` — Task 6 Part A (`float`, `ptq8` export & board validation).
   - `feature/saakshi-deployment` — Task 6 Part B (`ptq2`, `qat2` & all 4 `results_*.json`).
   - `feature/monica-hardware` — Tasks 7–9 hardware analysis, plots, and final verdict.
3. **Never Force-Push Shared Branches**: Never use `git push --force` on `main` or shared branches.
4. **Never Overwrite Another Member's Work**: Always `git pull` / check `git status` before editing, and coordinate before touching files outside your assigned scope.
5. **Never Commit Ignored/Sensitive Files**:
   - Never commit `.venv/`, `__pycache__/`, `.ipynb_checkpoints/`, or IDE temp files.
   - Never commit secrets, tokens, or credentials.
   - **DO** commit the final `.npz` model files (`model_float.npz`, `model_ptq8.npz`, `model_ptq2.npz`, `model_qat2.npz`) and `results_*.json` files when ready, as they are required submission deliverables.
6. **Notebook Conflict Prevention**: Because `doorbell_gesture.ipynb` is a single JSON file, only one member should edit and commit the notebook at a time. Clear/coordinate handoffs sequentially: Rakshith (Tasks 1–5) → Siddharth & Saakshi (Task 6) → Monica (Tasks 7–9).
7. **Firmware Path Compatibility**: Keep `edge_ai_assignment3_4/doorbell_gesture/` intact so `export_model.py` and Arduino IDE continue to work seamlessly.
8. **Verify Before Pushing**: Test locally and confirm `git status` / `git diff` before pushing. Do not push to GitHub without repository ownership/remote confirmation.
