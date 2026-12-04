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
