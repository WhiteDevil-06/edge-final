# Role: Rakshith Raghavendra — Phase 1: Dataset & Model Development

- **Team**: Team 1 (Paradise)
- **Branch**: `feature/rakshith-phase1`
- **Primary Ownership**: Tasks 1–5 in `edge_ai_assignment3_4/doorbell_gesture.ipynb` (including TODOs 1, 2a, 2b, 3, and 4)

## Responsibilities
1. **Task 1 — Sensor Data Analysis**:
   - Set `TEAM = 1` in `doorbell_gesture.ipynb`.
   - Inspect the 600 training windows and 120 held-out test windows (`100 x 6` int16 at 50 Hz).
   - Generate `gestures.png` and answer **Q1**.
2. **Task 2 — Float32 Neural-Network Training**:
   - Understand per-channel normalization (`MU`, `SD` of shape `(6,)`).
   - Train the `600 -> 64 -> 32 -> 6` MLP baseline and record `FLOAT_ACC`.
3. **Task 3 — Custom NumPy Quantiser (TODOs 1–3)**:
   - Implement `quantise_tensor(W, bits)` (symmetric per-tensor, `floor(v + 0.5)` rounding, `int8` storage).
   - Implement `calibrate(params, Xcal)` on 300 training windows.
   - Implement `quantise(params, act_max, bits)` (`in_scale`, `w_scale`, `int32` `bq`).
   - Implement `int_forward(layers, Xq)` matching `mlp.h` (`int32` accumulation, `np.float32` requantisation).
   - Pass all Task 3 check cells and validate 8-bit equivalence with `float_forward`.
   - Answer **Q2** and **Q3**.
4. **Task 4 — Post-Training Quantisation (PTQ)**:
   - Write down a prediction before running, then evaluate PTQ at 8, 6, 4, 3, and 2-bit weights.
5. **Task 5 — Quantisation-Aware Training (TODO 4)**:
   - Implement `fake_quant(x, maxabs, bits)` with Straight-Through Estimator (`x + (q - x).detach()`).
   - Run QAT at 8, 6, 4, 3, and 2 bits, generate `ptq_vs_qat.png`, and answer **Q4** and **Q5**.
6. **Task 6 Export Preparation**:
   - Save `model_float.npz`, `model_ptq8.npz`, `model_ptq2.npz`, and `model_qat2.npz` (and copy/archive verified copies to `models/` if desired while keeping `edge_ai_assignment3_4/` copies for `export_model.py`).

## Expected Outputs
- Completed Tasks 1–5 in `edge_ai_assignment3_4/doorbell_gesture.ipynb`
- 4 trained model files: `model_float.npz`, `model_ptq8.npz`, `model_ptq2.npz`, `model_qat2.npz`
- `gestures.png` and `ptq_vs_qat.png`
- Written technical & mathematical explanations for TODOs 1–4 and Q1–Q5

## Dependencies & Scope
- **Upstream**: Requires `.venv` with Python 3.10–3.12 and `EDGE-3-Python` kernel.
- **Downstream**: Siddharth & Saakshi depend on your 4 `.npz` model files for Task 6 board deployment.
- **Scope Boundary**: Do not modify `team_motion.py`, `export_model.py`, `doorbell_gesture.ino`, or `mlp.h`, and do not fabricate board `results_*.json` files.
