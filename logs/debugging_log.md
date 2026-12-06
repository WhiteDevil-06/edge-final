# Debugging Log

Record actual errors encountered during notebook execution, model export, Arduino compilation, serial communication, or board benchmarking, along with root cause and verified fix.

## Template
- **Date / Member**:
- **Component**:
- **Error Message**:
- **Root Cause**:
- **Fix & Verification**:

---

## 2026-12-04 — Windows Application Control Blocking `torch_python.dll` & `jupyter.exe`
- **Member**: Environment Setup
- **Component**: `.venv` (`torch 2.15.0`, `jupyter.exe`)
- **Error Message**: `OSError: [WinError 4551] An Application Control policy has blocked this file. Error loading "...\.venv\Lib\site-packages\torch\lib\torch_python.dll"` (and same `WinError 4551` on `.venv\Scripts\jupyter.exe`).
- **Root Cause**: Windows Smart App Control / Application Control policy on the host machine blocks unsigned/unverified binaries (`torch_python.dll` and pip-generated `.exe` entry-point shims).
- **Status / Options**:
  1. **Local**: Use `python -m <module>` (`.venv\Scripts\python.exe` works for `numpy`, `pyserial`, `matplotlib`, `ipykernel`, `export_model.py`, `board_link.py`, `run_on_board.py`). If PyTorch must run locally, the user would need to adjust Windows Smart App Control / App Control settings on their own PC.
  2. **Colab Fallback (per `edge_ai_assignment3_4/README.md`)**: Run Tasks 1–5 in Google Colab (uploading `doorbell_gesture.ipynb` and `team_motion.py`), download the four `.npz` model files (`model_float.npz`, `model_ptq8.npz`, `model_ptq2.npz`, `model_qat2.npz`), and run all board steps (`export_model.py`, `board_link.py`, `run_on_board.py`) locally with `.venv\Scripts\python.exe`.

---

## 2026-12-06 — `HWCDC` 256-Byte RX Queue Overflow During `STREAM` (`why=timeout frames_ok=0`)
- **Date / Member**: 2026-12-06 / Siddharth Dhanush R.
- **Component**: `edge_ai_assignment3_4/board_link.py` (`Board.stream()`) + ESP32-S3 Arduino Core `3.3.12` (`HWCDC.cpp`)
- **Error Message**: `OSError: expected prediction 0, got S 0` from `run_on_board.py` (with board `'S'` frame reporting `why=timeout frames_ok=0 bad_crc=0 bad_len=0 predictions=0`).
- **Root Cause**: With `USB CDC On Boot: Enabled` (`HWCDC`), Arduino ESP32 core `3.3.12` initializes `HWCDC`'s `rx_queue` to a default of `256` bytes (`HWCDC.cpp` line 416). Writing an entire `1,213`-byte `'D'` window frame in one `serial.write()` burst overflowed the 256-byte RX queue before `cmdStream()` could drain it, causing `cmdStream()` to wait for the dropped tail bytes until its 3-second timeout fired.
- **Fix & Verification**:
  - Updated `Board.stream()` in `edge_ai_assignment3_4/board_link.py` to send frames via `_write_chunked()` (64-byte chunks with `flush()` and `0.001 s` pacing), leaving `doorbell_gesture.ino` and `mlp.h` untouched.
  - Verified on physical ESP32-S3 (`COM7`):
    - `demo`: `c=0.917`, `ansi=0.925`, `simd=0.925`, all `flash`/`sram`/`psram` warm & cold benchmarks passed.
    - `float`: `c=0.875` (`120/120` match with laptop `float_forward`), saved `results_float.json`.
    - `ptq8`: `c/ansi/simd=0.858` (`120/120` match with laptop `int_forward` and across all 3 kernels), saved `results_ptq8.json`.

---

## 2026-12-06 — Phase 2 Part B (`ptq2` & `qat2`) Verification & ESP-NN Kernel Divergence Note
- **Date / Member**: 2026-12-06 / Saakshi V P
- **Component**: `ptq2` and `qat2` deployment on `COM7` (`doorbell_gesture/model.h`, `mlp.h`, `doorbell_gesture.ipynb` Cell 26)
- **Observation**:
  - `ptq2` (`c`: `0.425`, `120/120` laptop match) dropped slightly on `ansi`/`simd` (`0.408`, `107/120` match with `c`).
  - `qat2` (`c`: `0.667`, `120/120` laptop match) dropped slightly on `ansi`/`simd` (`0.633`, `102/120` match with `c`).
  - `ptq8` had `120/120` agreement across `c`, `ansi`, and `simd` (`0.858`).
- **Root Cause**: Expected hardware-vs-software arithmetic difference documented in `mlp.h` and Task 8: `c` requantises with a single `float32` multiply `floorf(acc * REQUANT[l] + 0.5f)`, whereas ESP-NN (`ansi`/`simd`) converts `REQUANT[l]` into fixed-point `(qMult, qShift)` and rounds twice. Low-bit (`2`-bit) models have smaller class margins near decision boundaries, so tiny rounding differences flip more borderline windows than at `8` bits.
- **Verification**: All 4 `results_*.json` schemas validated (`team=1`, `place_errors={}`, `bench` rows `6` for `float` and `18` each for `ptq8`/`ptq2`/`qat2`), and Task 6 Cell 26 output recorded in `edge_ai_assignment3_4/doorbell_gesture.ipynb`.
