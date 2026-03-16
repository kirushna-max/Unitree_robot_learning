# 🤖 Unitree Robotics — Unified Learning Monorepo

> **You are here:** The top-level hub for everything Unitree — simulation, RL training, motion imitation, hardware deployment, and ROS integration, all in one place.
>
> 📖 **New to robotics?** Start with the **[Complete Curriculum →](docs/CURRICULUM.md)**

---

## 🗺️ Repository Map

```
unitree/                              ← YOU ARE HERE
│
├── 📖 docs/                          ← Learning materials (start here!)
│   ├── CURRICULUM.md                 ← 10-chapter beginner-to-expert guide
│   └── cheatsheet.md                 ← Quick-reference command card
│
├── 🚀 training/                      ← EVERYTHING for training & locomotion
│   ├── robots/                       ← All robot MJCF models (go2, g1, h1, ...)
│   ├── simulation/                   ← MuJoCo simulator
│   │   ├── python/                   ← Python simulator (unitree_mujoco.py)
│   │   ├── cpp/                      ← C++ simulator
│   │   └── terrain_tool/             ← Terrain generation
│   ├── rl_mjlab/                     ← RL training in MuJoCo (primary)
│   │   ├── scripts/train.py          ← Train a walking policy
│   │   ├── scripts/play.py           ← Visualize trained policies
│   │   └── src/                      ← Tasks, assets, configs
│   ├── rl_lab/                       ← RL training in Isaac Lab (GPU)
│   │   ├── scripts/                  ← RSL-RL & mimic scripts
│   │   └── source/                   ← Python package source
│   ├── sdk/                          ← Robot communication SDKs
│   │   ├── cpp/                      ← C++ SDK (unitree_sdk2)
│   │   └── python/                   ← Python SDK (unitree_sdk2_python)
│   ├── deploy/                       ← Real-robot deployment code
│   │   ├── mjlab/                    ← Deploy from MuJoCo training
│   │   └── lab/                      ← Deploy from Isaac Lab training
│   └── examples/                     ← Control examples
│       ├── python/                   ← Python control examples
│       └── cpp/                      ← C++ control examples
│
└── 🤖 ros2/                          ← ROS 2 Humble workspace
    ├── robots/                       ← URDF robot descriptions (22 robots)
    ├── example/                      ← ROS 2 example nodes
    ├── cyclonedds_ws/                ← DDS message definitions
    ├── setup.sh                      ← ROS 2 environment setup
    └── README.md
```

---

## 🎓 Learning Path

```
BEGINNER ──────────────────────────────────────────────────→ ADVANCED

 [Chapter 0]      [Chapter 1-2]     [Chapter 3-6]    [Chapter 7-10]
 What is a        Your First        RL Training &     Sim-to-Real &
 Robot / URDF?    Simulation        Reward Tuning     ROS + Hardware
     │                │                  │                 │
     ▼                ▼                  ▼                 ▼
 Read the        training/          training/          training/sdk +
 Curriculum      simulation/        rl_mjlab/          deploy/ + ros2/
                  python/            train.py
```

📖 **Read the [CURRICULUM](docs/CURRICULUM.md) from Chapter 0** — it guides you through all of this step by step.

---

## ⚡ Quick Start (3 Commands)

```bash
# 1. Set up the Python environment (run once)
bash setup.sh

# 2. Train the G1 humanoid to walk
conda activate unitree_rl
cd training/rl_mjlab
python scripts/train.py Unitree-G1-Flat --env.scene.num-envs=2048

# 3. Watch it walk
python scripts/play.py Unitree-G1-Flat \
  --checkpoint_file=logs/rsl_rl/g1_velocity/<LATEST_FOLDER>/model_5000.pt
```

---

## 🏃 Run the MuJoCo Simulator

```bash
conda activate unitree_rl
cd training/simulation/python
python unitree_mujoco.py
```

In a new terminal, run an example:
```bash
cd training/examples/python
python stand_go2.py
```

---

## 📦 Component Overview

| Component | Location | Language | Purpose |
|---|---|---|---|
| **MuJoCo Sim** | `training/simulation/` | C++ / Python | Visualize & test robots |
| **RL Training (MuJoCo)** | `training/rl_mjlab/` | Python | Train locomotion policies |
| **RL Training (Isaac)** | `training/rl_lab/` | Python | Train with Isaac Lab (multi-GPU) |
| **C++ SDK** | `training/sdk/cpp/` | C++ | Low-level real-robot comm |
| **Python SDK** | `training/sdk/python/` | Python | Python real-robot comm |
| **Deploy** | `training/deploy/` | C++ | Run policies on real robot |
| **Robot Models** | `training/robots/` | MJCF/XML | MuJoCo robot descriptions |
| **ROS 2** | `ros2/` | C++ / Python | ROS 2 Humble integration |

---

## 📝 Documentation Index

| Document | Description |
|---|---|
| **[docs/CURRICULUM.md](docs/CURRICULUM.md)** | 📖 Complete 10-chapter beginner curriculum |
| **[docs/cheatsheet.md](docs/cheatsheet.md)** | ⚡ One-page command reference |
| **[training/rl_mjlab/GETTING_STARTED.md](training/rl_mjlab/GETTING_STARTED.md)** | Detailed RL training setup guide |
| **[ros2/README.md](ros2/README.md)** | ROS 2 setup & usage guide |

---

## 🛠️ System Requirements

| Component | Minimum | Recommended |
|---|---|---|
| **OS** | Ubuntu 20.04 / Arch Linux | Arch Linux (rolling) |
| **GPU** | Any NVIDIA GPU | RTX 3060+ (8 GB VRAM) |
| **NVIDIA Driver** | 530+ | 550+ |
| **RAM** | 8 GB | 16 GB+ |
| **Python** | 3.10 | 3.11 |
| **CUDA** | 11.8 | 12.x |

---

*Built with ❤️ by the Unitree community. Happy hacking!*
# Unitree_robot_learning
# Unitree_robot_learning
