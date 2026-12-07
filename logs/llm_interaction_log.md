# LLM Interaction Log

Record meaningful AI assistance (what was asked, what the LLM answered, what was verified, and where the LLM was wrong or needed correction) for inclusion in the final PDF report.

## Template
- **Date / Member**:
- **Question / Prompt**:
- **LLM Response Summary**:
- **Verification / Where It Was Wrong**:

---


## 2026-12-06 — Phase 1 Quantiser & Bit-Exact `mlp.h` Alignment
- **Date / Member**: 2026-12-06 / Rakshith Raghavendra
- **Question / Prompt**: How to align custom NumPy `int_forward()` and PyTorch `fake_quant()` with `edge_ai_assignment3_4/doorbell_gesture/mlp.h` and `export_model.py` so that 8-bit integer inference matches the ESP32-S3 `c` kernel bit-for-bit, and how to verify all 4 `.npz` exports without overwriting the pre-loaded `demo` `model.h`.
- **LLM Response Summary**:
  1. Verified from `mlp.h` lines 116–124 and `export_model.py` lines 95–96 that the board computes `int32` accumulation followed by `float32` `floorf((float)acc * REQUANT[l] + 0.5f)` clamped to `[0, 127]`, and `scores = (float)acc * OUT_SCALE`. Matched this in NumPy using `np.float32` for `M`, `0.5`, `acc.astype(np.float32)`, and `out_scale`.
  2. Verified `fake_quant(x, maxabs, bits)` must accept both scalar `float` (`act_max[i]`) and 0-D `torch.Tensor` (`fc.weight.detach().abs().max()`) and apply `x + (q - x).detach()` for STE gradient flow.
  3. Used `export_model.py <model>.npz --out <scratch_path>` to run full schema/dtype/range validation on all 4 `.npz` files without touching `doorbell_gesture/model.h`.
- **Verification / Where It Was Wrong**: All checks verified directly against `mlp.h`, `export_model.py`, and executed notebook outputs (`float 0.875`, `int8 PTQ 0.858` with `97.5%` window agreement, `ptq2 0.425` -> `qat2 0.667`, all 4 `export_model.py` dry runs exited 0). No errors or discrepancies found.

---

## 2026-12-06 — Phase 2 Part A: USB-CDC `STREAM` Timeout Diagnosis & `float`/`ptq8` Hardware Verification
- **Date / Member**: 2026-12-06 / Siddharth Dhanush R.
- **Question / Prompt**: How to verify the pre-loaded `demo` model on the ESP32-S3-DevKitC-1 N16R8, diagnose `OSError: expected prediction 0, got S 0` during `run_on_board.py`, and deploy/verify `float` and `ptq8`.
- **LLM Response Summary**:
  1. Confirmed the board must be plugged into the native `USB` port (`CDCOnBoot=cdc`, `PSRAM=opi`) and verified `demo` first before overwriting `doorbell_gesture/model.h`.
  2. Diagnosed `why=timeout frames_ok=0` in `cmdStream()` by inspecting ESP32 core `3.3.12` `HWCDC.cpp` (default `256`-byte `rx_queue`) and fixed `board_link.py` (`_write_chunked` with 64-byte chunks + `1 ms` pacing) without editing `doorbell_gesture.ino` or `mlp.h`.
  3. Exported, flashed, and benchmarked `model_float.npz` (`results_float.json`) and `model_ptq8.npz` (`results_ptq8.json`) on `COM7`.
- **Verification / Where It Was Wrong**: Verified directly on physical ESP32-S3 (`COM7`): `demo` passed (`c=0.917`, `ansi/simd=0.925`); `float` passed (`c=0.875`, `120/120` laptop agreement); `ptq8` passed (`c/ansi/simd=0.858`, `120/120` laptop agreement, `sram simd warm=636.2 us`). No inaccuracies observed.

---

## 2026-12-06 — Phase 2 Part B: `ptq2` & `qat2` Deployment, Validation & Task 6 Notebook Execution
- **Date / Member**: 2026-12-06 / Saakshi V P
- **Question / Prompt**: Export, flash, and measure `model_ptq2.npz` and `model_qat2.npz` on `COM7`, validate all 4 `results_*.json` files against Python `float_forward` / `int_forward`, execute Task 6 Cell 26 in `doorbell_gesture.ipynb`, and draft Q6.
- **LLM Response Summary**:
  1. Exported, flashed, and benchmarked `ptq2` (`results_ptq2.json`) and `qat2` (`results_qat2.json`) on `COM7`.
  2. Verified `120/120` Python-to-board `c` kernel agreement across all 4 models (`float`, `ptq8`, `ptq2`, `qat2`) and confirmed `ptq2`/`qat2` ESP-NN (`ansi`/`simd`) boundary flips (`107/120` and `102/120`).
  3. Verified Python 3.13 `torch` reproduces Phase 1 weights identically (`max |P[0][0] - model_float W0| = 0.0`) and recorded Cell 26 output in `doorbell_gesture.ipynb` plus Q6 writeup in `report/phase2_report_deployment.md`.
- **Verification / Where It Was Wrong**: All metrics verified directly from hardware runs on `COM7`, `results_*.json` files, and executed Task 6 cell output. No errors observed.

---

## 2026-12-07 — Phase 3: Hardware Placement, ESP-NN Analysis & Final Verdict (Tasks 7–9)
- **Date / Member**: 2026-12-07 / Monica K G
- **Question / Prompt**: Execute Tasks 7–9 in `doorbell_gesture.ipynb` using all 4 `results_*.json` files, generate `placement.png` and `verdict.png`, explain why warm and cold times were similar on this model (`Q7`), and determine the final deployment verdict (`Q13`).
- **LLM Response Summary**:
  1. Executed Tasks 7–9 (`Cells 29, 32, 35`) and embedded stdout + `placement.png` / `verdict.png` outputs into `edge_ai_assignment3_4/doorbell_gesture.ipynb`.
  2. Verified ESP32-S3 DCache size (`32 KB` default, configurable up to `64 KB`) against model sizes (`41,048 B` and `162,968 B`): because both exceed `32 KB`, even warm Flash/PSRAM runs thrash DCache, explaining the large `sram` vs. `psram` vs. `flash` gap (`636.2 us` vs. `1253.9 us` vs. `2084.2 us` for `ptq8 simd`) alongside the smaller `~1–17 us` warm-vs-cold delta.
  3. Computed `5.13×` SIMD speedup over `c` (`1.46×` `ansi` over `c`) and selected `ptq8 + sram + simd` (`0.858` acc, `41,048 B`, `636.2 us`) as the production configuration (`report/phase3_report_hardware.md`, Q7–Q13).
- **Verification / Where It Was Wrong**: All numbers verified directly against `results_float.json`, `results_ptq8.json`, `results_ptq2.json`, `results_qat2.json`, and generated notebook outputs (`exec=15..17`). No inaccuracies observed.
