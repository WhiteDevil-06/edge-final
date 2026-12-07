# EDGE-3 Phase 3 Report Section — Hardware Performance & Optimization (Team 1: Paradise)

- **Member**: Monica K G
- **Phase**: Phase 3 — Hardware Performance & Optimization (Tasks 7–9)
- **Branch**: `feature/monica-hardware`
- **Hardware**: ESP32-S3-DevKitC-1 N16R8 (`240 MHz`, `16 MB Flash`, `8 MB OPI PSRAM`, `32 KB` default DCache)
- **Master Notebook**: [`edge_ai_assignment3_4/doorbell_gesture.ipynb`](../edge_ai_assignment3_4/doorbell_gesture.ipynb)
- **Generated Plots**: [`edge_ai_assignment3_4/placement.png`](../edge_ai_assignment3_4/placement.png), [`edge_ai_assignment3_4/verdict.png`](../edge_ai_assignment3_4/verdict.png)

---

## 1. Task 7 — Memory Placement Analysis (`placement.png`)

### Kernel `c` Warm vs. Cold Latencies (200 warm, 100 cold inferences)

| Model | `model_bytes` | `flash` Warm (`us`) | `flash` Cold (`us`) | `sram` Warm (`us`) | `sram` Cold (`us`) | `psram` Warm (`us`) | `psram` Cold (`us`) | `place_errors` |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| `float` | `162,968` | `6457.3` | `6460.9` | `2241.5` | `2244.2` | `3908.8` | `3910.1` | `{}` (all fit) |
| `ptq8` | `41,048` | `3886.5` | `3890.9` | `3265.4` | `3268.5` | `3694.2` | `3695.6` | `{}` (all fit) |
| `ptq2` | `41,048` | `3885.4` | `3889.5` | `3264.2` | `3267.1` | `3692.8` | `3693.8` | `{}` (all fit) |
| `qat2` | `41,048` | `3885.2` | `3889.2` | `3264.2` | `3266.9` | `3692.7` | `3693.7` | `{}` (all fit) |

### `simd` Warm vs. Cold Latencies (Int8 Models — Highlights Cache Effect Clearly)

| Model | `flash` `simd` Warm / Cold (`us`) | `sram` `simd` Warm / Cold (`us`) | `psram` `simd` Warm / Cold (`us`) |
|---|---:|---:|---:|
| `ptq8` | `2084.2` / `2100.9` (`+16.7 us`) | `636.2` / `639.0` (`+2.8 us`) | `1253.9` / `1256.5` (`+2.6 us`) |
| `ptq2` | `2084.2` / `2100.4` (`+16.2 us`) | `636.2` / `638.6` (`+2.4 us`) | `1253.9` / `1255.9` (`+2.0 us`) |
| `qat2` | `2084.2` / `2100.3` (`+16.1 us`) | `636.1` / `638.6` (`+2.5 us`) | `1254.0` / `1256.0` (`+2.0 us`) |

- **Free Memory Reported by `INFO`**:
  - `float`: `sram_free = 333,032` bytes (`sram_largest = 270,324` bytes); `psram_free = 8,115,756` bytes (`psram_largest = 7,995,380` bytes).
  - `ptq8` / `ptq2` / `qat2`: `sram_free = 339,128` bytes (`sram_largest = 278,516` bytes); `psram_free = 8,115,756` bytes (`psram_largest = 7,995,380` bytes).

---

## 2. Task 8 — ESP-NN Kernel Optimization (`sram`, Warm)

| Model | `c` (`us`) | `ansi` (`us`) | `simd` (`us`) | `ansi` Speed-up vs. `c` | `simd` Speed-up vs. `c` | `ansi` Match vs. `c` | `simd` Match vs. `c` |
|---|---:|---:|---:|---:|---:|---:|---:|
| `ptq8` | `3265.4` | `2242.5` | `636.2` | `1.46×` | **`5.13×`** | `120/120` | `120/120` |
| `ptq2` | `3264.2` | `2242.5` | `636.2` | `1.46×` | **`5.13×`** | `107/120` | `107/120` |
| `qat2` | `3264.2` | `2242.4` | `636.1` | `1.46×` | **`5.13×`** | `102/120` | `102/120` |

---

## 3. Task 9 — Final Verdict Table (`verdict.png`)

| Model | Bits | Stored Bytes | Packed Bytes | Board Accuracy (`c`) | Board Accuracy (`simd`) | Fastest Latency (`us`) | Fastest Config |
|---|---:|---:|---:|---:|---:|---:|---|
| `float` | `32` | `162,968` | `162,968` | `0.875` | — | `2241.5` | `sram + c` |
| `ptq8` | `8` | `41,048` | `40,742` | `0.858` | `0.858` | `636.2` | `sram + simd` |
| `ptq2` | `2` | `41,048` | `10,185` | `0.425` | `0.408` | `636.2` | `sram + simd` |
| `qat2` | `2` | `41,048` | `10,185` | `0.667` | `0.633` | `636.1` | `sram + simd` |

