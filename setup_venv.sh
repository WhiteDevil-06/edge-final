#!/usr/bin/env bash
set -euo pipefail

echo "=== EDGE-3 Virtual Environment Setup ==="

# 1. Check Python availability & version (3.10 - 3.12)
PYTHON_CMD=""
for candidate in python3.12 python3.11 python3.10 python3 python; do
    if command -v "$candidate" >/dev/null 2>&1; then
        ver=$("$candidate" -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")' 2>/dev/null || true)
        case "$ver" in
            3.10|3.11|3.12)
                PYTHON_CMD="$candidate"
                echo "Found compatible Python $ver (via '$candidate')"
                break
                ;;
            *)
                if [ -n "$ver" ]; then
                    echo "Skipping incompatible Python $ver (requires 3.10 - 3.12)"
                fi
                ;;
        esac
    fi
done

if [ -z "$PYTHON_CMD" ]; then
    echo "ERROR: No compatible Python (3.10 - 3.12) was found."
    echo "Please install Python 3.10, 3.11, or 3.12 and re-run this script."
    exit 1
fi

# 2. Create .venv if absent (do not delete existing .venv automatically)
if [ -d ".venv" ]; then
    echo "Existing .venv detected; reusing it."
else
    echo "Creating .venv..."
    "$PYTHON_CMD" -m venv .venv
fi

VENV_PYTHON=".venv/bin/python"
if [ ! -x "$VENV_PYTHON" ]; then
    echo "ERROR: $VENV_PYTHON not found or not executable."
    exit 1
fi

# 3. Upgrade pip and install requirements
echo "Upgrading pip..."
"$VENV_PYTHON" -m pip install --upgrade pip

echo "Installing requirements.txt..."
"$VENV_PYTHON" -m pip install -r requirements.txt

# 4. Verify imports and versions
echo "Verifying installed packages..."
"$VENV_PYTHON" -c "import numpy, serial, matplotlib, torch, jupyter, ipykernel; print('numpy:', numpy.__version__); print('pyserial:', serial.__version__); print('matplotlib:', matplotlib.__version__); print('torch:', torch.__version__)"

# 5. Register Jupyter kernel
echo "Registering Jupyter kernel 'EDGE-3-Python'..."
"$VENV_PYTHON" -m ipykernel install --user --name EDGE-3-Python --display-name "EDGE-3-Python"

echo ""
echo "Setup complete!"
echo "To activate: source .venv/bin/activate"
echo "Then open edge_ai_assignment3_4/doorbell_gesture.ipynb and select kernel 'EDGE-3-Python'."
