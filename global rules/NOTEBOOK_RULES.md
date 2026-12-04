# Notebook Rules

1. **Single Master Notebook**: `edge_ai_assignment3_4/doorbell_gesture.ipynb` is the sole official academic record. Do NOT create duplicate notebooks (no per-member copies).
2. **Preserve Structure**: Keep the original task sequence (Tasks 1–9), markdown instructions, questions (Q1–Q13), TODO locations, and validation/check cells intact.
3. **Set Team Number**: `TEAM = 1` must be set in Cell 1 (matching Team 1 "Paradise" in `TEAMS.csv`).
4. **Do Not Bypass Check Cells**: Every `assert` and verification cell must pass genuinely.
5. **Five Required Functions**: All team members must understand and be able to explain:
   1. `quantise_tensor(W, bits)` — Symmetric per-tensor weight quantisation (`int8` storage, range `±(2^(bits-1)-1)`).
   2. `calibrate(params, Xcal)` — Measures max `|value|` entering each layer on 300 training windows.
   3. `quantise(params, act_max, bits)` — Quantises weights and computes `in_scale`, `w_scale`, and `int32` `bq`.
   4. `int_forward(layers, Xq)` — Integer-only forward pass matching `mlp.h` (`int32` accumulation, `np.float32` requantisation with `floor(x + 0.5)`).
   5. `fake_quant(x, maxabs, bits)` — PyTorch QAT forward rounding with Straight-Through Estimator (`x + (q - x).detach()`).
6. **8-Bit Equivalence Gate**: At 8 bits, `int_forward(L8, Xtq)` must closely agree with `float_forward(P, Xt)` as verified by the Task 3 check cell before proceeding to Tasks 4–6.
7. **Reproducibility**: Keep the supplied `torch.manual_seed(TEAM)` and `seed=TEAM + 1000` so re-running produces identical `.npz` models. If anything before Task 6 changes, all four models must be re-exported and re-measured on the board.
8. **Working Directory**: Run the notebook from `edge_ai_assignment3_4/` so relative imports (`team_motion`) and relative outputs (`gestures.png`, `ptq_vs_qat.png`, `model_*.npz`, `results_*.json`) resolve cleanly.
