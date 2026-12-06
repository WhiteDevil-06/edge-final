# EDGE-3 Phase 2 Report Section — Embedded Deployment (Team 1: Paradise)

- **Members**: Siddharth Dhanush R. (Part A: `demo`, `float`, `ptq8`) & Saakshi V P (Part B: `ptq2`, `qat2`, all 4 board validations)
- **Hardware**: ESP32-S3-DevKitC-1 N16R8 (`240 MHz`, `16 MB Flash`, `8 MB OPI PSRAM`), port `COM7`
- **Arduino Core / Settings**: `esp32` by Espressif Systems `3.3.12`, Board `ESP32S3 Dev Module`, `USB CDC On Boot: Enabled`, `PSRAM: OPI PSRAM`
- **Result Files**:
  - `edge_ai_assignment3_4/results_float.json` (and `results/results_float.json`)
  - `edge_ai_assignment3_4/results_ptq8.json` (and `results/results_ptq8.json`)
  - `edge_ai_assignment3_4/results_ptq2.json` (and `results/results_ptq2.json`)
  - `edge_ai_assignment3_4/results_qat2.json` (and `results/results_qat2.json`)

---

## 1. Task 6 Model Deployment & Python-to-Board Verification (120 Held-Out Windows)

| Model | Storage / Weight Bits | `model_bytes` | `model_ram` | Laptop Acc | Board `c` Acc (Match) | Board `ansi` Acc (Match vs Laptop) | Board `simd` Acc (Match vs Laptop) | Max Score Diff (`c` vs Laptop) |
|---|---|---:|---:|---:|---|---|---|---|
| `float` | `float32` / 32-bit | `162,968` | `8,192` | `0.875` | `0.875` (**120/120**) | N/A | N/A | `0.000023` |
| `ptq8` | `int8` / 8-bit | `41,048` | `2,048` | `0.858` | `0.858` (**120/120**) | `0.858` (120/120) | `0.858` (120/120) | `0.000005` |
| `ptq2` | `int8` / 2-bit | `41,048` | `2,048` | `0.425` | `0.425` (**120/120**) | `0.408` (107/120) | `0.408` (107/120) | `0.000005` |
| `qat2` | `int8` / 2-bit | `41,048` | `2,048` | `0.667` | `0.667` (**120/120**) | `0.633` (102/120) | `0.633` (102/120) | `0.000005` |

- **Memory Availability Reported by `INFO`**:
  - `float`: `sram_free = 333,032` (`sram_largest = 270,324`), `psram_free = 8,115,756` (`psram_largest = 7,995,380`). `162,968` bytes fit in internal SRAM (`place_errors = {}`).
  - `ptq8`, `ptq2`, `qat2`: `sram_free = 339,128` (`sram_largest = 278,516`), `psram_free = 8,115,756` (`psram_largest = 7,995,380`). `41,048` bytes fit easily in internal SRAM (`place_errors = {}`).

---

## 2. Measured Hardware Latencies Across All 4 Models (`avg_us`, `min_us`–`max_us`)

| Model | Place | `c` Warm (us) | `c` Cold (us) | `ansi` Warm (us) | `ansi` Cold (us) | `simd` Warm (us) | `simd` Cold (us) |
|---|---|---:|---:|---:|---:|---:|---:|
| `float` | `flash` | `6457.3` | `6460.9` | — | — | — | — |
| `float` | `sram` | `2241.5` | `2244.2` | — | — | — | — |
| `float` | `psram` | `3908.8` | `3910.1` | — | — | — | — |
| `ptq8` | `flash` | `3886.5` | `3890.9` | `2866.1` | `2869.8` | `2084.2` | `2100.9` |
| `ptq8` | `sram` | `3265.4` | `3268.5` | `2242.5` | `2245.2` | `636.2` | `639.0` |
| `ptq8` | `psram` | `3694.2` | `3695.6` | `2670.6` | `2671.5` | `1253.9` | `1256.5` |
| `ptq2` | `flash` | `3885.4` | `3889.5` | `2866.1` | `2869.3` | `2084.2` | `2100.4` |
| `ptq2` | `sram` | `3264.2` | `3267.1` | `2242.5` | `2244.9` | `636.2` | `638.6` |
| `ptq2` | `psram` | `3692.8` | `3693.8` | `2670.5` | `2671.2` | `1253.9` | `1255.9` |
| `qat2` | `flash` | `3885.2` | `3889.2` | `2866.0` | `2869.4` | `2084.2` | `2100.3` |
| `qat2` | `sram` | `3264.2` | `3266.9` | `2242.4` | `2244.9` | `636.1` | `638.6` |
| `qat2` | `psram` | `3692.7` | `3693.7` | `2670.5` | `2671.4` | `1254.0` | `1256.0` |

---

## 3. Answer to Question Q6

### Q6. Does the board with kernel `c` give the exact same answers as `int_forward`, and why is this possible with integers?
- **Measured Result**: **Yes — 100% agreement (`120 / 120` held-out test windows)** for all three integer models (`ptq8`, `ptq2`, `qat2`) between Python's `int_forward` and the ESP32-S3 `c` kernel, with maximum raw output-score difference of only `0.000005` (solely from `round(v, 5)` JSON serialization in `run_on_board.py`).
- **Why Exact Integer Agreement Is Possible**:
  1. **Exact Integer Accumulation**: Both `int_forward` and `mlp.h` accumulate `int32_t acc = bq + sum(Wq * aq)` in exact two's-complement 32-bit integer arithmetic. Integer addition and multiplication are exact and associative without any floating-point mantissa truncation or FMA contraction differences across x86 vs. Xtensa LX7.
  2. **Identical Requantisation & Rounding Rule**: Both implementations compute `M = np.float32(in_scale * w_scale / next_in_scale)` in IEEE-754 single-precision (`float32`), apply `floor(acc * M + 0.5f)`, and clamp to `[0, 127]`.
  3. **Why Float Models Differ Across Machines**: Floating-point matrix multiplication accumulates non-associative rounding errors whose order depends on compiler vectorization, FMA instructions, and register precision, whereas integer MAC + identical `float32` requantisation yields deterministic, bit-exact predictions across laptop and microcontroller.
