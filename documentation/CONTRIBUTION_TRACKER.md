# Contribution Tracker — Team 1 (Paradise)

| Member | Role / Phase | Assigned Tasks | Status | Key Deliverables |
|---|---|---|---|---|
| **Rakshith Raghavendra** | Phase 1: Dataset & Model Development | Tasks 1–5 (TODOs 1–4) | Completed | Completed Tasks 1–5, 4 `.npz` models, `gestures.png`, `ptq_vs_qat.png`, math explanations (`report/phase1_report_rakshith.md`) |
| **Siddharth Dhanush R.** | Phase 2: Embedded Deployment — Part A | Task 6 (`float`, `ptq8`, export & link) | Completed | Demo board check, `board_link.py` USB-CDC chunked streaming fix, `float` & `ptq8` export/upload/verification (`results_float.json`, `results_ptq8.json`), deployment logs |
| **Saakshi V P** | Phase 2: Embedded Deployment — Part B | Task 6 (`ptq2`, `qat2`, all 4 board runs) | Completed | `ptq2` & `qat2` export/upload/benchmarks (`results_ptq2.json`, `results_qat2.json`), all 4 JSON & 120/120 `c`-kernel validation, Task 6 notebook output, Phase 2 report & Q6 (`report/phase2_report_deployment.md`) |
| **Monica K G** | Phase 3: Hardware Performance & Optimization | Tasks 7–9 | Completed | Tasks 7–9 notebook outputs, `placement.png`, `verdict.png`, ESP-NN & memory placement tables, Q7–Q13 & final verdict (`report/phase3_report_hardware.md`) |

## Shared Deliverables Checklist
- [ ] All 4 members understand all 5 functions (`quantise_tensor`, `calibrate`, `quantise`, `int_forward`, `fake_quant`)
- [x] Completed `edge_ai_assignment3_4/doorbell_gesture.ipynb` with all outputs
- [x] 4 `.npz` model files (`model_float.npz`, `model_ptq8.npz`, `model_ptq2.npz`, `model_qat2.npz`)
- [x] 4 `results_*.json` files from actual ESP32-S3 hardware runs
- [ ] PDF report (plots, tables, Q1–Q13, TODO explanations, debugging & LLM logs, contributions)
- [ ] 3–5 min demonstration video on Google Drive (anyone with link, all 4 members speak)
