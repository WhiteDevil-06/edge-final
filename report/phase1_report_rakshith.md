# EDGE-3 Phase 1 Report Section — Rakshith Raghavendra (Team 1: Paradise)

- **Member**: Rakshith Raghavendra
- **Phase**: Phase 1 — Dataset & Model Development (Tasks 1–5 + Task 6 `.npz` Export Prep)
- **Branch**: `feature/rakshith-phase1`
- **Master Notebook**: [`edge_ai_assignment3_4/doorbell_gesture.ipynb`](file:///c:/Users/raksh/OneDrive/Desktop/edge-final/edge_ai_assignment3_4/doorbell_gesture.ipynb)

---

## 1. Measured Results Summary (Team 1)

- **Dataset**: `600` training windows (`(600, 100, 6)`, `int16`) and `120` held-out test windows (`(120, 100, 6)`, `int16`), 50 Hz, 2 s per window, 6 classes (`idle`, `wave`, `circle`, `shake`, `knock`, `tilt`).
- **Model Architecture**: MLP `600 -> 64 -> 32 -> 6` (**40,742 parameters** = **162,968 bytes** as `float32`).
- **Float32 Baseline (`FLOAT_ACC`)**: **0.875** (`105 / 120` held-out test windows).
- **Calibration (`CAL`, 300 training windows)**:
  - Activation ranges entering each layer (`ACT_MAX`): `[9.08, 24.76, 39.43]`
  - Layer 0 (`64 × 600`): `w_scale = 0.00256`, `in_scale = 0.07149`
  - Layer 1 (`32 × 64`): `w_scale = 0.00368`, `in_scale = 0.19498`
  - Layer 2 (`6 × 32`): `w_scale = 0.00486`, `in_scale = 0.31051`
- **Task 3 Verification Checks**:
  - TODO 1 (`8-bit`): largest error `0.00127776` vs. `scale / 2 = 0.00127777` (PASS)
  - TODO 1 (`2-bit`): unique weight values `[-1, 0, 1]` (PASS)
  - TODO 3 (`8-bit` equivalence gate): Float `0.875`, Int8 PTQ `0.858`, **same prediction on `97.5%` (`117/120`) of held-out windows** (PASS)

### Task 4 & Task 5 Accuracy Table (120 Held-Out Test Windows)

| Weight Precision | PTQ Accuracy | QAT Accuracy | QAT Gain vs. PTQ | Float32 Baseline |
|---|---:|---:|---:|---:|
| **8-bit** | `0.858` | `0.867` | `+0.009` | `0.875` |
| **6-bit** | `0.858` | `0.858` | `+0.000` | `0.875` |
| **4-bit** | `0.875` | `0.883` | `+0.008` | `0.875` |
| **3-bit** | `0.858` | `0.875` | `+0.017` | `0.875` |
| **2-bit** | `0.425` | `0.667` | **`+0.242`** | `0.875` |

### 2-Bit Weight Value Counts (`model_ptq2.npz` vs. `model_qat2.npz`)

| Layer (Total Weights) | `ptq2` (`-1` / `0` / `+1`) | `ptq2` % Zero | `qat2` (`-1` / `0` / `+1`) | `qat2` % Zero |
|---|---|---:|---|---:|
| Layer 0 (`38,400`) | `186` / `37,996` / `218` | `98.95%` | `112` / `38,135` / `153` | `99.31%` |
| Layer 1 (`2,048`) | `73` / `1,811` / `164` | `88.43%` | `59` / `1,842` / `147` | `89.94%` |
| Layer 2 (`192`) | `25` / `159` / `8` | `82.81%` | `21` / `163` / `8` | `84.90%` |

---

## 2. Task 4 Pre-Run Prediction vs. Actual Outcome

### Pre-Run Prediction (Recorded Before Execution)
- **8-bit and 6-bit PTQ**: Expected to match the Float32 baseline almost identically (within ~0–1% accuracy), because 255 levels (`-127..127`) and 63 levels (`-31..31`) preserve weight distributions with very small rounding error (`<= scale/2`).
- **4-bit PTQ**: Expected to remain strong with only a slight accuracy drop (~1–3%), since 15 symmetric levels (`-7..7`) still capture major weight magnitudes and signs.
- **3-bit PTQ**: Noticeable degradation expected as weights collapse onto only 7 levels (`-3..3`), amplifying outlier-driven scale stretching across the whole tensor.
- **2-bit PTQ**: Expected to break severely (large accuracy drop, potentially approaching near-random or losing several classes), because symmetric 2-bit quantisation has `qmax = 1`, collapsing the entire weight matrix onto just **three values** `{-1, 0, +1}` with a single tensor-wide scale determined by the largest outlier `|W|`, zeroing out most small and medium weights (`|W| < 0.5 * max|W|`).

### Comparison with Actual Measurements
The prediction matched the overall cliff accurately—and revealed an even sharper resilience down to 3 bits than expected: PTQ held steady at `0.858–0.875` all the way from 8 bits down to 3 bits (with 4-bit PTQ even matching `0.875`), before suffering a catastrophic collapse at **2 bits** (`0.425`), where nearly 99% of Layer 0 weights rounded to `0`.

---

## 3. Answers to Questions Q1–Q5

### Q1. Gesture descriptions, knock vs. shake, tilt vs. others, and why idle accel is non-zero
- **One-line gesture descriptions (from Team 1's `gestures.png`)**:
  - **`idle`**: Flat accelerometer lines near constant offsets (`az ≈ +0.8 g`, `ax ≈ +0.58 g`, `ay ≈ -0.2 g`) with tiny physiological tremor/noise (`< 5 deg/s` on gyro).
  - **`wave`**: Smooth periodic side-to-side oscillation (~2 Hz, 3 clear cycles) primarily on `ax` (`±0.5 g` swing) and `gz` (`±100 deg/s`).
  - **`circle`**: Slower (~1 Hz), smooth phase-shifted sinusoids (~90° apart) across orthogonal axes (`ax`/`ay` and `gx`/`gy` around `±25 deg/s`).
  - **`shake`**: Fast (~3.5–4 Hz), high-amplitude continuous oscillation spanning most of the window (accel swings up to `~2.2 g`, gyro `±150 deg/s`).
  - **`knock`**: Three discrete, sharp impulsive spikes (~0.8 s, 1.1 s, 1.5 s) with brief damped ringing that quickly returns to a flat resting baseline between knocks.
  - **`tilt`**: Smooth, monotonic S-curve transition where `az` drops from `+0.9 g` to `-0.4 g` while `ax` rises from `-0.4 g` to `+1.0 g`, paired with a single broad unipolar gyro pulse (`gy` peaking near `+120 deg/s`).
- **What tells a `knock` from a `shake`**: `knock` consists of 2–4 brief, discrete impact impulses separated by quiet resting intervals, whereas `shake` is a sustained, continuous high-frequency oscillation with high amplitude throughout the active envelope.
- **What tells a `tilt` from everything else**: `tilt` causes a **permanent DC baseline shift** in the accelerometer channels (reorienting the gravity vector relative to the hand) accompanied by a single unipolar gyro hump; all other gestures oscillate around a fixed baseline and return to their starting orientation.
- **Why the accelerometer is never at zero, even for `idle`**: An accelerometer measures proper acceleration (`a_linear + g`). Even when the hand is completely stationary (`a_linear = 0`), Earth's gravity constantly exerts `1 g` (`9.81 m/s²`), projected across `(ax, ay, az)` according to the hand's resting angle so that $\sqrt{a_x^2 + a_y^2 + a_z^2} \approx 1\text{ g}$.

### Q2. Scale, zero point, why zero point = 0 works here, and where non-zero zero point helps
- **Scale ($s$) and zero point ($z$)**: In uniform affine quantisation, a real value $r$ is mapped to an integer $q$ via $q = \text{clip}(\text{round}(r / s) + z, q_{\min}, q_{\max})$ and approximated back as $r \approx s \cdot (q - z)$. The **scale** $s$ is the step size between adjacent integer levels, and the **zero point** $z$ is the integer value representing real zero ($0.0$).
- **Why zero point = 0 works here**: Trained neural-network weights and mean-centered (`(x - MU) / SD`) input features are roughly symmetric around $0$, so symmetric quantisation ($z = 0$) represents positive and negative values evenly and eliminates cross-term overhead during matrix multiplication ($\sum w_q a_q$ has no $z_w$ or $z_a$ correction terms).
- **Where a non-zero zero point would help (post-ReLU activations)**: After ReLU, every activation is strictly **non-negative** ($a \ge 0$). With symmetric signed `int8` ($z = 0$), all values in $[-127, -1]$ are completely unused—wasting half of the 8-bit dynamic range and leaving only 128 levels ($0..127$). Using an **asymmetric** quantiser with a non-zero zero point (e.g., $z = -128$ mapping $0.0 \mapsto -128$ and $\max(a) \mapsto +127$) would use all 256 levels, halving the activation quantisation step size and doubling resolution after ReLU.

### Q3. Why the bias is `int32`, in units of `in_scale * w_scale`
In each layer, the integer dot product accumulates products of 8-bit inputs and 8-bit weights:
$$\text{acc}_o = b_{q,o} + \sum_{i} W_{q,oi} \, a_{q,i}$$
Since $a_i \approx s_{\text{in}} \cdot a_{q,i}$ and $W_{oi} \approx s_w \cdot W_{q,oi}$, every term in the sum represents real values scaled by $s_{\text{in}} \cdot s_w$:
$$\sum_i W_{oi} a_i \approx (s_{\text{in}} s_w) \sum_i W_{q,oi} a_{q,i}$$
For the bias $b_o$ to be added directly to the integer accumulator before requantisation, $b_o$ must share the **exact same scale** $s_b = s_{\text{in}} s_w$, giving $b_{q,o} = \lfloor b_o / (s_{\text{in}} s_w) + 0.5 \rfloor$. Because $s_{\text{in}} s_w$ is very small (e.g., Layer 0: $0.07149 \times 0.00256 \approx 1.83 \times 10^{-4}$), $b_o / (s_{\text{in}} s_w)$ can easily exceed the `int8` range (`±127`) and even `int16`, and the dot product itself accumulates up to $600 \times 127 \times 127 \approx 9.7 \times 10^6$ in `int32`. Storing `bq` as `int32` avoids both overflow and unnecessary precision loss on the tiny bias vector.

### Q4. Where PTQ broke, and why
- **Where it broke**: PTQ stayed accurate from 8 bits (`0.858`) through 3 bits (`0.858`), then collapsed sharply at **2 bits** to **`0.425`** (losing `45.0` percentage points from Float32).
- **Why**: With symmetric per-tensor 2-bit quantisation, $q_{\max} = 2^{2-1} - 1 = 1$, so `np.unique` confirms only **three discrete integer levels** exist: `[-1, 0, 1]`. Because the single tensor-wide scale is set by the largest outlier ($s = \max|W| / 1 = \max|W|$), every weight with $|W| < 0.5 \max|W|$ rounds straight to **`0`**. In Team 1's `model_ptq2.npz`, this wipes out **98.95% of Layer 0's weights** (`37,996 / 38,400` become `0`) and **88.43% of Layer 1's weights**, destroying the learned decision boundaries.

### Q5. Why QAT recovers most accuracy, and what `x + (q - x).detach()` does
- **Why QAT recovers accuracy (`0.425 -> 0.667`, `+24.2` points at 2 bits)**: Instead of naively rounding weights *after* training, QAT inserts `fake_quant` into the forward pass during fine-tuning. The loss function directly "sees" the severe ternary rounding error (`{-1, 0, +1}`), so backpropagation shrinks extreme outlier weights (pulling the tensor scale down), pushes critical weights over the $\pm 0.5 s$ threshold so they survive as $\pm 1$, and co-adapts the remaining weights and biases to compensate for the massive sparsity.
- **What `x + (q - x).detach()` does**:
  - **Forward pass**: `.detach()` does not change numerical values, so $x + (q - x) = q$. The layer computes using the exact quantised-and-dequantised tensor $q$ on the `bits`-bit grid.
  - **Backward pass**: Because `(q - x).detach()` is detached from the autograd graph, PyTorch treats it as a constant with zero derivative ($\frac{\partial (q - x)_{\text{detached}}}{\partial x} = 0$). Therefore, $\frac{\partial (x + (q - x)_{\text{detached}})}{\partial x} = 1$, bypassing the zero-almost-everywhere derivative of `floor()` and passing gradients straight through to update the underlying float weights (the **Straight-Through Estimator**, STE).

---

## 4. Line-by-Line Explanations of the 5 Required Functions

### 1. `quantise_tensor(W, bits)` (TODO 1)
```python
def quantise_tensor(W, bits):
    qmax = 2 ** (bits - 1) - 1
    maxabs = float(np.abs(W).max())
    scale = maxabs / qmax if maxabs > 0 else 1.0
    Wq = np.clip(np.floor(W / scale + 0.5), -qmax, qmax).astype(np.int8)
    return Wq, float(scale)
```
1. `qmax = 2 ** (bits - 1) - 1`: Computes the largest symmetric signed integer magnitude representable in `bits` bits (e.g., `127` for 8-bit, `1` for 2-bit).
2. `maxabs = float(np.abs(W).max())`: Finds the largest magnitude weight across the whole tensor (per-tensor symmetric range).
3. `scale = maxabs / qmax if maxabs > 0 else 1.0`: Sets the step size mapping `±maxabs` onto `±qmax`, guarding against division by zero on an all-zero tensor.
4. `Wq = np.clip(np.floor(W / scale + 0.5), -qmax, qmax).astype(np.int8)`: Divides by `scale`, applies half-up rounding (`floor(v + 0.5)`, matching `floorf(v + 0.5f)` in `mlp.h`), clips to `[-qmax, qmax]`, and stores in `int8`.
5. `return Wq, float(scale)`: Returns the integer weight tensor and its Python float scale.

### 2. `calibrate(params, Xcal)` (TODO 2a)
```python
def calibrate(params, Xcal):
    act_max = []
    A = Xcal
    for i, (W, b) in enumerate(params):
        act_max.append(float(np.abs(A).max()))
        A = A @ W.T + b
        if i < len(params) - 1:
            A = np.maximum(A, 0)
    return act_max
```
1. Initializes `act_max` and starts `A` with the 300 normalised training windows `Xcal`.
2. Before each layer `i`, records `float(np.abs(A).max())`—the maximum activation magnitude flowing *into* layer `i`.
3. Propagates `A` through the float linear transform `A @ W.T + b` and applies ReLU (`np.maximum(A, 0)`) on all hidden layers (`i < len(params) - 1`).
4. Returns `[max|input|, max(relu(h0)), max(relu(h1))]`.

### 3. `quantise(params, act_max, bits)` (TODO 2b)
```python
def quantise(params, act_max, bits):
    layers = []
    for i, (W, b) in enumerate(params):
        Wq, w_scale = quantise_tensor(W, bits)
        in_scale = float(act_max[i]) / 127.0 if act_max[i] > 0 else 1.0
        bq = np.floor(b / (in_scale * w_scale) + 0.5).astype(np.int32)
        layers.append(dict(Wq=Wq, w_scale=float(w_scale), in_scale=float(in_scale), bq=bq))
    return layers
```
1. Quantises each layer's weight matrix `W` to `bits`-bit symmetric values stored in `int8` via `quantise_tensor`.
2. Computes the 8-bit input activation scale `in_scale = act_max[i] / 127.0` (activations are always 8-bit).
3. Converts the float bias `b` into accumulator units (`in_scale * w_scale`), rounds with `floor(v + 0.5)`, and casts to `int32`.
4. Stores `Wq`, `w_scale`, `in_scale`, and `bq` in the layer dictionary format expected by `int_forward` and `export_model.py`.

### 4. `int_forward(layers, Xq)` (TODO 3)
```python
def int_forward(layers, Xq):
    a = Xq
    for i, L in enumerate(layers):
        acc = a.astype(np.int32) @ L['Wq'].astype(np.int32).T + L['bq'].astype(np.int32)
        if i < len(layers) - 1:
            M = np.float32(float(L['in_scale']) * float(L['w_scale']) / float(layers[i + 1]['in_scale']))
            y = np.floor(acc.astype(np.float32) * M + np.float32(0.5))
            a = np.clip(y, 0, 127).astype(np.int8)
        else:
            out_scale = np.float32(float(L['in_scale']) * float(L['w_scale']))
            return acc.astype(np.float32) * out_scale
```
1. Casts `a` and `Wq` to `np.int32` *before* matrix multiplication (avoiding `int8` overflow) and adds `int32` `bq`, matching `mlp.h` line 118.
2. On hidden layers, computes the `float32` requantisation multiplier `M = in_scale * w_scale / next_in_scale` (identical to `REQUANT[l]` in `export_model.py`), multiplies `acc` in `float32`, rounds with `floor(x + 0.5)`, and clamps to `[0, 127]`—performing ReLU (clamping `< 0` to `0`) and requantisation to `int8` in one step.
3. On the final layer, multiplies `int32` `acc` by `float32` `out_scale = in_scale * w_scale` (identical to `OUT_SCALE` in `mlp.h` line 123) to return readable class scores.

### 5. `fake_quant(x, maxabs, bits)` (TODO 4)
```python
def fake_quant(x, maxabs, bits):
    qmax = 2 ** (bits - 1) - 1
    scale = maxabs / qmax
    if isinstance(scale, torch.Tensor):
        scale = torch.where(scale > 0, scale, torch.ones_like(scale))
    elif scale <= 0:
        scale = 1.0
    q = torch.clamp(torch.floor(x / scale + 0.5), -qmax, qmax) * scale
    return x + (q - x).detach()
```
1. Computes `qmax` and `scale = maxabs / qmax` (handling both Python floats for calibrated activations and 0-D PyTorch tensors for weights, with a zero-scale guard).
2. Projects `x` onto the `bits`-bit symmetric grid (`floor(x / scale + 0.5)`, clamped to `[-qmax, qmax]`) and multiplies back by `scale` to obtain the dequantised float tensor `q`.
3. Returns `x + (q - x).detach()`, delivering `q` in the forward pass and identity gradient `1` in the backward pass (STE).
