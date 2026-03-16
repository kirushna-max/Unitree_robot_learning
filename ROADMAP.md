# 🗺️ ROADMAP — Where Do I Start?

> Use this page to find the right starting point based on **your goal** and **experience level**.

---

## 🎯 Choose Your Goal

### "I want to see a robot walk in simulation — NOW"
→ Jump to **[Chapter 1: Your First Simulation](docs/CURRICULUM.md#chapter-1)** then run:
```bash
cd unitree_rl_mjlab
python scripts/play.py Unitree-G1-Flat --agent=random
```

---

### "I want to *train* a robot to walk"
→ Follow **[Chapters 3–5](docs/CURRICULUM.md#chapter-3)** of the curriculum.
→ Work in: `unitree_rl_mjlab/`
```bash
cd unitree_rl_mjlab
python scripts/train.py Unitree-G1-Flat --env.scene.num-envs=2048
```

---

### "I want to understand the robot's body (URDF/MJCF)"
→ Read **[Chapter 2: Robot Anatomy](docs/CURRICULUM.md#chapter-2)**
→ Explore: `unitree_rl_mjlab/src/assets/robots/` and `unitree_mujoco/unitree_robots/`

---

### "I want to make the robot do a specific motion (dance, jump, etc.)"
→ Follow **[Chapter 7: Motion Imitation](docs/CURRICULUM.md#chapter-7)**
→ Work in: `unitree_rl_mjlab/` with the Tracking task.

---

### "I want to run the trained policy on a REAL robot"
→ Follow **[Chapters 8–9](docs/CURRICULUM.md#chapter-8)** — Sim-to-Real & Deployment
→ Work in: `unitree_rl_mjlab/deploy/` and `unitree_sdk2/`

---

### "I want to use ROS with my robot"
→ Follow **[Chapter 10: ROS Integration](docs/CURRICULUM.md#chapter-10)**
→ Work in: `unitree_ros/` or `unitree_ros2/`

---

## 📊 Skill-Level Matrix

| Level | Focus Area | Sub-Project | Time Estimate |
|---|---|---|---|
| 🟢 **Complete Beginner** | Chapters 0–2: Concepts + First Simulation | `unitree_mujoco` | ~1 week |
| 🟡 **Some Python** | Chapters 3–5: Training + Reward Tuning | `unitree_rl_mjlab` | ~2–4 weeks |
| 🟠 **Comfortable Coder** | Chapters 6–7: Custom Tasks + Motion Imitation | `unitree_rl_mjlab` | ~2–4 weeks |
| 🔴 **C++ Experience** | Chapters 8–9: Sim-to-Real + Hardware Deploy | `unitree_sdk2`, `deploy/` | ~1–2 weeks |
| 🟣 **ROS Background** | Chapter 10: ROS Integration | `unitree_ros`, `unitree_ros2` | ~1 week |

---

## 🗓️ Suggested 8-Week Learning Plan

```
Week 1:  Ch 0–1  → Concepts + First simulation (unitree_mujoco)
Week 2:  Ch 2    → Deep-dive: URDF/MJCF anatomy, edit robot files
Week 3:  Ch 3–4  → First training run, understand observations/actions
Week 4:  Ch 5    → Reward engineering experiments
Week 5:  Ch 6    → Domain randomization + robustness testing
Week 6:  Ch 7    → Motion imitation (teach robot a dance)
Week 7:  Ch 8–9  → Sim-to-Real transfer + (optional) real robot deploy
Week 8:  Ch 10   → ROS integration + define your own project goal
```

---

## 🔗 Quick Links

| Resource | Link |
|---|---|
| 📖 Full Curriculum | [docs/CURRICULUM.md](docs/CURRICULUM.md) |
| ⚡ Cheat Sheet | [docs/cheatsheet.md](docs/cheatsheet.md) |
| 🏠 Main README | [README.md](README.md) |
| 🚀 RL Training Guide | [unitree_rl_mjlab/GETTING_STARTED.md](unitree_rl_mjlab/GETTING_STARTED.md) |
