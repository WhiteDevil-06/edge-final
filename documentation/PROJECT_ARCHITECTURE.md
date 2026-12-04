# EDGE-3 Project Architecture

## End-to-End Pipeline

```
6-Axis IMU Sensor (50 Hz, 2 s = 100x6 int16)
        │
        ▼
team_motion.py (Team 1 Synthetic Dataset: 600 train / 120 test)
        │
        ▼
doorbell_gesture.ipynb (Tasks 1–5)
  ├── Task 1: Sensor signal exploration (gestures.png)
  ├── Task 2: Float32 MLP Training (600 -> 64 -> 32 -> 6)
  ├── Task 3: Custom NumPy Quantiser (quantise_tensor, calibrate, quantise, int_forward)
  ├── Task 4: PTQ Sweep (8, 6, 4, 3, 2-bit weights)
  └── Task 5: QAT with STE (fake_quant -> ptq_vs_qat.png)
        │
        ▼
Model Artifacts (.npz): model_float.npz, model_ptq8.npz, model_ptq2.npz, model_qat2.npz
        │
        ▼
export_model.py ──► edge_ai_assignment3_4/doorbell_gesture/model.h
        │
        ▼
Arduino IDE (ESP32-S3-DevKitC-1 N16R8, Core 3.x, OPI PSRAM, USB CDC On Boot)
  ├── doorbell_gesture.ino (Serial text & binary CRC32 frame protocol)
  └── mlp.h (Float32 & Int8 runtime: Flash/SRAM/PSRAM + C/ANSI/SIMD kernels)
        │
        ▼
run_on_board.py + board_link.py (120 test windows + 200 warm / 100 cold benchmarks)
        │
        ▼
Board Results (results_float.json, results_ptq8.json, results_ptq2.json, results_qat2.json)
        │
        ▼
doorbell_gesture.ipynb (Tasks 7–9: Placement, ESP-NN Kernels, Final Verdict)
```

## Directory Layout
- `edge_ai_assignment3_4/` — Authoritative assignment kit (notebook, Python scripts, `TEAMS.csv`, `doorbell_gesture/` Arduino sketch). Kept in its original folder so all relative imports and `export_model.py` paths work without modification.
- `roles/` — Role definitions and individual activation instructions for the 4 team members.
- `global rules/` — Shared project context, development, notebook, Git, and hardware rules.
- `.agents/rules/` — Persistent Antigravity workspace rule (`edge3-project.md`).
- `models/` — Storage/archive for verified `.npz` model artifacts (also saved in `edge_ai_assignment3_4/` during notebook execution).
- `results/` — Storage/archive for verified `results_*.json` board outputs.
- `report/` — Final PDF report drafts, exported plots, and Q1–Q13 answers.
- `documentation/` — Architecture, execution guide, and contribution tracker.
- `logs/` — Setup log, debugging log, and LLM interaction log.
