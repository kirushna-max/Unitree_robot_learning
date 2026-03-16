# ⚡ Unitree Robotics — Quick Reference Cheat Sheet

## 🚀 Training Commands

```bash
cd unitree_rl_mjlab
conda activate unitree_rl

# List all available tasks
python scripts/list_envs.py

# Train (replace robot/terrain as needed)
python scripts/train.py Unitree-G1-Flat --env.scene.num-envs=2048
python scripts/train.py Unitree-Go2-Flat --env.scene.num-envs=4096
python scripts/train.py Unitree-H1_2-Flat --env.scene.num-envs=2048

# Resume interrupted training
python scripts/train.py Unitree-G1-Flat --agent.resume=true

# Multi-GPU
python scripts/train.py Unitree-G1-Flat --gpu-ids 0 1
```

## 👀 Playback Commands

```bash
# Watch a trained policy
python scripts/play.py Unitree-G1-Flat \
  --checkpoint_file=logs/rsl_rl/g1_velocity/<TIMESTAMP>/model_5000.pt

# No training needed — test with dummy agents
python scripts/play.py Unitree-G1-Flat --agent=zero    # stands still
python scripts/play.py Unitree-G1-Flat --agent=random  # moves randomly

# Web-based viewer (remote/SSH)
python scripts/play.py Unitree-G1-Flat --viewer=viser --checkpoint_file=<path>
```

## 🎮 Key Training Flags

| Flag | Example | What It Does |
|---|---|---|
| `--env.scene.num-envs` | `=2048` | Parallel robots (more = faster) |
| `--agent.max-iterations` | `=10000` | How long to train |
| `--agent.seed` | `=42` | Reproducibility seed |
| `--agent.resume` | `=true` | Continue from last checkpoint |
| `--gpu-ids` | `0 1` | Which GPUs to use |
| `--video` | `=true` | Record training videos |
| `--env.episode-length-s` | `=20.0` | Episode length (seconds) |

## 💃 Motion Imitation

```bash
# Step 1: Convert CSV to NPZ
python scripts/csv_to_npz.py \
  --input-file src/assets/motions/g1/dance1.csv \
  --output-name dance1.npz \
  --input-fps 30 --output-fps 50

# Step 2: Train
python scripts/train.py Unitree-G1-Tracking \
  --motion_file=src/assets/motions/g1/dance1.npz \
  --env.scene.num-envs=4096

# Step 3: Play
python scripts/play.py Unitree-G1-Tracking \
  --motion_file=src/assets/motions/g1/dance1.npz \
  --checkpoint_file=logs/rsl_rl/g1_tracking/<TIMESTAMP>/model_5000.pt
```

## 🔌 Real Robot Deployment (G1)

```bash
# 1. Copy policy
cp logs/rsl_rl/g1_velocity/<TIMESTAMP>/policy.onnx \
   deploy/robots/g1/config/policy/velocity/v0/exported/
cp logs/rsl_rl/g1_velocity/<TIMESTAMP>/policy.onnx.data \
   deploy/robots/g1/config/policy/velocity/v0/exported/

# 2. Build
cd deploy/robots/g1 && mkdir -p build && cd build
cmake .. -DCMAKE_BUILD_TYPE=Release && make -j$(nproc)

# 3. Run (set your ethernet interface)
sudo ./g1_ctrl --network=enp5s0
```

**Robot Network:** Your IP = `192.168.123.222`, Robot IP = `192.168.123.161`

**Joystick:** `L2+A` = Stand Up | `Start` = Walk | `L2+B` = Kill motors

## 🌐 Simulator (unitree_mujoco)

```bash
cd unitree_mujoco/simulate_python
python3 unitree_mujoco.py           # default robot

cd ../example/python
python3 low_level_example.py go2    # control example
```

## 📁 Key Files

| File | Purpose |
|---|---|
| `unitree_rl_mjlab/scripts/train.py` | Launch training |
| `unitree_rl_mjlab/scripts/play.py` | Visualize policy |
| `unitree_rl_mjlab/src/tasks/velocity/velocity_env_cfg.py` | Rewards, observations, events |
| `unitree_rl_mjlab/src/tasks/velocity/config/g1/rl_cfg.py` | Network arch, PPO params |
| `unitree_rl_mjlab/deploy/robots/g1/config/policy/velocity/v0/params/deploy.yaml` | Real robot config |
| `unitree_mujoco/unitree_robots/g1/g1.xml` | Robot MJCF model |

## 🛠️ Troubleshooting

| Error | Fix |
|---|---|
| `CUDA out of memory` | Lower `--env.scene.num-envs` |
| Robot falls in < 50 steps | Check `is_terminated` reward weight |
| Build fails (cmake) | `sudo pacman -S yaml-cpp boost eigen spdlog fmt` |
| Can't ping robot | Check laptop IP = `192.168.123.222` |
| Oscillating on real robot | Raise `action_rate_l2` penalty, retrain |

## 📖 More Help

- **Full Curriculum:** [docs/CURRICULUM.md](CURRICULUM.md)
- **Detailed Setup:** [unitree_rl_mjlab/GETTING_STARTED.md](../unitree_rl_mjlab/GETTING_STARTED.md)
- **MuJoCo Docs:** https://mujoco.readthedocs.io