---

## 4. Answers to Questions Q7–Q13

### Q7. Why do warm times hardly depend on where the weights are, while cold times do? (Cache size vs. weight size)
- **Hardware Context**: On the ESP32-S3, internal **SRAM** connects directly to the CPU without external cache misses, whereas external **Flash** and **PSRAM** are accessed through the **32 KB Data Cache (DCache)** (configurable up to 64 KB).
- **What Happened in Our Measurements**:
  - Both our `int8` weights (**`41,048` bytes ≈ 40.1 KB**) and our `float` weights (**`162,968` bytes ≈ 159.1 KB**) **exceed the 32 KB DCache**.
  - Normally, for tiny models (`< 32 KB`), warm runs hit entirely inside DCache regardless of whether weights live in Flash or PSRAM, while `cold=1` (evicting cache by streaming the 256 KB `evictBuf` in PSRAM) forces expensive Flash/PSRAM refills.
  - Because our models (`40.1 KB` and `159.1 KB`) are **larger than 32 KB**, each inference streams sequentially across more bytes than DCache can hold, causing **self-eviction (cache thrashing)** even during warm runs! That is why **even warm runs** pay Flash/PSRAM bus stalls (`ptq8 simd`: `636.2 us` in SRAM vs. `1253.9 us` in PSRAM vs. `2084.2 us` in Flash; `float c`: `2241.5 us` in SRAM vs. `3908.8 us` in PSRAM vs. `6457.3 us` in Flash), while `cold=1` adds only the extra initial refill of the remaining ~32 KB (`+16.1–16.7 us` in `flash simd` and `+1–4 us` in `c`).
  - Notice also that for `float`, moving from `flash` (`6457.3 us`) to `sram` (`2241.5 us`) saves `4.22 ms` (`2.88×` speedup), because streaming 163 KB over SPI Flash dominates the FPU compute time.

### Q8. Which models fit in SRAM, how much SRAM was free, and what would a 2 MB model cost?
- **Models Fitting in SRAM**: **All four models (`float`, `ptq8`, `ptq2`, `qat2`) fit in internal SRAM** with zero placement errors (`place_errors = {}`):
  - `float` needed `162,968` bytes (plus alignment padding) and had `sram_free = 333,032` bytes (`sram_largest = 270,324` bytes free contiguous block).
  - `ptq8`, `ptq2`, and `qat2` each needed `41,048` bytes and had `sram_free = 339,128` bytes (`sram_largest = 278,516` bytes free contiguous block).
- **2 MB Model Scenario**: A `2 MB` (`2,097,152` bytes) weight tensor cannot fit in internal SRAM (`~339 KB` free), so `PLACE sram` would fail with `ERR place=sram not enough free memory there`. It would have to live in **Flash** (`16 MB`) or external **OPI PSRAM** (`8 MB`), costing:
  1. Complete loss of SRAM-speed execution (every pass would stream `2 MB >> 32 KB` DCache through external SPI/OPI buses).
  2. Roughly **`2×` to `3.3×` higher latency per byte** (`1253.9 us` PSRAM / `2084.2 us` Flash vs. `636.2 us` SRAM for `41 KB` SIMD, scaling proportionally with weight size to roughly `~64–106 ms` for 2 MB).

### Q9. How much faster is `simd` than `c`, is `ansi` faster than `c`, and where does the speed-up come from?
- **Measured Speed-ups (SRAM, warm)**:
  - `simd` vs. `c`: **`5.13×` faster** (`3265.4 us` → `636.2 us` on `ptq8`; `3264.2 us` → `636.2 us` on `ptq2`; `3264.2 us` → `636.1 us` on `qat2`).
  - `ansi` vs. `c`: **`1.46×` faster** (`3265.4 us` → `2242.5 us`).
- **Where the Speed-up Comes From**:
  - The modest `1.46×` gain from `c` to `ansi` comes from Espressif's portable C optimization (tighter pointer/accumulator loops and integer fixed-point `(qMult, qShift)` requantisation instead of per-neuron `float32` `floorf()` calls inside the inner loop).
  - The dominant **`3.52×` jump from `ansi` (`2242.5 us`) to `simd` (`636.2 us`)** comes from **ESP32-S3 vector (PIE/SIMD) instructions**, which load 128 bits (`16` × `int8` weights and `16` × `int8` activations) and perform parallel `int8` multiply-accumulates per cycle instead of scalar 1-element-at-a-time loops.

### Q10. Why does ESP-NN (`ansi`/`simd`) disagree with `c` on a few windows, and more often for 2-bit models?
- **Measured Disagreements**:
  - `ptq8`: `0 / 120` disagreements (`120/120` match, `0.858` on all kernels).
  - `ptq2`: `13 / 120` disagreements (`107/120` match; `0.425` on `c` → `0.408` on `ansi`/`simd`).
  - `qat2`: `18 / 120` disagreements (`102/120` match; `0.667` on `c` → `0.633` on `ansi`/`simd`).
