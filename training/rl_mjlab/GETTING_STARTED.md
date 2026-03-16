# 🤖 Unitree RL MjLab — The Complete Beginner's Guide

> **Who is this for?** This guide is written for **mechanical engineers (or anyone!)** who have never written a line of code. Follow this step-by-step, in order, and you will have a simulated Unitree robot walking on your screen — then eventually on a real robot.

---

## Table of Contents

1. [What Is This Project?](#1--what-is-this-project)
2. [Big-Picture Overview: How It All Fits Together](#2--big-picture-overview-how-it-all-fits-together)
3. [Prerequisites — What You Need Before Starting](#3--prerequisites--what-you-need-before-starting)
4. [Installation — Setting Up Your Computer](#4--installation--setting-up-your-computer)
5. [Your First Training Run (5-Minute Quick-Start)](#5--your-first-training-run-5-minute-quick-start)
6. [Watching Your Robot Walk in Simulation](#6--watching-your-robot-walk-in-simulation)
7. [Understanding the Project Folder Structure](#7--understanding-the-project-folder-structure)
8. [What Can You Tinker With?](#8--what-can-you-tinker-with)
9. [Motion Imitation — Teaching the Robot to Dance](#9--motion-imitation--teaching-the-robot-to-dance)
10. [Deploying to a Real Robot](#10--deploying-to-a-real-robot)
11. [Unitree MuJoCo Simulator (unitree_mujoco)](#11--unitree-mujoco-simulator-unitree_mujoco)
12. [Troubleshooting & FAQ](#12--troubleshooting--faq)
13. [Glossary — Jargon Explained](#13--glossary--jargon-explained)

---

## 1. 🌍 What Is This Project?

This project teaches **simulated Unitree robots** (Go2, A2, G1, H1_2, R1) to walk, run, and even dance using **Reinforcement Learning (RL)**.

### Think of it Like This

Imagine you're training a dog:
- The **dog** is the simulated robot.
- The **park** is the physics simulator ([MuJoCo](https://mujoco.org/)).
- The **treats** are "reward signals" — the robot gets a reward when it does something right (e.g., walks forward) and a penalty when it does something wrong (e.g., falls over).
- After thousands of practice rounds, the dog (robot) learns the best way to walk.

Once the robot learns in simulation, you can **export that knowledge** (a "policy") and load it onto a **real physical robot**.

### The Three-Step Workflow

```
┌──────────┐      ┌──────────┐      ┌──────────────┐
│  TRAIN   │ ───► │   PLAY   │ ───► │  SIM-TO-REAL │
│ (learn)  │      │ (verify) │      │  (deploy)    │
└──────────┘      └──────────┘      └──────────────┘
```

| Step | What Happens | Output |
|------|-------------|--------|
| **Train** | Robot practices millions of steps in simulation | A trained "policy" file (`.pt` and `.onnx`) |
| **Play** | You watch the trained robot move in a 3D viewer | Visual confirmation it works |
| **Sim-to-Real** | Load the policy onto the physical robot | The real robot walks! |

---

## 2. 🧩 Big-Picture Overview: How It All Fits Together

```
unitree_rl_mjlab/
│
├── scripts/         ◄── Your main entry points (you run these!)
│   ├── train.py          Train the robot's brain
│   ├── play.py           Watch it walk in simulation
│   ├── list_envs.py      See all available robots/tasks
│   ├── csv_to_npz.py     Convert dance motion files
│   └── visualize_terrain.py   View training terrains in 3D
│
├── src/             ◄── The "recipe book" for each robot
│   ├── tasks/
│   │   ├── velocity/     Settings for "walk forward" tasks
│   │   └── tracking/     Settings for "copy this dance" tasks
│   └── assets/
│       ├── robots/       3D models & joint definitions
│       └── motions/      Dance motion data files
│
├── deploy/          ◄── Code that runs ON the real robot
│   ├── robots/           One folder per robot (g1, go2, etc.)
│   ├── include/          Shared C++ code
│   └── thirdparty/       External libraries (ONNX Runtime, etc.)
│
├── doc/             ◄── Official documentation and GIFs
├── setup.py         ◄── Tells Python what to install
├── README.md        ◄── Original (brief) readme
└── GETTING_STARTED.md  ◄── THIS FILE — your complete guide
```

---

## 3. ✅ Prerequisites — What You Need Before Starting

### Hardware Requirements

| Component | Minimum | Recommended |
|-----------|---------|-------------|
| **OS** | Arch Linux | Arch Linux (rolling release) |
| **GPU** | Any NVIDIA GPU | NVIDIA RTX 3060+ (more VRAM = faster training) |
| **NVIDIA Driver** | 530+ | 550+ |
| **RAM** | 8 GB | 16 GB+ |
| **Disk Space** | 15 GB free | 30 GB+ free |

> **⚠️ Important:** This project requires an **NVIDIA GPU** with CUDA support. AMD GPUs and Intel integrated graphics are **not supported** for training. If you only have a CPU, training will be extremely slow but technically possible.

### How to Check Your GPU

Open a terminal (press `Ctrl + Alt + T`) and type:

```bash
nvidia-smi
```

You should see a table showing your GPU name and driver version. If you get "command not found", you need to install NVIDIA drivers first.

### Installing NVIDIA Drivers (If Needed)

```bash
# Update your system first
sudo pacman -Syu

# Install the recommended driver
sudo pacman -S nvidia nvidia-utils

# Reboot your computer
sudo reboot
```

After reboot, run `nvidia-smi` again to confirm.

---

## 4. 🔧 Installation — Setting Up Your Computer

Follow these steps **exactly**, in order. Copy-paste each command into your terminal.

### Step 1: Install MiniConda (Python Environment Manager)

Think of Conda as a "clean room" for your project — it keeps all the project's software separate from the rest of your computer.

```bash
# Download MiniConda
mkdir -p ~/miniconda3
wget https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh -O ~/miniconda3/miniconda.sh

# Install it (this takes ~1 minute)
bash ~/miniconda3/miniconda.sh -b -u -p ~/miniconda3

# Clean up the installer
rm ~/miniconda3/miniconda.sh

# Activate Conda in your terminal
~/miniconda3/bin/conda init --all
source ~/.bashrc
```

> **How do I know it worked?** Your terminal prompt should now start with `(base)` — like `(base) username@computer:~$`

### Step 2: Create a Project Environment

```bash
# Create a new environment called "unitree_rl_mjlab" with Python 3.11
conda create -n unitree_rl_mjlab python=3.11 -y
```

### Step 3: Activate the Environment

```bash
conda activate unitree_rl_mjlab
```

> **🔁 You must run this command EVERY TIME you open a new terminal window.** Your prompt should now show `(unitree_rl_mjlab)` instead of `(base)`.

### Step 4: Download the Project

```bash
# Navigate to where you want to store the project
cd ~/Documents/Projects

# Download the project using Git
git clone https://github.com/unitreerobotics/unitree_rl_mjlab.git

# Go into the project folder
cd unitree_rl_mjlab
```

### Step 5: Install System Libraries

These are low-level libraries that the deploy code needs:

```bash
sudo pacman -S --needed yaml-cpp boost eigen spdlog fmt
```

### Step 6: Install Python Dependencies

```bash
# This installs the project and all its Python packages
# The -e flag means "editable" — changes you make to the code take effect immediately
pip install -e .
```

This single command installs:
- **mjlab** (the simulation framework)
- **MuJoCo** (the physics engine)
- **PyTorch** (the AI/ML library)
- **rsl_rl** (the reinforcement learning algorithms)
- And all other required packages

> **⏳ This may take 5–15 minutes** depending on your internet speed. Be patient!

### Step 7: Verify Installation

```bash
# Check that everything is installed
python scripts/list_envs.py
```

You should see a table listing all available robots and tasks, including:
- `Unitree-Go2-Flat`
- `Unitree-G1-Flat`
- `Unitree-G1-23Dof-Flat`
- `Unitree-H1_2-Flat`
- `Unitree-A2-Flat`
- `Unitree-R1-Flat`

**✅ If you see this table, your installation is complete!**

---

## 5. 🚀 Your First Training Run (5-Minute Quick-Start)

Let's train the **Unitree G1 humanoid robot** to walk on flat ground. This is the simplest starting point.

### Start Training

```bash
python scripts/train.py Unitree-G1-Flat --env.scene.num-envs=4096
```

**What this command means:**

| Part | Meaning |
|------|---------|
| `python scripts/train.py` | Run the training script |
| `Unitree-G1-Flat` | Train the G1 humanoid on flat terrain |
| `--env.scene.num-envs=4096` | Simulate 4096 robots in parallel (faster learning!) |

> **💡 Tip:** If you get an "out of memory" (OOM) error, reduce the number of environments:
> ```bash
> python scripts/train.py Unitree-G1-Flat --env.scene.num-envs=1024
> ```

### What Happens During Training?

1. The script creates 4096 virtual copies of the G1 robot.
2. All robots start practicing walking simultaneously.
3. Every few hundred iterations, a checkpoint is saved.
4. You'll see a progress log in the terminal showing rewards increasing over time.

### Where Are Results Saved?

Training results are saved to:

```
logs/rsl_rl/g1_velocity/YYYY-MM-DD_HH-MM-SS/
├── model_100.pt        ◄── Checkpoint at iteration 100
├── model_200.pt        ◄── Checkpoint at iteration 200
├── ...
├── policy.onnx         ◄── Exported policy for real robot
├── policy.onnx.data    ◄── Policy weights
└── params/
    ├── env.yaml        ◄── Environment settings used
    └── agent.yaml      ◄── RL algorithm settings used
```

### How Long Does Training Take?

| GPU | ~Time for 5000 iterations |
|-----|--------------------------|
| RTX 3060 | ~2–3 hours |
| RTX 3090 | ~1 hour |
| RTX 4090 | ~30 minutes |
| Multi-GPU | Even faster! |

> **💡 Tip:** You don't need to wait for full training to test! After ~1000 iterations, the robot already shows basic walking behavior.

### Multi-GPU Training (If You Have Multiple GPUs)

```bash
python scripts/train.py Unitree-G1-Flat \
  --gpu-ids 0 1 \
  --env.scene.num-envs=4096
```

---

## 6. 👀 Watching Your Robot Walk in Simulation

After training (or even partway through), you can visualize the result.

### Play Back a Trained Policy

```bash
python scripts/play.py Unitree-G1-Flat \
  --checkpoint_file=logs/rsl_rl/g1_velocity/2026-XX-XX_XX-XX-XX/model_5000.pt
```

> **⚠️ Replace** `2026-XX-XX_XX-XX-XX` with the actual folder name from your `logs/rsl_rl/g1_velocity/` directory.

**To find your checkpoint folder:**

```bash
ls logs/rsl_rl/g1_velocity/
```

This will show something like `2026-03-15_22-30-00`. Use that name in the command.

### Viewer Options

The play script automatically opens a 3D viewer. Two options are available:

| Viewer | When It's Used | How to Open |
|--------|---------------|-------------|
| **Native** (MuJoCo window) | When you have a display (monitor) | Automatically selected |
| **Viser** (web-based) | When running headless (SSH, no monitor) | Opens at `http://localhost:8012` |

To force a specific viewer:

```bash
# Force native MuJoCo viewer
python scripts/play.py Unitree-G1-Flat --viewer=native --checkpoint_file=<path>

# Force web viewer (great for remote machines)
python scripts/play.py Unitree-G1-Flat --viewer=viser --checkpoint_file=<path>
```

### Test Without a Trained Model

You can see the robot in simulation **without training** using dummy agents:

```bash
# Robot stands still (zero actions)
python scripts/play.py Unitree-G1-Flat --agent=zero

# Robot moves randomly (chaotic but fun to watch!)
python scripts/play.py Unitree-G1-Flat --agent=random
```

---

## 7. 📁 Understanding the Project Folder Structure

Here's every important file and folder explained:

### `scripts/` — The Commands You Run

| File | What It Does | When You Use It |
|------|-------------|-----------------|
| `train.py` | Trains a robot to walk or dance | Starting a new training run |
| `play.py` | Plays back a trained policy in 3D | Verifying training results |
| `list_envs.py` | Lists all available robot/task combos | Seeing what's available |
| `csv_to_npz.py` | Converts motion capture CSV files to NPZ format | Preparing dance data |
| `visualize_terrain.py` | Interactive 3D terrain viewer | Exploring training terrains |

### `src/tasks/` — Task Configurations

These define *what* the robot learns and *how* it's rewarded.

#### `src/tasks/velocity/` — Walk/Run Tasks

```
velocity/
├── velocity_env_cfg.py    ◄── Base config for all velocity tasks
├── config/                ◄── Robot-specific overrides
│   ├── g1/
│   │   ├── env_cfgs.py    ◄── G1-specific terrain, sensors, rewards
│   │   └── rl_cfg.py      ◄── G1-specific neural network & PPO settings
│   ├── go2/               ◄── Go2-specific configs
│   ├── a2/                ◄── A2-specific configs
│   ├── h1_2/              ◄── H1_2-specific configs
│   └── r1/                ◄── R1-specific configs
└── mdp/                   ◄── Reward/observation functions
```

#### `src/tasks/tracking/` — Motion Imitation Tasks

```
tracking/
├── tracking_env_cfg.py    ◄── Base config for motion tracking
├── config/
│   └── g1/                ◄── G1-specific tracking config
└── mdp/                   ◄── Tracking reward/observation functions
```

### `src/assets/` — Robot Models & Motion Data

```
assets/
├── robots/                ◄── 3D robot definitions (MJCF/URDF)
│   ├── unitree_g1/            Unitree G1 humanoid
│   ├── unitree_go2/           Unitree Go2 quadruped
│   ├── unitree_a2/            Unitree A2 quadruped
│   ├── unitree_h1_2/          Unitree H1_2 humanoid
│   └── unitree_r1/            Unitree R1 robot
└── motions/               ◄── Dance/motion capture data
    └── g1/                    G1 motion files (.csv, .npz)
```

### `deploy/` — Real Robot Deployment Code (C++)

```
deploy/
├── robots/                ◄── One folder per robot
│   ├── g1/
│   │   ├── main.cpp           Main entry point
│   │   ├── CMakeLists.txt     Build configuration
│   │   ├── config/
│   │   │   ├── config.yaml    FSM state machine & button mappings
│   │   │   └── policy/        Trained policies go here
│   │   │       ├── velocity/
│   │   │       │   └── v0/
│   │   │       │       ├── exported/
│   │   │       │       │   ├── policy.onnx       ◄── The AI brain
│   │   │       │       │   └── policy.onnx.data  ◄── The brain's weights
│   │   │       │       └── params/
│   │   │       │           └── deploy.yaml       ◄── Joint mappings & gains
│   │   │       └── mimic/     ◄── Dance policies
│   │   ├── include/           Robot-specific C++ headers
│   │   └── src/               Robot-specific C++ source
│   ├── go2/                   (same structure)
│   ├── a2/                    (same structure)
│   ├── h1_2/                  (same structure)
│   └── r1/                    (same structure)
├── include/               ◄── Shared C++ code
│   ├── FSM/                   Finite State Machine (button-driven mode switching)
│   ├── param.h                Config loading & command-line parsing
│   ├── unitree_articulation.h Robot joint abstraction
│   └── unitree_joystick_dsl.hpp  Joystick button definitions
└── thirdparty/            ◄── Pre-built external libraries
    ├── onnxruntime-linux-x64-1.22.0/    AI inference engine (x86)
    ├── onnxruntime-linux-aarch64-1.22.0/ AI inference engine (ARM)
    └── cnpy/                            NumPy file reader for C++
```

---

## 8. 🔧 What Can You Tinker With?

This is the fun part! Here's everything you can experiment with, from easiest to most advanced.

---

### 🟢 Easy — No Code Changes Required

#### A. Choose a Different Robot

Just change the task name in the training command:

| Robot | Command |
|-------|---------|
| **Go2** (quadruped dog) | `python scripts/train.py Unitree-Go2-Flat --env.scene.num-envs=4096` |
| **G1** (humanoid) | `python scripts/train.py Unitree-G1-Flat --env.scene.num-envs=4096` |
| **G1-23Dof** (G1 with 23 joints) | `python scripts/train.py Unitree-G1-23Dof-Flat --env.scene.num-envs=4096` |
| **H1_2** (tall humanoid) | `python scripts/train.py Unitree-H1_2-Flat --env.scene.num-envs=4096` |
| **A2** (quadruped) | `python scripts/train.py Unitree-A2-Flat --env.scene.num-envs=4096` |
| **R1** (wheeled) | `python scripts/train.py Unitree-R1-Flat --env.scene.num-envs=4096` |

#### B. Change the Number of Parallel Robots

More robots = faster training, but needs more GPU memory:

```bash
# Very fast training (needs ~8 GB VRAM)
python scripts/train.py Unitree-G1-Flat --env.scene.num-envs=4096

# Medium (needs ~4 GB VRAM)
python scripts/train.py Unitree-G1-Flat --env.scene.num-envs=2048

# Conservative (runs on most GPUs)
python scripts/train.py Unitree-G1-Flat --env.scene.num-envs=512
```

#### C. Resume Training From a Checkpoint

If training was interrupted, or you want to continue:

```bash
python scripts/train.py Unitree-G1-Flat \
  --agent.resume=true \
  --env.scene.num-envs=4096
```

This automatically finds the last checkpoint and continues from there.

#### D. Change the Random Seed

Different seeds produce different training behaviors:

```bash
python scripts/train.py Unitree-G1-Flat --agent.seed=42 --env.scene.num-envs=4096
python scripts/train.py Unitree-G1-Flat --agent.seed=123 --env.scene.num-envs=4096
```

#### E. Visualize Training Terrains

```bash
python scripts/visualize_terrain.py
```

This opens an interactive 3D viewer in your browser where you can:

- Select different terrain types (stairs, slopes, rough ground, etc.)
- Adjust difficulty parameters with sliders
- Place robots on the terrain to see scale

---

### 🟡 Medium — Tweaking Parameters via Command Line

These parameters change *how* the robot learns. You pass them as command-line flags.

#### F. Change Velocity Ranges

Control how fast the robot tries to walk:

```bash
python scripts/train.py Unitree-G1-Flat \
  --env.commands.twist.ranges.lin-vel-x="-0.5,1.5" \
  --env.commands.twist.ranges.lin-vel-y="-0.5,0.5" \
  --env.commands.twist.ranges.ang-vel-z="-1.0,1.0" \
  --env.scene.num-envs=4096
```

| Parameter | What It Controls | Default |
|-----------|-----------------|---------|
| `lin-vel-x` | Forward/backward speed (m/s) | -1.0 to 2.0 |
| `lin-vel-y` | Left/right speed (m/s) | -1.0 to 1.0 |
| `ang-vel-z` | Turning speed (rad/s) | -1.0 to 1.0 |

#### G. Change Training Duration

```bash
# Train for more iterations (better results, takes longer)
python scripts/train.py Unitree-G1-Flat \
  --agent.max-iterations=20000 \
  --env.scene.num-envs=4096

# Train for fewer iterations (quick test)
python scripts/train.py Unitree-G1-Flat \
  --agent.max-iterations=1000 \
  --env.scene.num-envs=4096
```

#### H. Adjust the Learning Rate

The learning rate controls how aggressively the robot updates its strategy:

```bash
# Faster learning (may be less stable)
python scripts/train.py Unitree-G1-Flat \
  --agent.algorithm.learning-rate=0.003 \
  --env.scene.num-envs=4096

# Slower, more stable learning
python scripts/train.py Unitree-G1-Flat \
  --agent.algorithm.learning-rate=0.0003 \
  --env.scene.num-envs=4096
```

#### I. Change Episode Length

How long each practice session lasts before the robot is reset:

```bash
# Longer episodes (robot must sustain walking longer)
python scripts/train.py Unitree-G1-Flat \
  --env.episode-length-s=30.0 \
  --env.scene.num-envs=4096

# Shorter episodes (faster iteration, good for early experiments)
python scripts/train.py Unitree-G1-Flat \
  --env.episode-length-s=10.0 \
  --env.scene.num-envs=4096
```

---

### 🔴 Advanced — Editing Configuration Files

For deeper changes, you'll edit the Python configuration files. **Don't worry — you're just changing numbers, not writing code from scratch!**

#### J. Change Reward Weights

Rewards tell the robot what's important. Open the file:

```
src/tasks/velocity/velocity_env_cfg.py
```

Find the `rewards` section (around line 235). Each reward has a `weight`:

```python
rewards = {
    "track_linear_velocity": RewardTermCfg(
        func=mdp.track_linear_velocity,
        weight=1.0,  # ◄── How important is velocity tracking?
        ...
    ),
    "flat_orientation_l2": RewardTermCfg(
        func=mdp.flat_orientation_l2,
        weight=-5.0,  # ◄── Penalty for tilting (negative = bad)
    ),
    "action_rate_l2": RewardTermCfg(
        func=mdp.action_rate_l2,
        weight=-0.05,  # ◄── Penalty for jerky movements
    ),
    ...
}
```

**What each reward does:**

| Reward | Weight | What It Does |
|--------|--------|-------------|
| `track_linear_velocity` | +1.0 | Reward for walking at the commanded speed |
| `track_angular_velocity` | +1.0 | Reward for turning at the commanded rate |
| `flat_orientation_l2` | -5.0 | Penalty for the body tilting sideways |
| `pose` | +1.0 | Reward for keeping a natural posture |
| `is_terminated` | -200.0 | Huge penalty for falling over |
| `joint_acc_l2` | -2.5e-7 | Penalty for violent joint accelerations |
| `action_rate_l2` | -0.05 | Penalty for rapid action changes (smooth motion) |
| `foot_clearance` | -1.0 | Penalty if feet don't lift high enough |
| `foot_slip` | -0.25 | Penalty for feet sliding on the ground |
| `soft_landing` | -1e-3 | Penalty for stomping feet down hard |

**Experiment ideas:**

- **Make the robot walk smoother:** Increase `action_rate_l2` penalty from `-0.05` to `-0.2`
- **Make the robot lift its feet higher:** Increase `foot_clearance` penalty from `-1.0` to `-3.0` or change `target_height` from `0.10` to `0.15`
- **Make the robot more stable:** Increase `flat_orientation_l2` from `-5.0` to `-10.0`

#### K. Change the Neural Network Architecture

Open:

```
src/tasks/velocity/config/g1/rl_cfg.py
```

```python
actor=RslRlModelCfg(
    hidden_dims=(512, 256, 128),  # ◄── Size: [big, medium, small]
    activation="elu",              # ◄── Activation function
    ...
),
```

- `hidden_dims=(512, 256, 128)` means the neural network has 3 layers with 512, 256, and 128 neurons.
- **Bigger networks** learn more complex behaviors but train slower.
- **Smaller networks** (e.g., `(256, 128, 64)`) train faster but may not learn as well.

#### L. Add Domain Randomization

Domain randomization makes the simulated training more robust by randomly varying physical properties. This is already configured in the velocity task. Look for the `events` section in `velocity_env_cfg.py`:

```python
events = {
    "push_robot": EventTermCfg(          # Random pushes during training
        ...
        params={"velocity_range": {
            "x": (-0.5, 0.5),            # ◄── Push force range
            "y": (-0.5, 0.5),
        }},
    ),
    "foot_friction": EventTermCfg(        # Random foot friction
        ...
        params={"ranges": (0.3, 1.2)},   # ◄── Friction coefficient range
    ),
    "encoder_bias": EventTermCfg(         # Simulates sensor noise
        ...
        params={"bias_range": (-0.015, 0.015)},
    ),
}
```

**Experiment ideas:**

- **Harder pushes** (more robust robot): Change push range to `(-1.0, 1.0)`
- **Slippery floors**: Change friction range to `(0.1, 0.5)`
- **Noisier sensors**: Change encoder bias to `(-0.05, 0.05)`

---

## 9. 💃 Motion Imitation — Teaching the Robot to Dance

This feature lets you give the robot a **motion capture recording** and train it to copy those movements.

### Step 1: Prepare the Motion File

Motion files start as CSV files with columns for body position, orientation, and joint angles.

Convert a CSV file to the required NPZ format:

```bash
python scripts/csv_to_npz.py \
  --input-file src/assets/motions/g1/dance1_subject2.csv \
  --output-name dance1_subject2.npz \
  --input-fps 30 \
  --output-fps 50
```

| Parameter | Meaning |
|-----------|---------|
| `--input-file` | Path to your CSV motion file |
| `--output-name` | What to name the output file |
| `--input-fps` | Frame rate of the original recording |
| `--output-fps` | Frame rate for simulation (50 is standard) |

The converted NPZ file will be saved to: `src/assets/motions/g1/<output-name>`

### Step 2: Train Motion Tracking

```bash
python scripts/train.py Unitree-G1-Tracking \
  --motion_file=src/assets/motions/g1/dance1_subject2.npz \
  --env.scene.num-envs=4096
```

### Step 3: Play Back the Result

```bash
python scripts/play.py Unitree-G1-Tracking \
  --motion_file=src/assets/motions/g1/dance1_subject2.npz \
  --checkpoint_file=logs/rsl_rl/g1_tracking/YYYY-MM-DD_HH-MM-SS/model_XXXX.pt
```

---

## 10. 🔌 Deploying to a Real Robot

> **⚠️ WARNING:** Real robot deployment requires physical access to a Unitree robot, proper training, and safety precautions. **Always have an emergency stop ready.** Have someone experienced present for your first deployment.

### Prerequisites for Real Deployment

Install these communication libraries on your laptop:

1. **CycloneDDS:** [github.com/eclipse-cyclonedds/cyclonedds](https://github.com/eclipse-cyclonedds/cyclonedds.git)
2. **Unitree SDK2:** [github.com/unitreerobotics/unitree_sdk2](https://github.com/unitreerobotics/unitree_sdk2.git)

### Step-by-Step Deployment (Example: G1)

#### 1. Copy Your Trained Policy

After training completes, copy the exported policy files:

```bash
# Copy your trained policy to the deploy folder
cp logs/rsl_rl/g1_velocity/YYYY-MM-DD_HH-MM-SS/policy.onnx \
   deploy/robots/g1/config/policy/velocity/v0/exported/

cp logs/rsl_rl/g1_velocity/YYYY-MM-DD_HH-MM-SS/policy.onnx.data \
   deploy/robots/g1/config/policy/velocity/v0/exported/
```

#### 2. Compile the Deploy Code

```bash
cd deploy/robots/g1
mkdir -p build && cd build
cmake .. && make
```

#### 3. Power On the Robot

1. Turn on the robot. Wait for it to enter **zero-torque mode** (motors are loose).
2. While in zero-torque mode, press **L2 + R2** on the controller to enter **debug mode** (motors have some damping).

#### 4. Connect Your Computer

Connect your laptop to the robot via **Ethernet cable** and set your network:

- **IP Address:** `192.168.123.222`
- **Netmask:** `255.255.255.0`

Find your Ethernet interface name:

```bash
ifconfig
```

Look for something like `enp5s0` or `eth0`.

#### 5. Run the Controller

```bash
cd deploy/robots/g1/build
./g1_ctrl --network=enp5s0
```

Replace `enp5s0` with your actual Ethernet interface name.

#### 6. Control the Robot

The controller uses a **Finite State Machine (FSM)** driven by the joystick:

```
                    ┌──────────┐
                    │ PASSIVE  │  (safe mode — no motors active)
                    └────┬─────┘
                         │ L2 + Up
                         ▼
                    ┌──────────┐
                    │ FIXSTAND │  (robot stands up slowly)
                    └────┬─────┘
                         │ RT + A
                         ▼
                    ┌──────────┐
                    │ VELOCITY │  (RL policy active — joystick control!)
                    └────┬─────┘
                         │ RB + A
                         ▼
                    ┌──────────┐
                    │  DANCE   │  (dance/mimic mode)
                    └──────────┘
```

| Button Combo | Action |
|-------------|--------|
| **L2 + Up** | Passive → FixStand (stand up) |
| **RT + A** | FixStand → Velocity (start walking) |
| **RB + A** | Velocity → Dance mode |
| **LT + B** | Any state → Passive (emergency safe mode!) |

> **🚨 EMERGENCY STOP:** Press **LT + B** at any time to return to passive mode!

---

## 11. 🎮 Unitree MuJoCo Simulator (`unitree_mujoco`)

The `unitree_mujoco` project is a **standalone companion simulator** built on top of `unitree_sdk2` and MuJoCo. While `unitree_rl_mjlab` uses MuJoCo *internally* for RL training, `unitree_mujoco` gives you a **full interactive simulator** where you can test controllers written with `unitree_sdk2`, `unitree_sdk2_python`, or `unitree_ros2` — the same interfaces you'd use on the real robot. This means you can develop your control code once and seamlessly switch between simulation and physical hardware.

### How `unitree_mujoco` Differs from `unitree_rl_mjlab`

| | `unitree_rl_mjlab` | `unitree_mujoco` |
|---|---|---|
| **Purpose** | Train RL policies (walking, dancing) | Test any controller in simulation |
| **Interface** | Python training scripts | `unitree_sdk2` / `unitree_sdk2_python` / `unitree_ros2` |
| **Implementations** | Python only | C++ (`simulate/`) and Python (`simulate_python/`) |
| **Focus** | RL training → export → deploy | Write controller → simulate → deploy |

### Directory Structure

```
unitree_mujoco/
├── simulate/              ◄── C++ simulator (recommended, faster)
│   ├── CMakeLists.txt         Build configuration
│   ├── config.yaml            Simulator settings
│   └── src/                   Source code
│       ├── main.cc                Main entry point
│       ├── unitree_sdk2_bridge.h  Bridges DDS messages to MuJoCo
│       ├── param.h                Config loader
│       └── physics_joystick.h     Gamepad input handling
│
├── simulate_python/       ◄── Python simulator (easier setup)
│   ├── unitree_mujoco.py      Main simulator script
│   ├── unitree_sdk2py_bridge.py  Python DDS bridge
│   ├── config.py              Simulator settings
│   └── test/
│       ├── test_unitree_sdk2.py   Test motor control
│       └── gamepad_test.py        Test gamepad input
│
├── unitree_robots/        ◄── MJCF robot models
│   ├── go2/                   Go2 quadruped
│   ├── g1/                    G1 humanoid
│   ├── h1/                    H1 humanoid
│   ├── h1_2/                  H1_2 humanoid
│   ├── b2/                    B2 quadruped
│   ├── b2w/                   B2-W wheeled
│   └── go2w/                  Go2-W wheeled
│
├── terrain_tool/          ◄── Terrain generation utility
│   ├── terrain_generator.py   Main terrain script
│   ├── scene.xml              Base scene template
│   └── readme.md              Terrain tool docs
│
├── example/               ◄── Sim-to-real example programs
│   ├── cpp/                   C++ example (unitree_sdk2)
│   ├── python/                Python example (unitree_sdk2_python)
│   └── ros2/                  ROS2 example (unitree_ros2)
│
├── readme.md              ◄── Official readme
└── doc/                   ◄── Diagrams and images
```

### Supported Message Types

The simulator currently supports **low-level development** (direct motor control). The supported DDS messages are:

| Message | Description |
|---------|-------------|
| `LowCmd` | Motor control commands (torque, position, velocity) |
| `LowState` | Motor state feedback (position, velocity, torque) |
| `SportModeState` | Robot position and velocity data |
| `IMUState` | Torso IMU state at `rt/secondary_imu` topic (G1 only) |

> **💡 Note:** Motor numbering matches the real hardware. See the [Unitree documentation](https://support.unitree.com/home/zh/developer) for details.

> **💡 Note:** On the real robot, `SportModeState` is not readable after the built-in motion control service is turned off. The simulator retains this message so you can use position/velocity info for debugging.

### DDS IDL Types by Robot

| Robots | IDL Type |
|--------|----------|
| Go2, B2, H1, B2w, Go2w | `unitree_go` |
| G1, H1-2 | `unitree_hg` |

> **⚠️ Important:** When writing your test programs, make sure you use the correct IDL type for your robot!

---

### Installing the C++ Simulator (`simulate/`)

#### 1. Install System Dependencies

```bash
sudo pacman -S --needed yaml-cpp spdlog boost glfw-x11
```

#### 2. Install `unitree_sdk2`

It is recommended to install `unitree_sdk2` in `/opt/unitree_robotics`:

```bash
git clone https://github.com/unitreerobotics/unitree_sdk2.git
cd unitree_sdk2/
mkdir build && cd build
cmake .. -DCMAKE_INSTALL_PREFIX=/opt/unitree_robotics
sudo make install
```

For more details: [github.com/unitreerobotics/unitree_sdk2](https://github.com/unitreerobotics/unitree_sdk2)

#### 3. Install MuJoCo

Download a MuJoCo [release](https://github.com/google-deepmind/mujoco/releases) and extract it to `~/.mujoco`:

```bash
# After extracting MuJoCo to ~/.mujoco/mujoco-3.3.6
cd unitree_mujoco/simulate/
ln -s ~/.mujoco/mujoco-3.3.6 mujoco
```

#### 4. Compile

```bash
cd unitree_mujoco/simulate
mkdir build && cd build
cmake ..
make -j4
```

#### 5. Test It

**Terminal 1** — Start the simulator:

```bash
./unitree_mujoco -r go2 -s scene_terrain.xml
```

You should see the MuJoCo GUI with the Go2 robot loaded.

**Terminal 2** — Run the test:

```bash
./test
```

This outputs the robot's pose and position, and each motor outputs 1 Nm of torque.

> **⚠️ Note:** The default test sends `unitree_go` messages. To test the G1 robot, modify the program to use `unitree_hg` messages.

---

### Installing the Python Simulator (`simulate_python/`)

#### 1. Install `unitree_sdk2_python`

```bash
sudo pacman -S --needed python-pip
git clone https://github.com/unitreerobotics/unitree_sdk2_python.git
cd unitree_sdk2_python
pip3 install -e .
```

If you get the error `Could not locate cyclonedds`, refer to [unitree_sdk2_python docs](https://github.com/unitreerobotics/unitree_sdk2_python).

#### 2. Install MuJoCo for Python

```bash
pip3 install mujoco
```

#### 3. Install Gamepad Support

```bash
pip3 install pygame
```

#### 4. Test It

**Terminal 1** — Start the simulator:

```bash
cd simulate_python
python3 ./unitree_mujoco.py
```

You should see the MuJoCo GUI with the Go2 robot loaded.

**Terminal 2** — Run the test:

```bash
python3 ./test/test_unitree_sdk2.py
```

Same behavior as the C++ test — motor output and pose information are printed.

---

### Simulator Configuration

#### C++ Config (`simulate/config.yaml`)

```yaml
robot: "go2"                   # Robot to load: "go2", "b2", "b2w", "h1", "g1", etc.
robot_scene: "scene.xml"       # Scene file (in unitree_robots/<robot>/)
domain_id: 1                   # DDS domain (use 1 for sim, 0 for real robot)

use_joystick: 1                # 1 = use gamepad as wireless controller
joystick_type: "xbox"          # "xbox" or "switch" layout
joystick_device: "/dev/input/js0"
joystick_bits: 16              # Some controllers only have 8-bit accuracy

interface: "lo"                # Network interface ("lo" for simulation)
print_scene_information: 1     # 1 = print link/joint/sensor info on startup
enable_elastic_band: 0         # 1 = enable virtual elastic band (for humanoids)
```

#### Python Config (`simulate_python/config.py`)

```python
ROBOT = "go2"                  # Robot to load
ROBOT_SCENE = "../unitree_robots/" + ROBOT + "/scene.xml"
DOMAIN_ID = 1                  # DDS domain (1 for sim, 0 for real)
INTERFACE = "lo"               # Network interface
PRINT_SCENE_INFORMATION = True

USE_JOYSTICK = 1               # 1 = use gamepad
JOYSTICK_TYPE = "xbox"         # "xbox" or "switch"
JOYSTICK_DEVICE = 0            # Joystick number

ENABLE_ELASTIC_BAND = False    # Virtual band for humanoid init
SIMULATE_DT = 0.003            # Simulation timestep (seconds)
VIEWER_DT = 0.02               # Viewer refresh rate (0.02 = 50 fps)
```

| Setting | What It Does | Typical Value |
|---------|-------------|---------------|
| `robot` | Which robot model to load | `"go2"`, `"g1"`, `"h1"`, etc. |
| `domain_id` | DDS domain — must match between simulator and controller | `1` for sim, `0` for real |
| `interface` | Network interface for DDS | `"lo"` (loopback) for sim |
| `enable_elastic_band` | Virtual strap for humanoid startup | `0` / `False` for quadrupeds |

---

### Joystick / Gamepad Setup

The simulator uses an Xbox or Switch gamepad to emulate the Unitree wireless controller. Button and joystick data is published on the `rt/wireless_controller` topic.

- Set `use_joystick` / `USE_JOYSTICK` to `0` if you don't have a gamepad.
- If your gamepad isn't Xbox or Switch layout, you can remap buttons in the source code. Use `jstest` to find your button/axis IDs.

### Elastic Band for Humanoid Robots

Humanoid robots (H1, G1) shouldn't start standing on the ground — they need to be lowered gradually. The **virtual elastic band** simulates lifting and lowering:

1. Set `enable_elastic_band` / `ENABLE_ELASTIC_BAND` to `1` / `True`.
2. After the robot loads, press **`9`** to activate/release the band.
3. Press **`7`** to lower the robot.
4. Press **`8`** to lift the robot.

---

### Terrain Generation Tool (`terrain_tool/`)

The terrain tool lets you **generate custom terrain** (stairs, rough ground, height maps) for simulation.

#### Setup

```bash
pip3 install noise opencv-python numpy
```

#### Quick Start

1. Open `terrain_tool/terrain_generator.py` and set your robot:

   ```python
   ROBOT = "go2"
   INPUT_SCENE_PATH = "./scene.xml"
   OUTPUT_SCENE_PATH = "../unitree_robots/" + ROBOT + "/scene_terrain.xml"
   ```

2. Run the generator:

   ```bash
   cd terrain_tool
   python3 ./terrain_generator.py
   ```

3. Update your simulator config to use the new scene:

   ```yaml
   # In simulate/config.yaml:
   robot_scene: "scene_terrain.xml"
   ```

   Or in Python:

   ```python
   # In simulate_python/config.py:
   ROBOT_SCENE = "../unitree_robots/" + ROBOT + "/scene_terrain.xml"
   ```

4. Restart the simulator to see your terrain!

#### Available Terrain Functions

| Function | Description | Key Parameters |
|----------|-------------|----------------|
| `AddBox` | Add a single cube | `position`, `euler`, `size` |
| `AddGeometry` | Add any geometry (sphere, cylinder, capsule, etc.) | `position`, `size`, `geo_type` |
| `AddStairs` | Add a staircase | `init_pos`, `yaw`, `width`, `height`, `stair_nums` |
| `AddSuspendStairs` | Add floating stairs with gaps | Same as stairs + `gap` |
| `AddRoughGround` | Randomly arranged cubes (rough terrain) | `nums`, `box_size`, `separation`, `*_rand` |
| `AddPerlinHeighField` | Perlin noise-based procedural terrain | `size`, `height_scale`, `smoothness` |
| `AddHeighFieldFromImage` | Generate terrain from an image | `input_image_path`, `height_scale` |

---

### Sim-to-Real Examples (`example/`)

The `example/` folder shows how to make a Go2 robot **stand up and then lie down** using three different interfaces. The key sim-to-real pattern is simple — just change the **DDS domain ID** and **network interface**:

| Mode | Domain ID | Interface |
|------|----------|----------|
| **Simulation** | `1` | `"lo"` (loopback) |
| **Real Robot** | `0` | Your Ethernet adapter (e.g., `enp3s0`) |

#### C++ Example (`unitree_sdk2`)

```bash
# Compile
cd example/cpp
mkdir build && cd build
cmake .. && make -j4

# Run in simulation (start the simulator first!)
./stand_go2

# Run on real robot
./stand_go2 enp3s0    # Replace with your network interface
```

The sim-to-real switch in code:

```cpp
if (argc < 2) {
    // No network card specified → simulation mode
    ChannelFactory::Instance()->Init(1, "lo");
} else {
    // Network card specified → real robot mode
    ChannelFactory::Instance()->Init(0, argv[1]);
}
```

#### Python Example (`unitree_sdk2_python`)

```bash
# Run in simulation
python3 example/python/stand_go2.py

# Run on real robot
python3 example/python/stand_go2.py enp3s0
```

#### ROS2 Example (`unitree_ros2`)

First, ensure [unitree_ros2](https://github.com/unitreerobotics/unitree_ros2) is configured.

```bash
# Compile
source ~/unitree_ros2/setup.sh
cd example/ros2
colcon build

# Run in simulation
source ~/unitree_ros2/setup_local.sh
export ROS_DOMAIN_ID=1
./install/stand_go2/bin/stand_go2

# Run on real robot
source ~/unitree_ros2/setup.sh
export ROS_DOMAIN_ID=0
./install/stand_go2/bin/stand_go2
```

---

## 12. ❓ Troubleshooting & FAQ

### Training Issues

**Q: I get "CUDA out of memory" error**
**A:** Reduce the number of environments:
```bash
python scripts/train.py Unitree-G1-Flat --env.scene.num-envs=1024
```

**Q: Training rewards aren't increasing**
**A:** Try these:
1. Let it run longer — some tasks need 3000+ iterations
2. Reduce learning rate: `--agent.algorithm.learning-rate=0.0005`
3. Check your reward weights aren't conflicting

**Q: "ModuleNotFoundError: No module named 'mjlab'"**
**A:** Make sure your conda environment is active:
```bash
conda activate unitree_rl_mjlab
pip install -e .
```

**Q: How do I monitor training progress?**
**A:** Watch the terminal output. Key metrics:
- **mean reward:** Should generally increase over time
- **mean episode length:** Should increase (robot stays alive longer)

### Play/Visualization Issues

**Q: No window opens when I run play.py**
**A:** You might be running over SSH. Use the web viewer:
```bash
python scripts/play.py Unitree-G1-Flat --viewer=viser --checkpoint_file=<path>
```
Then open `http://localhost:8012` in your browser.

**Q: The robot just falls over in play mode**
**A:** Your checkpoint might be from too early in training. Use a later checkpoint:
```bash
ls logs/rsl_rl/g1_velocity/*/   # List all checkpoints
# Use the highest-numbered model_XXXX.pt
```

### Deployment Issues

**Q: "Unmatched robot type" error during deployment**
**A:** Make sure you're using the correct deploy folder for your robot model. The G1 controller only works with the G1 robot.

**Q: Can't connect to the robot**
**A:** Check:
1. Ethernet cable is firmly connected
2. Your IP is set to `192.168.123.222`
3. Run `ping 192.168.123.1` to test connectivity

---

## 13. 📖 Glossary — Jargon Explained

| Term | Plain English |
|------|--------------|
| **Reinforcement Learning (RL)** | A method where an AI learns by trial-and-error, getting rewards for good actions |
| **Policy** | The robot's "brain" — a neural network that decides what to do based on what it sees |
| **MuJoCo** | The physics simulator that creates the virtual world for the robot |
| **PPO (Proximal Policy Optimization)** | The specific RL algorithm used — it's stable and widely used |
| **Checkpoint** | A saved snapshot of the policy during training (like a save game) |
| **Episode** | One practice session — from start until the robot falls or time runs out |
| **Iteration** | One training update cycle across all parallel environments |
| **ONNX** | A universal format for AI models — lets the trained policy run on different hardware |
| **Sim-to-Real** | Transferring a policy from simulation to the physical robot |
| **Domain Randomization** | Randomly varying simulation conditions (friction, pushes, noise) so the policy is robust |
| **FSM (Finite State Machine)** | A system where the robot switches between modes (passive, stand, walk) based on button presses |
| **Observation** | What the robot "sees" — sensor readings like joint positions, angular velocity, gravity direction |
| **Action** | What the robot "does" — target joint positions that are sent to the motors |
| **Reward** | A numerical score given to the robot after each action — positive for good, negative for bad |
| **Termination** | A condition that ends the episode early (e.g., falling over) |
| **Curriculum** | Gradually increasing difficulty during training (e.g., rougher terrain over time) |
| **Decimation** | Running the policy every N physics steps (e.g., decimation=4 means the policy runs at 50 Hz in a 200 Hz simulation) |
| **num_envs** | Number of robots simulated in parallel — more = faster training |
| **VRAM** | Video RAM on your GPU — determines how many parallel environments you can run |
| **Conda** | A tool for managing separate Python "environments" (so projects don't interfere with each other) |
| **MiniConda** | A lightweight version of Conda |
| **pip** | Python's package installer — downloads and installs Python libraries |
| **Git** | Version control software — used to download the project code |
| **DDS (Data Distribution Service)** | A messaging protocol used by Unitree's SDK to communicate between your controller and the robot (or simulator) |
| **Domain ID** | A DDS setting that isolates communication — simulation uses `1`, real robot uses `0` |
| **MJCF** | MuJoCo's XML format for defining robot models and simulation scenes |
| **Loopback (`lo`)** | A virtual network interface on your computer — used so the simulator talks to itself locally |
| **Elastic Band** | A virtual strap in the simulator for lowering humanoid robots safely to the ground |

---

## 🎉 You Made It!

You now know how to:

- ✅ Install and set up the project
- ✅ Train a robot to walk in simulation
- ✅ Visualize the results
- ✅ Tweak rewards, network sizes, and training parameters
- ✅ Teach a robot to dance
- ✅ Deploy to a real robot
- ✅ Use the `unitree_mujoco` standalone simulator for controller testing
- ✅ Generate custom terrains for your simulations
- ✅ Seamlessly switch between simulation and real hardware

**Happy training! 🤖🏃‍♂️**

---

*For questions or issues, check the [mjlab documentation](https://mujocolab.github.io/mjlab/index.html) or the [Unitree RL MjLab GitHub page](https://github.com/unitreerobotics/unitree_rl_mjlab).*
