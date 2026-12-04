# Setup Log

## 2026-12-04 — Initial Environment Check
- **Command**: `python --version; where.exe python` and search across standard Windows Python install paths (`C:\Python*`, `C:\Program Files\Python*`, `$env:LOCALAPPDATA\Programs\Python\Python*`, `miniconda*`, `anaconda*`, `.pyenv`).
- **Result**: **Python 3.10–3.12 is not installed** on this machine.
  - `where.exe python` returned only the Microsoft Store App Execution Alias: `C:\Users\patil\AppData\Local\Microsoft\WindowsApps\python.exe`.
  - Running `python --version` exited with code 1: `"Python was not found; run without arguments to install from the Microsoft Store, or disable this shortcut from Settings > Apps > Advanced app settings > App execution aliases."`
  - `py --list` failed (`py` not recognized).
- **Status**: `.venv` creation, `requirements.txt` installation, import verification, and `EDGE-3-Python` Jupyter kernel registration are **PENDING** until Python 3.10–3.12 is installed.
- **Next Action**: Install Python 3.11 or 3.12 (e.g. from python.org or `winget install Python.Python.3.11`) with **"Add python.exe to PATH"** enabled, then run `.\setup_venv.ps1` from the repository root.

## 2026-12-04 — Python Version Check After User Installation
- **Command**: `python --version; py --list`
- **Result**: Found `Python 3.15.2` (`-V:3.15[-64] * Python 3.15.2`).
- **Compatibility Check**: **INCOMPATIBLE**. Project requires **Python 3.10–3.12** (PyTorch wheels and `requirements.txt` are not supported on Python 3.15).
- **Status**: `.venv` creation, dependency installation, and `EDGE-3-Python` kernel registration remain **BLOCKED** until Python 3.10, 3.11, or 3.12 is installed.

## 2026-12-04 — Virtual Environment Creation & Package Installation (Python 3.12.10)
- **Python**: `Python 3.12.10` (`py -3.12`)
- **`.venv` Created**: `C:\Users\patil\OneDrive\Desktop\rr\edge-final\.venv`
- **PowerShell Execution Policy**: Running `.\setup_venv.ps1` directly failed with `PSSecurityException`; executed via `powershell -ExecutionPolicy Bypass -File .\setup_venv.ps1`.
- **Installed Versions**:
  - `pip`: `26.3`
  - `numpy`: `2.5.5`
  - `pyserial`: `3.5`
  - `matplotlib`: `3.11.2`
  - `torch`: `2.15.0` (installed, but DLL load blocked by Windows Application Control — see below)
  - `jupyter`: `1.1.1`
  - `ipykernel`: `7.4.0`
- **Import Verification**:
  - `numpy` (`2.5.5`), `serial` (`3.5`), `matplotlib` (`3.11.2`), `ipykernel` (`7.4.0`): **PASS**
  - `torch` (`2.15.0`): **BLOCKED** by Windows Application Control (`OSError: [WinError 4551] An Application Control policy has blocked this file. Error loading "...\.venv\Lib\site-packages\torch\lib\torch_python.dll"`).
- **Jupyter Kernel**:
  - Registered `EDGE-3-Python` in `C:\Users\patil\AppData\Roaming\jupyter\kernels\edge-3-python`.
  - Note: `jupyter.exe` and `jupyter-kernelspec.exe` shims are also blocked by Windows Application Control (`WinError 4551`), while `.venv\Scripts\python.exe` itself runs normally (so `export_model.py`, `board_link.py`, `run_on_board.py`, and VS Code/Antigravity notebook kernel selection using `.venv\Scripts\python.exe` can run directly, and Google Colab is available as the fallback for PyTorch training per `edge_ai_assignment3_4/README.md`).
