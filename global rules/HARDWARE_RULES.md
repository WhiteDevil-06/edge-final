# Hardware Rules

## Target Hardware
- **Board**: ESP32-S3-DevKitC-1 N16R8 (16 MB Flash, 8 MB OPI PSRAM)
- **Arduino IDE**: `esp32` by Espressif Systems **3.x** (includes ESP-NN; no extra library needed)
- **Required Tools Menu Settings**:
  - **Board**: `ESP32S3 Dev Module`
  - **USB CDC On Boot**: `Enabled`
  - **PSRAM**: `OPI PSRAM`

## Mandatory Hardware Rules
1. **Demo Verification First**: Do NOT overwrite `edge_ai_assignment3_4/doorbell_gesture/model.h` until the pre-loaded `demo` model has been uploaded and verified via:
   - `python board_link.py ports`
   - `python board_link.py --port <PORT> info`
   - `python run_on_board.py --team 1 --port <PORT>`
2. **Never Claim Unverified Uploads**: Only report board uploads, `INFO` outputs, or `BENCH`/`STREAM` results that were actually executed on physical hardware.
3. **Never Invent Serial Results**: Do not fabricate `results_*.json` files or benchmark timings.
4. **Preserve Working Firmware**: Do not modify `doorbell_gesture.ino` or `mlp.h` unless a verified bug requires it and the team agrees.
5. **Run Hardware Experiments Only When Connected**: If the ESP32-S3 is not connected, prepare software/scripts and mark hardware runs as **PENDING**.
6. **Document Actual Measurements**: Record real `sram_free`, `psram_free`, `place_errors` (e.g., `ERR place=sram` for float32 if it doesn't fit), and warm/cold timings in `results_<model>.json` and `logs/debugging_log.md`.
