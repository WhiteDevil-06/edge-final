# EDGE-3 Project Context

## 1. Course & Assignment Identity
- **Project**: The Doorbell That Reads Your Hand (EDGE-3)
- **Course**: AI255TBD — Edge AI (Module 3: Quantised Model Deployment & Module 4: Motion Model and Hardware Analysis)
- **Assignments**: Assignment 3 and Assignment 4 (combined into one experiment)
- **Team Number**: 1
- **Team Name**: Paradise
- **Submission Deadline**: Sunday, 13 December 2026, 11:59 PM (via Google Form on Classroom)

## 2. Official Team Members (Verified against `edge_ai_assignment3_4/TEAMS.csv`)
1. **Rakshith Raghavendra** — Phase 1: Dataset & Model Development (Tasks 1–5)
2. **Siddharth Dhanush R.** — Phase 2: Embedded Deployment — Part A (Task 6: Float32 & PTQ8, export & board link)
3. **Saakshi V P** — Phase 2: Embedded Deployment — Part B (Task 6: PTQ2 & QAT2, all 4 board runs & JSON results)
4. **Monica K G** — Phase 3: Hardware Performance & Optimization (Tasks 7–9: Memory placement, ESP-NN kernels, final verdict)

## 3. Repository Layout & Original Files
All original assignment files are preserved in their authoritative locations inside `edge_ai_assignment3_4/` to maintain import, export, and Arduino sketch path compatibility:
- `edge_ai_assignment3_4/doorbell_gesture.ipynb` — Single official master notebook (Tasks 1–9, 4 TODOs, Q1–Q13)
- `edge_ai_assignment3_4/team_motion.py` — Synthetic 6-axis IMU dataset generator (Team 1)
- `edge_ai_assignment3_4/export_model.py` — Exports `.npz` models to `edge_ai_assignment3_4/doorbell_gesture/model.h`
- `edge_ai_assignment3_4/board_link.py` — Serial protocol client (`PING`, `INFO`, `PLACE`, `KERNEL`, `BENCH`, `STREAM`)
- `edge_ai_assignment3_4/run_on_board.py` — Automated board evaluation script saving `results_<model>.json`
- `edge_ai_assignment3_4/TEAMS.csv` — Official team roster and team numbers
- `edge_ai_assignment3_4/README.md` — Original assignment instructions
- `edge_ai_assignment3_4/doorbell_gesture/doorbell_gesture.ino` — ESP32-S3 Arduino sketch
- `edge_ai_assignment3_4/doorbell_gesture/mlp.h` — C/ESP-NN runtime for float32 & int8 MLP inference
- `edge_ai_assignment3_4/doorbell_gesture/model.h` — Active model header (initially holds the `demo` model)

## 4. Technical Specifications
- **Hardware**: ESP32-S3-DevKitC-1 N16R8 (16 MB Flash, 8 MB OPI PSRAM, vector/SIMD instructions)
- **Sensor**: 6-axis IMU (`ax, ay, az` at 8192 LSB/g; `gx, gy, gz` at 65.5 LSB/(deg/s)), 50 Hz sampling
- **Window**: 100 samples × 6 channels = 2 seconds = 600 input features (`int16`)
- **Classes (6)**: `idle`, `wave`, `circle`, `shake`, `knock`, `tilt`
- **Dataset**: 600 training windows (100/class) and 120 held-out test windows (20/class), synthetic Team 1 style
- **Model Architecture**: MLP `600 -> 64 -> 32 -> 6` (~41,000 parameters)
- **Four Deployment Models**:
  1. `float` (`model_float.npz`) — Float32 baseline
  2. `ptq8` (`model_ptq8.npz`) — 8-bit Post-Training Quantisation
  3. `ptq2` (`model_ptq2.npz`) — 2-bit Post-Training Quantisation
  4. `qat2` (`model_qat2.npz`) — 2-bit Quantisation-Aware Training

## 5. Task Sequence & Submission Deliverables
- **Tasks 1–5**: Data exploration, Float32 baseline, custom NumPy quantiser (TODOs 1–3), PTQ sweep (8,6,4,3,2-bit), QAT with STE (TODO 4).
- **Task 6**: Export, flash, and measure all 4 models on ESP32-S3 (`results_float.json`, `results_ptq8.json`, `results_ptq2.json`, `results_qat2.json`).
- **Tasks 7–9**: Memory placement (`flash`, `sram`, `psram` warm/cold), ESP-NN kernels (`c`, `ansi`, `simd`), final deployment verdict.
- **Final Deliverables**:
  1. 3–5 min demonstration video on Google Drive ("anyone with the link", all 4 members speak, `ptq2` & `qat2` shown).
  2. PDF report (4 notebook plots, Tasks 6–9 tables, Q1–Q13 answers, 4 TODO explanations, debugging log, LLM log, contributions).
  3. GitHub repository (completed `doorbell_gesture.ipynb` with outputs, 4 `.npz` models, 4 `results_*.json` files, `doorbell_gesture/` sketch).
