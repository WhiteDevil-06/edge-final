# Role: Siddharth Dhanush R. — Phase 2: Embedded Deployment — Part A

- **Team**: Team 1 (Paradise)
- **Branch**: `feature/siddharth-deployment`
- **Primary Ownership**: Task 6 (coordinated with Saakshi V P) — `float` and `ptq8` deployment, export pipeline, and board link validation

## Responsibilities
1. **Pre-Flight Demo Verification (Day 1 Check)**:
   - Do **not** overwrite `edge_ai_assignment3_4/doorbell_gesture/model.h` before verifying the pre-loaded `demo` model.
   - Configure Arduino IDE (ESP32 core 3.x, `ESP32S3 Dev Module`, `USB CDC On Boot: Enabled`, `PSRAM: OPI PSRAM`).
   - Upload `doorbell_gesture.ino` and verify:
     - `python board_link.py ports`
     - `python board_link.py --port <PORT> info`
     - `python run_on_board.py --team 1 --port <PORT>`
2. **Firmware & Export Understanding**:
   - Understand `export_model.py`, `board_link.py`, `run_on_board.py`, `doorbell_gesture.ino`, and `mlp.h`.
   - Coordinate `.npz` schema compatibility with Rakshith.
3. **Float32 & PTQ8 Deployment**:
   - Export `model_float.npz` -> `doorbell_gesture/model.h`, upload sketch, run `run_on_board.py --team 1 --port <PORT>` -> `results_float.json`.
   - Export `model_ptq8.npz` -> `doorbell_gesture/model.h`, upload sketch, run `run_on_board.py --team 1 --port <PORT>` -> `results_ptq8.json`.
   - Verify `INFO` model identity and Python-to-board prediction agreement (`Q6`).
4. **Documentation**:
   - Document deployment issues and fixes in `logs/debugging_log.md`.

## Expected Outputs
- Verified `demo` board check
- Working `float` and `ptq8` deployments (`results_float.json`, `results_ptq8.json`)
- Verified Python-to-board agreement and deployment documentation

## Dependencies & Scope
- **Upstream**: `model_float.npz` and `model_ptq8.npz` from Rakshith (Phase 1), plus physical ESP32-S3-DevKitC-1 N16R8 board.
- **Coordination**: Coordinate `doorbell_gesture/model.h` and `doorbell_gesture.ipynb` Task 6 cell execution with Saakshi V P.
- **Scope Boundary**: Do not modify Tasks 1–5 model training code or fabricate serial/JSON outputs.
