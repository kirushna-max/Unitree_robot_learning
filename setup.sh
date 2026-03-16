#!/usr/bin/env bash
# =============================================================================
# setup.sh — One-shot environment setup for Unitree RL Monorepo
# =============================================================================
# Usage: bash setup.sh
# This script:
#   1. Creates the 'unitree_rl' conda environment (Python 3.11)
#   2. Installs system libraries (pacman — Arch Linux)
#   3. Clones & installs unitree_sdk2_python (Python SDK)
#   4. Installs unitree_rl_mjlab and simulation dependencies
# =============================================================================

set -euo pipefail

CONDA_ENV_NAME="unitree_rl"
PYTHON_VERSION="3.11"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo ""
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║          🤖 Unitree RL Monorepo — Setup Script              ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# ── Step 1: Check conda ─────────────────────────────────────────────────────
echo "[1/7] Checking for conda..."
if ! command -v conda &>/dev/null; then
    echo "❌ conda not found. Please install MiniConda first:"
    echo "   https://docs.conda.io/en/latest/miniconda.html"
    exit 1
fi
echo "    ✅ conda found: $(conda --version)"

# ── Step 2: Create conda environment ────────────────────────────────────────
echo ""
echo "[2/7] Creating conda environment '${CONDA_ENV_NAME}' (Python ${PYTHON_VERSION})..."
if conda env list | grep -q "^${CONDA_ENV_NAME} "; then
    echo "    ⚠️  Environment '${CONDA_ENV_NAME}' already exists — skipping creation."
    echo "    To recreate: conda env remove -n ${CONDA_ENV_NAME}"
else
    conda create -n "${CONDA_ENV_NAME}" python="${PYTHON_VERSION}" -y
    echo "    ✅ Environment created."
fi

# ── Step 3: Install system packages (Arch Linux) ────────────────────────────
echo ""
echo "[3/7] Installing system libraries (requires sudo)..."
if command -v pacman &>/dev/null; then
    sudo pacman -S --needed --noconfirm yaml-cpp boost eigen spdlog fmt
    echo "    ✅ System libraries installed."
else
    echo "    ⚠️  pacman not found (not Arch Linux). Install these manually:"
    echo "        yaml-cpp, boost, eigen, spdlog, fmt"
fi

# ── Step 4: Activate env ────────────────────────────────────────────────────
echo ""
echo "[4/7] Activating conda environment..."
# shellcheck disable=SC1091
source "$(conda info --base)/etc/profile.d/conda.sh"
conda activate "${CONDA_ENV_NAME}"
echo "    ✅ Environment activated: $(python --version)"

# ── Step 5: Clone & install unitree_sdk2_python ─────────────────────────────
echo ""
echo "[5/7] Installing unitree_sdk2_python (Python SDK)..."
SDK_PYTHON_DIR="${ROOT_DIR}/training/sdk/python"
if [ -d "${SDK_PYTHON_DIR}" ] && [ -f "${SDK_PYTHON_DIR}/setup.py" ]; then
    echo "    SDK already cloned. Installing..."
else
    echo "    Cloning unitree_sdk2_python from GitHub..."
    rm -rf "${SDK_PYTHON_DIR}"
    git clone https://github.com/unitreerobotics/unitree_sdk2_python.git "${SDK_PYTHON_DIR}"
fi
cd "${SDK_PYTHON_DIR}"
pip install -e .
echo "    ✅ unitree_sdk2py installed."

# ── Step 6: Install RL training packages ────────────────────────────────────
echo ""
echo "[6/7] Installing Python packages..."
echo "    (This may take 5–15 minutes — installing MuJoCo, PyTorch, etc.)"
echo ""

# MuJoCo simulation dependencies
pip install mujoco pygame numpy

# RL training package (unitree_rl_mjlab)
cd "${ROOT_DIR}/training/rl_mjlab"
pip install -e .

echo "    ✅ Python packages installed."

# ── Step 7: Verify ──────────────────────────────────────────────────────────
echo ""
echo "[7/7] Verifying installation..."

# Test unitree_sdk2py
python -c "from unitree_sdk2py.core.channel import ChannelFactoryInitialize; print('    ✅ unitree_sdk2py: OK')" || echo "    ❌ unitree_sdk2py: FAILED (see above)"

# Test mujoco
python -c "import mujoco; print('    ✅ mujoco: OK')" || echo "    ❌ mujoco: FAILED"

# List RL environments
python "${ROOT_DIR}/training/rl_mjlab/scripts/list_envs.py" 2>/dev/null || echo "    ⚠️  rl_mjlab environments could not be listed (mjlab may need additional setup)"

echo ""
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  ✅ Setup complete!                                          ║"
echo "║                                                              ║"
echo "║  To activate your environment:                               ║"
echo "║      conda activate ${CONDA_ENV_NAME}                               ║"
echo "║                                                              ║"
echo "║  Project structure:                                          ║"
echo "║      training/   ← RL training, simulation, SDK, deploy      ║"
echo "║      ros2/       ← ROS 2 workspace                           ║"
echo "║                                                              ║"
echo "║  To start training:                                          ║"
echo "║      cd training/rl_mjlab                                    ║"
echo "║      python scripts/train.py Unitree-G1-Flat \\               ║"
echo "║        --env.scene.num-envs=2048                             ║"
echo "║                                                              ║"
echo "║  To run MuJoCo simulation:                                   ║"
echo "║      cd training/simulation/python                           ║"
echo "║      python unitree_mujoco.py                                ║"
echo "║                                                              ║"
echo "║  📖 Read the curriculum: docs/CURRICULUM.md                  ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""
