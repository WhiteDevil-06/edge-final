# EDGE-3 Execution Guide

## 1. Environment Setup & Activation
Run the provided setup script once from the repository root:
- **Windows PowerShell**: `.\setup_venv.ps1`
- **Linux / macOS / Git Bash**: `bash setup_venv.sh`

To activate manually:
- **Windows PowerShell**: `.venv\Scripts\Activate.ps1`
- **Windows CMD**: `.venv\Scripts\activate.bat`
- **Linux/macOS**: `source .venv/bin/activate`

Select the **`EDGE-3-Python`** Jupyter kernel when opening `edge_ai_assignment3_4/doorbell_gesture.ipynb`.

## 2. Running the Master Notebook (Tasks 1–5)
1. Navigate to `edge_ai_assignment3_4/` (or launch Jupyter from `edge_ai_assignment3_4/` so relative paths resolve).
2. Open `doorbell_gesture.ipynb` and verify `TEAM = 1`.
3. Run Tasks 1–5 sequentially. Ensure all TODOs (1, 2a, 2b, 3, 4) pass their assertion and 8-bit equivalence checks.
4. Task 6 saves `model_float.npz`, `model_ptq8.npz`, `model_ptq2.npz`, and `model_qat2.npz`.

## 3. Hardware Verification & Deployment (Task 6)
Before overwriting `doorbell_gesture/model.h`, verify the pre-loaded `demo` sketch:
1. Open `edge_ai_assignment3_4/doorbell_gesture/doorbell_gesture.ino` in Arduino IDE (esp32 core 3.x).
2. Set **Tools**: Board = `ESP32S3 Dev Module`, USB CDC On Boot = `Enabled`, PSRAM = `OPI PSRAM`.
3. Upload the sketch, then run from `edge_ai_assignment3_4/`:
   ```bash
   python board_link.py ports
   python board_link.py --port <PORT> info
   python run_on_board.py --team 1 --port <PORT>
   ```
4. For each of the 4 trained models (`float`, `ptq8`, `ptq2`, `qat2`):
   ```bash
   python export_model.py model_<name>.npz
   # Upload doorbell_gesture/doorbell_gesture.ino via Arduino IDE
   python run_on_board.py --team 1 --port <PORT>
   ```
5. This produces `results_float.json`, `results_ptq8.json`, `results_ptq2.json`, and `results_qat2.json`.

## 4. Hardware Analysis & Verdict (Tasks 7–9)
Once all four `results_*.json` files exist in `edge_ai_assignment3_4/`, run the remaining cells in `doorbell_gesture.ipynb` (Tasks 6–9) to verify Python-vs-board agreement and generate placement (`placement.png`), kernel speed-up, and verdict (`verdict.png`) outputs.
