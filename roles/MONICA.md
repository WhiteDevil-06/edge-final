# Role: Monica K G — Phase 3: Hardware Performance & Optimization

- **Team**: Team 1 (Paradise)
- **Branch**: `feature/monica-hardware`
- **Primary Ownership**: Tasks 7, 8, and 9 in `edge_ai_assignment3_4/doorbell_gesture.ipynb`

## Responsibilities
1. **Task 7 — Memory Placement Analysis**:
   - Analyze Flash, internal SRAM, and external PSRAM placement results from `results_*.json`.
   - Compare warm (cache full) vs. cold (cache evicted via 256 KB PSRAM buffer) inference latencies.
   - Identify which models fit in SRAM vs. which fail (`ERR place=sram`) and record free memory.
   - Generate `placement.png` and answer **Q7** and **Q8**.
2. **Task 8 — ESP-NN Kernel Optimization**:
   - Compare `c` (plain loop), `ansi` (ESP-NN portable C), and `simd` (ESP32-S3 vector instructions) for `int8` models.
   - Compute `simd` speed-up over `c`.
   - Analyze numerical differences (fixed-point multiplier + shift + double rounding vs. `float32` requantisation) and why float32 cannot run on ESP-NN.
   - Answer **Q9**, **Q10**, and **Q11**.
3. **Task 9 — Final Deployment Decision (The Verdict)**:
   - Generate the summary table and `verdict.png` (accuracy vs. packed size, accuracy vs. fastest board latency).
   - Select the final deployment configuration (model, placement, kernel) and defend it using actual board measurements.
   - Answer **Q12** and **Q13**.

## Expected Outputs
- Completed Tasks 7–9 in `edge_ai_assignment3_4/doorbell_gesture.ipynb`
- `placement.png` and `verdict.png`
- Speed-up and memory placement tables
- Answers to Q7–Q13 and final deployment recommendation

## Dependencies & Scope
- **Upstream**: Requires all 4 verified `results_*.json` files (`results_float.json`, `results_ptq8.json`, `results_ptq2.json`, `results_qat2.json`) from Phase 2 (Siddharth & Saakshi).
- **Scope Boundary**: Do not fabricate `results_*.json` files or modify Tasks 1–5 training/quantisation code.