- **Root Cause**:
  1. In `mlp.h`, the `c` kernel computes hidden-layer requantisation in one step using `float32`: `floorf((float)acc * REQUANT[l] + 0.5f)`.
  2. ESP-NN (`ansi` and `simd`) uses TFLite-Micro style **integer-only fixed-point requantisation**: `mlpBegin()` splits `REQUANT[l]` into a 31-bit integer multiplier `qMult[l]` and exponent shift `qShift[l]`, and ESP-NN performs two rounding operations (rounding the 64-bit product with `qMult` and rounding during the arithmetic right shift by `qShift`).
  3. An occasional `±1` LSB difference in hidden-layer activations can flip borderline test windows. At `8` bits (`ptq8`), weights retain high SNR and class logit margins are wide, so none of the 120 windows cross a decision boundary (`120/120`). At **`2` bits (`ptq2`, `qat2`)**, extreme weight quantisation noise shrinks the margin between the top two class scores across many windows, causing `±1` hidden-unit rounding differences to flip `13` (`ptq2`) and `18` (`qat2`) borderline predictions.

### Q11. Why can't ESP-NN run the float model?
- ESP-NN's optimized kernels (`esp_nn_fully_connected_s8_ansi`, `esp_nn_fully_connected_s8_esp32s3`) are written strictly for **`int8_t` weights and `int8_t` activations** (`int32_t` accumulators + 128-bit `s8` vector MAC instructions). `float32` models store 4-byte IEEE floating-point weights and compute floating-point MACs, which have no `s8` SIMD representation; therefore `doorbell_gesture.ino` rejects `KERNEL ansi`/`simd` on `float` with `ERR this is a float model: ESP-NN only runs int8 layers`.

### Q12. How would you pack 2-bit weights, and what would unpacking cost at inference time?
- **Packing Scheme**: Each 2-bit weight takes only 3 values `{-1, 0, +1}` (fits in 2 bits, e.g., unsigned codes `00 = 0`, `01 = +1`, `11 = -1`, or offset-binary `val + 1` in `{0, 1, 2}`). Packing **4 weights per byte** shrinks the weight storage of `40,640` weights (`600×64 + 64×32 + 32×6`) plus `102` `int32` biases (`408 B`) from `41,048` bytes down to **`~10,568` bytes** (or `10,185` bytes for `40,742 × 2 / 8`).
- **Unpacking Cost**:
  1. **Compute Overhead**: During inference, each packed byte requires bit-shifting and masking (`(packed >> (2 * k)) & 0x03`) plus sign-extension / offset subtraction (`- 1`) for every weight.
  2. **SIMD Incompatibility Without Staging**: ESP32-S3's `esp_nn_fully_connected_s8_esp32s3` expects contiguous `int8_t` weight arrays. To use `simd`, the firmware would have to unpack weights on the fly into an `int8_t` SRAM scratch buffer (adding latency and temporary RAM), or fall back to a custom scalar/bit-sliced loop that gives up much of the `5.13×` ESP-NN vector speedup.

### Q13. Which version would you ship in the doorbell, with which placement and kernel, and why?
- **Ship Configuration**: **`ptq8` (`model_ptq8.npz`) placed in `sram` running with kernel `simd`**.
- **Quantitative Justification**:
  1. **Accuracy (`0.858`)**: Achieves **`85.8%`** on-board across all kernels (`120/120` agreement between `c`, `ansi`, and `simd`), losing only `1.7%` vs. `float` (`0.875`) while vastly outperforming `qat2` (`0.633` on `simd`) and `ptq2` (`0.408` on `simd`).
  2. **Speed (`636.2 us` / `0.64 ms`)**: **`3.52×` faster** than the fastest `float` configuration (`2241.5 us` `sram + c`), **`5.13×` faster** than `ptq8 sram + c` (`3265.4 us`), **`3.28×` faster** than `ptq8 flash + simd` (`2084.2 us`), and **`10.15×` faster** than `float` in Flash (`6457.3 us`). Even if run at the full 50 Hz IMU rate (20 ms period), `0.64 ms` uses only `3.2%` of one CPU core.
  3. **Memory Footprint (`41,048` bytes)**: **4× smaller** than `float` (`162,968` bytes), easily fitting in internal SRAM (`~40.1 KB` out of `339,128` bytes free) while leaving nearly `~298 KB` of fast internal SRAM for IMU buffering, Wi-Fi/BLE notifications, and RTOS tasks.
  *(Only if ultra-constrained flash/RAM forced `< 15 KB` weight storage—and accuracy could be recovered with larger QAT training/per-channel scales—would packed `qat2` make sense; on the ESP32-S3-DevKitC-1 N16R8, `ptq8 + sram + simd` is the clear production winner.)*
