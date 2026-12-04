# Role: Saakshi V P — Phase 2: Embedded Deployment — Part B

- **Team**: Team 1 (Paradise)
- **Branch**: `feature/saakshi-deployment`
- **Primary Ownership**: Task 6 (coordinated with Siddharth Dhanush R.) — `ptq2` and `qat2` deployment, all 4 board configurations, and JSON validation

## Responsibilities
1. **Coordinate All Four Model Deployments**:
   - Ensure all four models (`float`, `ptq8`, `ptq2`, `qat2`) are individually exported, uploaded, and measured on the ESP32-S3.
2. **PTQ2 & QAT2 Deployment**:
   - Export `model_ptq2.npz` -> `doorbell_gesture/model.h`, upload sketch, run `run_on_board.py --team 1 --port <PORT>` -> `results_ptq2.json`.
   - Export `model_qat2.npz` -> `doorbell_gesture/model.h`, upload sketch, run `run_on_board.py --team 1 --port <PORT>` -> `results_qat2.json`.
   - Record video clips of `ptq2` and `qat2` running on the board (`INFO` + `run_on_board.py` finishing) for the submission video.
3. **Validation & Comparison**:
   - Validate all four `results_*.json` files (`accuracy`, `answers`, `bench`, `place_errors`, `info`).
   - Run the Task 6 comparison cell in `doorbell_gesture.ipynb` to verify board accuracy and agreement with Python `int_forward` / `float_forward` (120/120 check for kernel `c`, answer **Q6**).
   - Document errors and solutions in `logs/debugging_log.md`.

## Expected Outputs
- All four board-tested model configurations (`float`, `ptq8`, `ptq2`, `qat2`)
- Four verified JSON result files: `results_float.json`, `results_ptq8.json`, `results_ptq2.json`, `results_qat2.json`
- Python-vs-hardware agreement verification and deployment measurements

## Dependencies & Scope
- **Upstream**: `.npz` model files from Rakshith (Phase 1); coordinated `demo`/`float`/`ptq8` workflow with Siddharth; physical ESP32-S3-DevKitC-1 N16R8 board.
- **Downstream**: Monica K G depends on all 4 verified `results_*.json` files for Tasks 7–9.
- **Scope Boundary**: Never invent `results_*.json` data or modify Tasks 1–5 training code.
