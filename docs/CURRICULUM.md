# 🤖 Unitree Robotics — Complete Beginner Curriculum

> **Who is this for?** Anyone new to robotics who wants to go from zero to a walking robot — in simulation first, then on real hardware. No robotics background required. Some basic Python helps but is not mandatory for the early chapters.

**Reading time:** ~8–12 hours total across all chapters.
**Hands-on time:** ~8 weeks (see the [ROADMAP](../ROADMAP.md) for the week-by-week plan).

---

## Table of Contents

| # | Chapter | Key Skills |
|---|---|---|
| 0 | [The Big Picture](#chapter-0-the-big-picture) | What is a robot? RL? Sim-to-real? |
| 1 | [Your First Simulation](#chapter-1-your-first-simulation) | Run MuJoCo simulator, see a robot |
| 2 | [Robot Anatomy — URDF & MJCF](#chapter-2-robot-anatomy--urdf--mjcf) | Links, joints, inertia, meshes |
| 3 | [Training Your First Policy](#chapter-3-training-your-first-policy) | PPO, train.py, log outputs |
| 4 | [Observations & Actions](#chapter-4-observations--actions) | State space, action space, PD control |
| 5 | [Reward Engineering](#chapter-5-reward-engineering) | Reward functions, shaping, penalties |
| 6 | [Domain Randomization](#chapter-6-domain-randomization) | Friction, mass noise, push disturbances |
| 7 | [Motion Imitation](#chapter-7-motion-imitation) | CSV→NPZ, tracking tasks, dataset prep |
| 8 | [Sim-to-Real Transfer](#chapter-8-sim-to-real-transfer) | Reality gap, ONNX export, validation |
| 9 | [Real Robot Deployment](#chapter-9-real-robot-deployment) | C++ SDK, CMake, FSM controller |
| 10 | [ROS Integration & Next Steps](#chapter-10-ros-integration--next-steps) | ROS2, Gazebo, custom controllers |

---

## Chapter 0: The Big Picture

### What Even Is a "Robot"?

A robot is a physical machine that **senses** its environment, **decides** what to do, and **acts** on the world through motors. For a legged robot like the Unitree G1:

- **Sensors:** IMU (tilt/acceleration), joint encoders (how bent each leg is), cameras (optional)
- **Brain:** A neural network (the *policy*) that reads sensor data and outputs joint torques
- **Actuators:** Servo motors at each joint, one per degree of freedom (DOF)

### The Three Pillars

```
┌─────────────────────────────────────────────────────────────┐
│                                                             │
│   PHYSICS          LEARNING           CONTROL               │
│   SIMULATION   +   ALGORITHM    +     POLICY                │
│                                                             │
│   MuJoCo           PPO (RL)           Neural Net            │
│   (the world)      (the teacher)      (the brain)           │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

### What is Reinforcement Learning (RL)?

RL is like training a dog with treats, but with millions of virtual dogs:

1. The robot **tries** something (random at first).
2. The environment gives it a **reward** (+1 for walking forward, -10 for falling).
3. After millions of tries, the robot learns the *policy* — the strategy that maximizes rewards.

The algorithm doing this is called **PPO** (Proximal Policy Optimization). You don't need to understand the math — you need to understand that **more reward = better behavior**.

### What is Sim-to-Real?

Training on a real robot is dangerous and slow. Instead:

1. Train in **simulation** (fast, safe, free — millions of steps per hour)
2. Export the trained neural network as an `.onnx` file
3. Load it onto the **real robot** — if training was realistic enough, it works!

The challenge: the simulation is never *perfectly* identical to reality (the **"reality gap"**). Chapter 6 covers how to close this gap.

### The Full Workflow

```
[You write configs]
       │
       ▼
[train.py: 4096 virtual robots practice for hours]
       │
       ▼
[policy.pt/.onnx: the trained brain is saved]
       │
       ▼
[play.py: visualize in 3D to confirm it works]
       │
       ▼
[deploy: copy policy.onnx to real robot, run C++ controller]
       │
       ▼
[Real robot walks! 🎉]
```

### Key Vocabulary

| Term | Plain English |
|---|---|
| **Policy** | The trained AI brain (a neural network) |
| **Observation / State** | What the robot can sense right now |
| **Action** | The joint positions the policy commands |
| **Reward** | A score that tells the algorithm if that action was good |
| **Episode** | One simulation run from start to fall/reset |
| **Iteration** | One round of "try, observe reward, improve policy" |
| **URDF** | XML description of the robot's body (Unified Robot Description Format) |
| **MJCF** | MuJoCo's version of URDF (MuJoCo XML format) |
| **DOF** | Degree of Freedom — one axis of motion at one joint |

---

## Chapter 1: Your First Simulation

### What is MuJoCo?

MuJoCo (**Mu**lti-**Jo**int dynamics with **Co**ntact) is a physics simulator. It calculates gravity, collisions, friction, and joint forces in real-time. It's the "world" your robot lives in during training.

**Location:** `training/simulation/` — a C++ and Python wrapper around MuJoCo specifically for Unitree robots.

### Install MuJoCo (It's Free!)

```bash
pip install mujoco
```

That's it — MuJoCo is free since Google acquired it in 2021.

### Run Your First Simulation (Python)

```bash
cd training/simulation/python

# Start the simulator with the Go2 robot
python3 unitree_mujoco.py
```

You'll see a 3D window open with the Unitree Go2 dog sitting on the ground. You can:
- **Left-click + drag:** Rotate the camera
- **Right-click + drag:** Pan
- **Scroll wheel:** Zoom

### Run a Control Example

```bash
cd training/examples/python

# Example: send joint commands to the robot
python3 low_level_example.py go2
```

This sends sinusoidal joint commands so the robot wiggles. Don't worry about the code yet — just confirm your environment works.

### What's Inside `training/`?

```
training/
├── simulation/
│   ├── python/        ← Python simulator (start here)
│   ├── cpp/           ← C++ simulator (advanced users)
│   └── terrain_tool/  ← Generate custom terrains
├── robots/            ← All robot MJCF model files
│   ├── go2/           ← Go2 quadruped MJCF model
│   ├── g1/            ← G1 humanoid MJCF model
│   ├── h1/            ← H1 humanoid
│   └── ...
├── rl_mjlab/          ← RL training scripts
├── sdk/               ← C++ and Python SDKs
├── deploy/            ← Real-robot deployment
└── examples/          ← Python & C++ control examples
```

### Exercise 1.1 — Switch Robots

Open `training/simulation/python/config.py` and change the robot name:

```python
# Find this line and try different robot names:
robot = "go2"      # Try: "g1", "h1", "h1_2", "b2"
```

### Exercise 1.2 — Read the State

Modify `example/python/low_level_example.py` to print the robot's joint positions every second:

```python
import time
# After creating the robot object, add:
while True:
    state = robot.get_state()
    print("Joint positions:", state.motor_state.q)
    time.sleep(1.0)
```

---

## Chapter 2: Robot Anatomy — URDF & MJCF

### What is a URDF?

A **URDF** (Unified Robot Description Format) is an XML file that answers: *"What does this robot look like and how does it move?"*

Think of it as a blueprint with three things:
1. **Links** — rigid body parts (thigh, shin, foot)
2. **Joints** — connections between links that allow motion
3. **Inertia** — how heavy each part is and where its center of mass is

### URDF vs MJCF

| Format | Used By | Notes |
|---|---|---|
| `.urdf` | ROS, Isaac Lab | More universal |
| `.xml` (MJCF) | MuJoCo | More expressive for contacts/tendons |

The Unitree RL training uses MJCF. You'll find robot models in:
- `training/rl_mjlab/src/assets/robots/unitree_g1/`
- `training/robots/g1/`

### Anatomy of an MJCF File

Open `training/robots/g1/g1.xml` and find these key sections:

```xml
<mujoco model="g1">

  <!-- 1. ASSETS: meshes and textures for rendering -->
  <asset>
    <mesh name="pelvis" file="meshes/pelvis.stl"/>
    <mesh name="left_hip_yaw_link" file="meshes/left_hip_yaw_link.stl"/>
  </asset>

  <!-- 2. WORLDBODY: the robot's physical structure -->
  <worldbody>
    <body name="pelvis" pos="0 0 0.787">

      <!-- JOINT: 6 DOF free joint (pelvis can go anywhere) -->
      <freejoint name="root_joint"/>

      <!-- INERTIA: mass and moment of inertia for this link -->
      <inertial mass="4.409" pos="0.0 0.0 0.0" .../>

      <!-- GEOM: visual + collision shape -->
      <geom type="mesh" mesh="pelvis"/>

      <!-- CHILD BODY: left hip -->
      <body name="left_hip_yaw_link">
        <!-- JOINT: rotates around Z axis -->
        <joint name="left_hip_yaw_joint" type="hinge" axis="0 0 1"
               range="-0.43 0.43"/>
        <inertial mass="0.581" .../>
        <geom type="mesh" mesh="left_hip_yaw_link"/>
      </body>

    </body>
  </worldbody>

  <!-- 3. ACTUATORS: motors for each joint -->
  <actuator>
    <motor name="left_hip_yaw" joint="left_hip_yaw_joint" gear="1"/>
  </actuator>

</mujoco>
```

### Understanding Joints

The G1 humanoid has **23 joints** (23 DOF). Here's the leg structure:

```
Pelvis (root)
  └── Hip Yaw Joint      (rotate leg inward/outward)
        └── Hip Roll Joint   (swing leg side to side)
              └── Hip Pitch Joint  (swing leg forward/back)
                    └── Knee Pitch Joint   (bend knee)
                          └── Ankle Pitch Joint   (point foot)
                                └── Ankle Roll Joint    (tilt foot)
```

Each joint is controlled by a **motor actuator**. The RL policy outputs **target positions** for each motor, and a **PD controller** converts those to actual torques.

### Key Concept: PD Control

The policy doesn't directly control torque. It outputs a *desired joint angle*, and the PD controller computes:

```
torque = Kp × (desired_angle - current_angle) - Kd × joint_velocity
```

- **Kp** (stiffness) — how hard the motor pushes towards the target
- **Kd** (damping) — how much it resists fast movement (prevents oscillations)

These gains are configured in the task config files. You'll tune them in Chapter 5.

### Exercise 2.1 — Count the DOFs

Open any robot MJCF file and count the `<joint>` tags (excluding `<freejoint>`). Compare:
- Go2: how many joints?
- G1: how many joints?
- H1_2: how many joints?

_(Answer: Go2=12, G1=23, H1_2=19)_

### Exercise 2.2 — Add a Visible Marker

In the G1 MJCF file, inside the `<worldbody>`, add:

```xml
<site name="pelvis_center" pos="0 0 0" size="0.05"
      rgba="1 0 0 1" type="sphere"/>
```

Run the simulator and you'll see a red sphere at the robot's center. This is how you debug contact points and reference frames.

### Exercise 2.3 — Change the Robot's Mass

Find `<inertial mass="4.409"` for the pelvis link. Change it to `8.0`. Rerun training — does it learn to walk with the heavier body?

---

## Chapter 3: Training Your First Policy

### The Big Picture of Training

```
scripts/train.py
       │
       ├─► Creates N=4096 parallel environments (MuJoCo instances)
       │
       ├─► Each env runs the robot with the current policy
       │
       ├─► Collects (state, action, reward) for every step
       │
       ├─► PPO algorithm updates the neural network
       │
       └─► Saves a checkpoint every 200 iterations
```

### Your First Training Command

```bash
cd training/rl_mjlab
conda activate unitree_rl

python scripts/train.py Unitree-G1-Flat --env.scene.num-envs=2048
```

**What each part means:**

| Argument | Meaning |
|---|---|
| `Unitree-G1-Flat` | Task: G1 humanoid on flat terrain |
| `--env.scene.num-envs=2048` | Run 2048 robots in parallel |

### Reading the Training Output

You'll see something like:

```
Iteration:  200 | Mean reward: 3.42  | Mean ep len: 187 | FPS: 28000
Iteration:  400 | Mean reward: 8.17  | Mean ep len: 412 | FPS: 27500
Iteration:  600 | Mean reward: 12.8  | Mean ep len: 893 | FPS: 27200
```

| Column | What It Means |
|---|---|
| **Mean reward** | Average reward per step — should increase over time |
| **Mean ep len** | How long robots survive before falling — should increase |
| **FPS** | Steps per second — higher is faster training |

A well-trained G1 policy reaches reward ~15–20 and episode length ~1000 after ~3000 iterations.

### Where Results Are Saved

```
logs/rsl_rl/g1_velocity/
└── 2026-03-16_00-45-00/        ← timestamp of your run
    ├── model_200.pt             ← checkpoint every 200 iters
    ├── model_400.pt
    ├── ...
    ├── model_5000.pt            ← final checkpoint
    ├── policy.onnx              ← exported for real robot!
    ├── policy.onnx.data
    └── params/
        ├── env.yaml             ← full env config used
        └── agent.yaml           ← full RL config used
```

### Watch the Robot Walk

```bash
python scripts/play.py Unitree-G1-Flat \
  --checkpoint_file=logs/rsl_rl/g1_velocity/2026-03-16_00-45-00/model_5000.pt
```

### Available Tasks

```bash
python scripts/list_envs.py
```

| Task Name | Robot | Terrain |
|---|---|---|
| `Unitree-G1-Flat` | G1 humanoid | Flat ground |
| `Unitree-G1-Rough` | G1 humanoid | Rough terrain |
| `Unitree-Go2-Flat` | Go2 quadruped | Flat ground |
| `Unitree-Go2-Rough` | Go2 quadruped | Rough terrain |
| `Unitree-H1_2-Flat` | H1_2 humanoid | Flat ground |
| `Unitree-A2-Flat` | A2 quadruped | Flat ground |
| `Unitree-G1-Tracking` | G1 humanoid | Motion imitation |

### Key Training Flags

```bash
# Resume interrupted training automatically
python scripts/train.py Unitree-G1-Flat --agent.resume=true

# Change max training iterations
python scripts/train.py Unitree-G1-Flat --agent.max-iterations=10000

# Use multiple GPUs
python scripts/train.py Unitree-G1-Flat --gpu-ids 0 1

# Record training videos (one every 2000 steps)
python scripts/train.py Unitree-G1-Flat --video=true
```

### The Neural Network Architecture

The default policy is a **Multi-Layer Perceptron (MLP)**:

```
Observation vector (48 values)
         │
    [Linear 512]  → ELU activation
         │
    [Linear 256]  → ELU activation
         │
    [Linear 128]  → ELU activation
         │
    Action vector (23 values, one per joint)
```

Configured in `src/tasks/velocity/config/g1/rl_cfg.py`:

```python
actor=RslRlModelCfg(
    hidden_dims=(512, 256, 128),
    activation="elu",
)
```

### Exercise 3.1 — Train a Different Robot

```bash
python scripts/train.py Unitree-Go2-Flat --env.scene.num-envs=4096
```

Compare how quickly the quadruped learns vs. the humanoid. Why is the quadruped more stable?

### Exercise 3.2 — Early Checkpoint Inspection

After 500 iterations, open a new terminal and run `play.py` on the checkpoint. Describe what the robot is doing — it probably isn't walking well yet. Run again at 1000, 2000, 5000 iterations. Document how the behavior evolves.

---

## Chapter 4: Observations & Actions

### What Does the Robot "See"?

The **observation vector** is the list of numbers fed into the neural network at every timestep. It's the robot's complete sensory input.

For the G1 velocity task, the 48-dimensional observation is (roughly):

| Index | Signal | Source |
|---|---|---|
| 0–2 | Base linear velocity (x, y, z) | IMU |
| 3–5 | Base angular velocity (roll, pitch, yaw rate) | IMU |
| 6–8 | Gravity direction projected on body frame | IMU |
| 9–11 | Commanded velocity (lin x, lin y, ang z) | User input |
| 12–34 | Joint positions (23 joints) | Encoders |
| 35–57 | Joint velocities (23 joints) | Encoders |
| 58–80 | Previous action (23 values) | Internal |

Defined in `src/tasks/velocity/velocity_env_cfg.py` in the `observations` dict.

### What Does the Robot "Output"?

The **action vector** is what comes out of the neural network: 23 numbers, one per joint.

These are **position targets** (in radians), not torques directly. A PD controller converts them:

```
torque[i] = Kp × (action[i] + default_pose[i] - current_pos[i])
           - Kd × current_vel[i]
```

The `+ default_pose[i]` means actions are **offsets** from a neutral standing pose.

### Action Scaling

Actions are clipped and scaled before being sent to the PD controller:

```python
# In velocity_env_cfg.py
action_scale: float = 0.25  # action is multiplied by this
```

So an action of `1.0` moves the joint by `0.25 radians` from the default. This prevents violent movements.

### PD Gains

Configured per-robot. For the G1:

```python
# In src/assets/robots/unitree_g1/ config
joint_stiffness = {
    "hip_yaw": 100.0,   # Kp
    "hip_roll": 100.0,
    "hip_pitch": 100.0,
    "knee": 150.0,
    "ankle": 40.0,
}
joint_damping = {
    "hip_yaw": 2.0,     # Kd
    "hip_roll": 2.0,
    ...
}
```

**Higher Kp** → stiffer, more responsive (but can oscillate)
**Higher Kd** → more damped, smoother (but slower response)

### Adding a New Observation

To add foot contact sensors to the observation:

1. Find `observations` in `velocity_env_cfg.py`
2. Add a new term:

```python
"foot_contact": ObsTerm(
    func=mdp.foot_contact_forces,
    params={"sensor_cfg": SceneEntityCfg("contact_forces", ...)}
)
```

3. Update the input size in `rl_cfg.py` accordingly.

### Exercise 4.1 — Visualize Observations During Play

Add debug printing to `scripts/play.py`:

```python
# Inside the play loop:
obs = env.get_observations()
print(f"Base vel: {obs[0, 0:3]}")
print(f"Joint pos (first 3): {obs[0, 12:15]}")
```

Watch how the values change as the robot walks.

### Exercise 4.2 — Reduce the Observation Space

Try removing joint velocities from the observation (keep only positions). Does the robot still learn to walk? How does its gait quality change?

---

## Chapter 5: Reward Engineering

### The Most Important Chapter

Reward engineering is *the* key skill in robot RL. **The robot will learn to maximize exactly what you tell it to — nothing more, nothing less.** Poorly designed rewards produce bizarre behaviors.

### The Reward Function Structure

In `src/tasks/velocity/velocity_env_cfg.py`, find the `rewards` section:

```python
rewards = {
    "track_linear_velocity": RewardTermCfg(
        func=mdp.track_linear_velocity_xy_exp,
        weight=1.0,
        params={"std": 0.25}
    ),
    "flat_orientation_l2": RewardTermCfg(
        func=mdp.flat_orientation_l2,
        weight=-5.0,
    ),
    "is_terminated": RewardTermCfg(
        func=mdp.is_terminated,
        weight=-200.0,
    ),
    # ... more terms
}
```

**Total reward per step = sum of all weighted terms.**

### Default Reward Terms

| Term | Weight | Purpose |
|---|---|---|
| `track_linear_velocity` | +1.0 | Reward for matching target forward speed |
| `track_angular_velocity` | +0.5 | Reward for turning at commanded rate |
| `flat_orientation_l2` | −5.0 | Penalize body tilt (stay upright) |
| `pose` | +1.0 | Reward for standing posture |
| `is_terminated` | −200.0 | Huge penalty for falling |
| `joint_acc_l2` | −2.5e‑7 | Penalize violent joint accelerations |
| `action_rate_l2` | −0.05 | Penalize rapid action changes (smoothness) |
| `foot_clearance` | −1.0 | Penalize feet not lifting during swing |
| `foot_slip` | −0.25 | Penalize feet sliding on the ground |
| `soft_landing` | −1e‑3 | Penalize stomping (foot velocity at contact) |

### Reward Shaping Rules of Thumb

1. **The most important behavior should have the largest weight.**
2. **Use exponential rewards for tracking tasks** — `exp(-error/std)` gives smooth gradient.
3. **Termination penalty must be very large** to ensure survival is prioritized.
4. **Smoothness penalties** (`action_rate`, `joint_acc`) create natural-looking gaits.
5. **Never remove a penalty without understanding the consequence** — you'll often get weird compensating behaviors.

### Classic RL Failures Without Good Rewards

| Missing Reward | What the Robot Learns Instead |
|---|---|
| No smoothness penalty | Epileptic joint oscillations (technically walks but looks broken) |
| No orientation penalty | Leans at 45° and shuffles sideways |
| No foot slip penalty | Skates like it's on ice |
| No foot clearance penalty | Drags feet along the ground |
| Termination penalty too small | Learns to fall gracefully instead of walking |

### Experiment: Make the Robot Walk Faster

```bash
# Increase the target velocity range
python scripts/train.py Unitree-G1-Flat \
  --env.commands.twist.ranges.lin-vel-x="0.5,3.0" \
  --env.scene.num-envs=2048
```

Then increase the tracking reward weight in the config: `weight=2.0`.

### Writing a Custom Reward

Create a new file `src/tasks/velocity/mdp/my_rewards.py`:

```python
import torch
from mjlab.envs import ManagerBasedRlEnv

def penalize_arm_swing(env: ManagerBasedRlEnv, weight: float) -> torch.Tensor:
    """Penalize large arm movements (encourage arms to stay at sides)."""
    # Get joint velocities for arm joints
    arm_vel = env.data.joint_vel[:, 16:23]  # arm joint indices
    return -weight * torch.sum(arm_vel**2, dim=-1)
```

Then add it to the rewards dict in your config:

```python
"no_arm_swing": RewardTermCfg(
    func=my_rewards.penalize_arm_swing,
    weight=0.1,
)
```

### Exercise 5.1 — Reward Ablation Study

Train 3 separate policies:
1. Default rewards
2. Remove `foot_slip` penalty
3. Remove `action_rate_l2` penalty

Compare the gait quality of all three using `play.py`. Describe what's different.

### Exercise 5.2 — Walking Backwards

Modify the command range to allow negative x velocity:

```python
"lin-vel-x": (-1.5, 1.5)  # was (0.0, 2.0)
```

Does the robot learn to walk backwards with the same policy?

---

## Chapter 6: Domain Randomization

### The Reality Gap Problem

Even a perfectly trained policy may **fail on the real robot** because:
- Simulation assumes perfectly known masses, frictions, gains
- Real motors have backlash, delays, and nonlinearities
- Sensor noise is more complex in reality

**Domain Randomization** solves this by intentionally making the simulation *noisy* during training. The policy then learns to be robust, working across the range of possible physical parameters.

### Randomization in the G1 Config

In `velocity_env_cfg.py`, find the `events` section:

```python
events = {
    # Random pushes — tests balance recovery
    "push_robot": EventTermCfg(
        func=mdp.push_by_setting_velocity,
        mode="interval",
        interval_range_s=(5.0, 10.0),
        params={"velocity_range": {"x": (-0.5, 0.5), "y": (-0.5, 0.5)}},
    ),

    # Random foot friction — simulates different floor materials
    "foot_friction": EventTermCfg(
        func=mdp.randomize_joint_parameters,
        mode="reset",
        params={"ranges": (0.3, 1.2)},
    ),

    # Random link masses — simulates wearing a backpack or payload
    "base_mass": EventTermCfg(
        func=mdp.randomize_rigid_body_mass,
        mode="reset",
        params={"asset_cfg": SceneEntityCfg("robot", body_names="pelvis"),
                "mass_distribution_params": (0.8, 1.2),
                "operation": "scale"},
    ),

    # IMU noise — simulates sensor drift/bias
    "encoder_bias": EventTermCfg(
        func=mdp.randomize_joint_parameters,
        mode="reset",
        params={"bias_range": (-0.015, 0.015)},
    ),
}
```

### Types of Randomization

| Randomization | Effect | Why It Helps |
|---|---|---|
| **Push disturbances** | Random velocity impulse mid-episode | Robot learns balance recovery |
| **Foot friction** | Friction coefficient varies per reset | Handles tiles, carpet, grass |
| **Link masses** | Each body ±20% mass error | Handles worn joints, payloads |
| **Motor gains** | Kp/Kd vary ±10% | Handles real motor variation |
| **Action delay** | Add 1–2 step latency | Matches real communication delay |
| **Encoder noise** | Add noise to joint readings | Match real sensor quality |

### Adding Harder Push Disturbances

```python
"push_robot": EventTermCfg(
    params={"velocity_range": {
        "x": (-1.5, 1.5),  # was (-0.5, 0.5)
        "y": (-1.0, 1.0),
    }},
)
```

A policy trained with large pushes is much more robust on the real robot.

### Curriculum Randomization (Advanced)

Instead of using fixed randomization ranges, start easy and make it harder as training progresses:

```python
# At iteration 0: small pushes and small friction range
# At iteration 2000: larger pushes, wider friction range
# At iteration 5000: maximum randomization
```

This is called **curriculum learning** — the same concept as starting with easy math problems before harder ones.

### Exercise 6.1 — Slippery Floor

Set friction range to `(0.05, 0.2)` and retrain. How does the gait change? Does the robot take shorter steps to avoid slipping?

### Exercise 6.2 — Communication Delay

Add a 2-step action delay (simulates real hardware latency):

```python
"action_delay": EventTermCfg(
    func=mdp.delay_action,
    params={"delay_steps": 2},
)
```

Does the policy still work on undelayed simulation? What about with 5-step delay?

---

## Chapter 7: Motion Imitation

### Teaching the Robot a Dance

Instead of learning from reward alone, **motion imitation** lets you give the robot reference motion data and train it to reproduce those exact movements — walking styles, dances, backflips, etc.

**Sub-task:** `Unitree-G1-Tracking`
**Scripts:** `scripts/csv_to_npz.py`, then `scripts/train.py`

### Step 1: Prepare Motion Data

Motion data comes as CSV files with columns for body positions and joint angles over time. Sample data is at `src/assets/motions/g1/`.

Convert CSV to the NPZ format MuJoCo needs:

```bash
cd training/rl_mjlab

python scripts/csv_to_npz.py \
  --input-file src/assets/motions/g1/dance1_subject2.csv \
  --output-name dance1.npz \
  --input-fps 30 \
  --output-fps 50
```

| Flag | Description |
|---|---|
| `--input-file` | Path to your raw CSV |
| `--output-name` | Output filename (saved to `src/assets/motions/g1/`) |
| `--input-fps` | Frame rate of original motion capture |
| `--output-fps` | Simulation rate (always 50 for this project) |

### CSV Format

The input CSV must have columns for:
- Root body position (`root_pos_x`, `root_pos_y`, `root_pos_z`)
- Root body orientation as quaternion (`root_rot_w`, `root_rot_x`, `root_rot_y`, `root_rot_z`)
- Joint positions (one column per joint, matching MJCF joint order)
- Joint velocities (optional — computed by finite difference if absent)

### Step 2: Train the Tracking Policy

```bash
python scripts/train.py Unitree-G1-Tracking \
  --motion_file=src/assets/motions/g1/dance1.npz \
  --env.scene.num-envs=4096
```

The tracking reward measures how closely the robot's joints match the reference at each timestep.

### Step 3: Play the Result

```bash
python scripts/play.py Unitree-G1-Tracking \
  --motion_file=src/assets/motions/g1/dance1.npz \
  --checkpoint_file=logs/rsl_rl/g1_tracking/<TIMESTAMP>/model_5000.pt
```

### Recording Your Own Motions

You can capture your own motions using:
- **iPhone / Android:** Apps like `Motion Capture` or `Move AI`
- **Webcam:** MediaPipe Pose Estimation → extract joint angles
- **Inertial MoCap:** Xsens, Noitom Hi5 suits
- **Hand-designed:** Write the CSV manually for simple motions

The key requirement: the joint ordering must match the robot's MJCF joint list exactly.

### How the Tracking Reward Works

At each timestep `t`, the tracking reward is:

```
r_track = exp( -||q_robot(t) - q_reference(t)||² / σ² )
```

- `q_robot`: current joint angles of the simulated robot
- `q_reference`: target joint angles from the motion file at time `t`
- `σ` (sigma): tolerance parameter — smaller = must match more precisely

The exponential form gives a smooth reward: 1.0 for perfect match, decaying to 0 for large deviations.

### Exercise 7.1 — Hand-Design a Simple Motion

Create a CSV with 100 rows (2 seconds at 50fps) of the robot doing a simple squatting motion:
- Every joint at default value except `knee_pitch_joint` which goes from 0 → 0.5 → 0 radians.

```python
import numpy as np, pandas as pd
frames = 100
t = np.linspace(0, 2*np.pi, frames)
knee_angle = 0.25 * (1 - np.cos(t))  # smooth 0→0.5→0
# ... build CSV with all joints set to 0 except knees
```

### Exercise 7.2 — Blend Two Motions (Advanced)

Train on two different dance motions simultaneously by using a random sampling strategy — at each episode reset, randomly pick which motion to track. Does the policy generalize between motions?

---

## Chapter 8: Sim-to-Real Transfer

### Why It's Hard

Even with domain randomization, the reality gap persists because:
1. **Simulation timestep:** We simulate at 50Hz, real robots run at 500Hz
2. **Contact models:** MuJoCo's contact is smooth and numerically stable; real contact is impulsive
3. **Actuator dynamics:** Real motors have inertia, heat, and saturation
4. **Ground truth state:** We use perfect state in sim; the real robot uses noisy IMU + encoders

### The Four Keys to Successful Transfer

```
1. AGGRESSIVE DOMAIN RANDOMIZATION
   → Wide ranges for mass, friction, gains, delays

2. OBSERVATION MATCHING
   → Only use observations available on the real robot
   → Never use "oracle" data like true body velocity

3. ACTION SMOOTHING
   → Strong action_rate_l2 penalty → smooth outputs
   → Real motors can't track high-frequency commands

4. POLICY EXPORT
   → Export to ONNX (hardware-agnostic AI format)
   → ONNX Runtime runs on any CPU/GPU
```

### Exporting to ONNX

Training automatically exports `policy.onnx` at the end. You can also export manually:

```bash
python scripts/train.py Unitree-G1-Flat \
  --agent.export-policy=true \
  --checkpoint_file=logs/rsl_rl/g1_velocity/<TIMESTAMP>/model_5000.pt
```

Output: `policy.onnx` + `policy.onnx.data` in the same folder.

### Sim Fidelity Checklist

Before deploying, verify these match between sim and real:

| Item | How to Check |
|---|---|
| **Observation order** | Compare `env.yaml` obs list vs `deploy.yaml` |
| **Action scale** | `action_scale` in env config == deploy config |
| **Joint order** | MJCF joint list == C++ joint index mapping |
| **Default pose** | `default_joint_angles` matches robot's real zero |
| **Control frequency** | `decimation × sim_dt` = 0.02s (50Hz) |

### Testing in Simulation Before Real

Before touching hardware, do "hardest possible" sim tests:

```bash
# Test with extremely slippery ground
python scripts/play.py Unitree-G1-Flat \
  --agent.load-run=<path> \
  --env.events.foot_friction.params.ranges="0.05,0.1"

# Test with heavy backpack
python scripts/play.py Unitree-G1-Flat \
  --env.events.base_mass.params.mass_distribution_params="1.5,2.5"

# Test with strong pushes
python scripts/play.py Unitree-G1-Flat \
  --env.events.push_robot.params.velocity_range.x="-2.0,2.0"
```

If it survives all of these in simulation, it's ready to try on hardware.

### Exercise 8.1 — Observation Gap Analysis

List every observation the sim policy uses. Then for each one, answer:
- ✅ Available on real robot? (yes/no)
- ⚠️ How noisy is it in reality?
- 🔧 What sensor provides it?

This reveals which observations are risky and should be noise-randomized heavily.

---

## Chapter 9: Real Robot Deployment

> ⚠️ **Safety First:** Always have an e-stop ready. Keep the robot on a safety harness for first runs. Have an experienced person present.

### What's in `deploy/`

```
deploy/
├── robots/
│   ├── g1/
│   │   ├── main.cpp         ← Main program: reads sensors, runs ONNX, sends commands
│   │   ├── CMakeLists.txt   ← Build instructions
│   │   └── config/
│   │       └── policy/
│   │           └── velocity/v0/
│   │               ├── exported/
│   │               │   ├── policy.onnx       ← YOUR TRAINED BRAIN
│   │               │   └── policy.onnx.data
│   │               └── params/
│   │                   └── deploy.yaml       ← Joint mappings + gains
├── include/               ← Shared C++ headers
│   ├── FSM/               ← State machine (safe/stand/walk modes)
│   └── unitree_articulation.h  ← Robot joint abstraction
└── thirdparty/
    └── onnxruntime/       ← Pre-built ONNX inference engine
```

### Step 1: Copy Your Policy

```bash
# From the training/rl_mjlab directory:
cp logs/rsl_rl/g1_velocity/<TIMESTAMP>/policy.onnx \
   deploy/robots/g1/config/policy/velocity/v0/exported/

cp logs/rsl_rl/g1_velocity/<TIMESTAMP>/policy.onnx.data \
   deploy/robots/g1/config/policy/velocity/v0/exported/
```

### Step 2: Update `deploy.yaml`

Open `deploy/robots/g1/config/policy/velocity/v0/params/deploy.yaml`:

```yaml
# Must match the joint order in your MJCF model EXACTLY
joint_names:
  - left_hip_yaw_joint
  - left_hip_roll_joint
  - left_hip_pitch_joint
  - left_knee_joint
  - left_ankle_pitch_joint
  - left_ankle_roll_joint
  # ... (right leg, torso, arms in same order as training)

# Must match training config values:
action_scale: 0.25
default_joint_angles:
  left_hip_yaw_joint: 0.0
  left_knee_joint: -0.3
  # ...

kp: 100.0     # Must match training PD gains
kd: 2.0
```

> ⚠️ **Mismatch here will cause the robot to behave dangerously.** Double-check every value against your `env.yaml` training log.

### Step 3: Build the Deployment Code

```bash
cd deploy/robots/g1
mkdir -p build && cd build
cmake .. -DCMAKE_BUILD_TYPE=Release
make -j$(nproc)
```

You'll get an executable: `build/g1_ctrl`

### Step 4: Connect to the Robot

1. Power on the G1. Wait for it to enter **zero-torque mode** (legs go limp).
2. Press **L2 + R2** on the joystick to enter **damping mode**.
3. Connect your laptop via Ethernet:
   - Your laptop IP: `192.168.123.222`
   - Netmask: `255.255.255.0`
4. Find your Ethernet interface:

```bash
ip link show
# Look for something like: enp5s0, eth0, eno1
```

### Step 5: Run the Controller

```bash
cd deploy/robots/g1/build
sudo ./g1_ctrl --network=enp5s0   # replace with your interface
```

### Step 6: Control with Joystick

The FSM (Finite State Machine) controller responds to joystick buttons:

| Button | State | What Happens |
|---|---|---|
| L2 + B | `ZERO_TORQUE` | All motors off — robot is limp |
| L2 + A | `STAND_UP` | Robot slowly stands up from floor |
| L2 + R2 | `DAMPING` | Stiff damping — safe intermediate state |
| Start | `WALK` | RL policy activates — robot walks! |
| Left stick | Velocity command | Forward/backward/strafe |
| Right stick | Turn command | Rotate left/right |

### Understanding `main.cpp`

Here's the simplified logic of what the C++ code does **at 50Hz**:

```cpp
while (running) {
    // 1. Read robot state
    State state = robot.get_state();

    // 2. Build observation vector (matching training order)
    obs[0..2] = state.imu.angular_velocity;
    obs[3..5] = state.imu.linear_acceleration;
    obs[6..8] = gravity_direction(state.imu.orientation);
    obs[9..11] = joystick_commands;          // from controller
    obs[12..34] = state.joint_positions;
    obs[35..57] = state.joint_velocities;
    obs[58..80] = prev_action;

    // 3. Run neural network inference (ONNX Runtime)
    action = policy.run(obs);                // ~0.1ms on CPU!

    // 4. Apply PD control
    for (int i = 0; i < 23; i++) {
        target_pos = action[i] * action_scale + default_pos[i];
        cmd.kp[i] = kp;
        cmd.kd[i] = kd;
        cmd.q[i] = target_pos;
    }

    // 5. Send commands to motors
    robot.send_command(cmd);

    sleep_until_next_50hz_tick();
}
```

### Exercise 9.1 — Read ONNX Model Info

Install and use the `onnxruntime` Python package to inspect your policy:

```python
import onnxruntime as rt
sess = rt.InferenceSession("policy.onnx")
print("Input:", sess.get_inputs()[0].shape)
print("Output:", sess.get_outputs()[0].shape)
```

Verify the input size matches your observation dimension and output matches your action dimension.

### Exercise 9.2 — Sim Replay Validation

Before running on hardware, roll out 100 episodes in sim and compute:
- Mean episode length (should be > 800 steps)
- Mean fall rate per 60 seconds (should be < 1)
- Mean deviation from commanded velocity

Only proceed to hardware when all three look good.

---

## Chapter 10: ROS Integration & Next Steps

### What is ROS?

**ROS** (Robot Operating System) is a middleware framework that:
- Lets different software **nodes** communicate via topics (publish/subscribe)
- Provides tools for visualization (RViz), simulation (Gazebo), and hardware drivers
- Has a massive ecosystem of ready-to-use packages

For Unitree robots, ROS is most useful for:
- Running perception pipelines (cameras, LiDAR)
- High-level task planning (navigation, manipulation)
- Logging and debugging in complex real-world scenarios

### ROS1 vs ROS2

| Feature | ROS1 (Noetic) | ROS2 (Humble/Iron) |
|---|---|---|
| Python API | `rospy` | `rclpy` |
| Transport | Master-based TCPROS | DDS (CycloneDDS) |
| Real-time | No | Better (but still not truly RT) |
| Unitree Support | (legacy, removed) | `ros2/` |
| Recommended For | Older tutorials, Gazebo Classic | New projects |

### Setting Up ROS2 with Unitree

```bash
# Install ROS2 Humble (Ubuntu 22.04)
sudo apt install ros-humble-desktop

# Source ROS2
source /opt/ros/humble/setup.bash

# Navigate to the ROS2 sub-project
cd ros2

# Build
colcon build --symlink-install
source install/setup.bash
```

### Running the Gazebo Simulation

```bash
# Launch Gazebo with the Go2 robot
ros2 launch unitree_gazebo go2_gazebo.launch.py

# In a second terminal, send a velocity command
ros2 topic pub /cmd_vel geometry_msgs/Twist \
  "linear: {x: 0.5, y: 0.0, z: 0.0} angular: {x: 0.0, y: 0.0, z: 0.3}"
```

### Bridging RL Policy Output to ROS

You can wrap your trained ONNX policy in a ROS2 node:

```python
#!/usr/bin/env python3
# ros2_rl_controller_node.py

import rclpy
from rclpy.node import Node
from geometry_msgs.msg import Twist
from unitree_msgs.msg import LowState, LowCmd
import onnxruntime as rt
import numpy as np

class RLControllerNode(Node):
    def __init__(self):
        super().__init__("rl_controller")
        # Load ONNX policy
        self.sess = rt.InferenceSession("policy.onnx")

        # Subscribe to robot state
        self.state_sub = self.create_subscription(
            LowState, "/lowstate", self.state_callback, 10)

        # Subscribe to velocity commands from navigation stack
        self.cmd_sub = self.create_subscription(
            Twist, "/cmd_vel", self.cmd_callback, 10)

        # Publish motor commands
        self.cmd_pub = self.create_publisher(LowCmd, "/lowcmd", 10)

        self.cmd_vel = np.zeros(3)

    def cmd_callback(self, msg):
        self.cmd_vel = [msg.linear.x, msg.linear.y, msg.angular.z]

    def state_callback(self, msg):
        # Build observation, run policy, publish command
        obs = self.build_obs(msg)
        action = self.sess.run(None, {"obs": obs})[0]
        cmd = self.build_cmd(action)
        self.cmd_pub.publish(cmd)

    # ... build_obs and build_cmd methods omitted for brevity

rclpy.init()
node = RLControllerNode()
rclpy.spin(node)
```

### Connecting to Nav2 (Autonomous Navigation)

Once you have a walking robot driven by your RL policy, you can connect it to **Nav2** (the ROS2 navigation stack) to navigate autonomously:

```
[LiDAR / Depth Camera]
         │
    [SLAM / Localization]    ← knows where robot is
         │
    [Nav2 Path Planner]      ← outputs /cmd_vel commands
         │
    [Your RL Controller]     ← converts vel cmd → joint commands
         │
    [Real Robot Motors]
```

This is the foundation of **autonomous legged navigation**.

### What to Build Next

Here are project ideas in order of difficulty:

| Level | Project | Skills Used |
|---|---|---|
| 🟢 | Train all 6 robots and compare gaits | Chapters 3–5 |
| 🟢 | Visualize training curves with TensorBoard | Chapter 3 + TensorBoard |
| 🟡 | Design a custom reward for a specific gait style | Chapter 5 |
| 🟡 | Motion imitation from a YouTube dance video | Chapter 7 + MoCap extraction |
| 🟠 | Add exteroceptive sensors (camera, LiDAR) to observation | Chapter 4 + custom obs |
| 🟠 | Stair climbing (rough terrain curriculum) | Chapter 6 + terrain configs |
| 🔴 | Full sim-to-real deployment on Go2/G1 | Chapters 8–9 |
| 🔴 | Autonomous navigation with Nav2 | Chapter 10 |
| 🟣 | Add manipulation arm to walking policy | Advanced multi-task RL |

### Recommended Further Reading

| Resource | Link |
|---|---|
| MuJoCo Documentation | https://mujoco.readthedocs.io |
| RSL-RL (the RL library used) | https://github.com/leggedrobotics/rsl_rl |
| Unitree SDK2 docs | training/sdk/cpp/README.md |
| ROS2 Tutorials | https://docs.ros.org/en/humble/Tutorials.html |
| Spinning Up in Deep RL (OpenAI) | https://spinningup.openai.com |
| ETH Zurich ANYmal Papers | Search "ANYmal legged robot" on arxiv.org |
| UC Berkeley Humanoid Papers | Search "Agility" + "Berkeley Humanoid" |

---

## Appendix A: Troubleshooting

| Problem | Solution |
|---|---|
| `CUDA out of memory` | Reduce `--env.scene.num-envs` |
| Robot falls immediately during training | Check reward weights; `is_terminated` penalty too small |
| `policy.onnx` not found | Training incomplete; wait for full run or check `--export-policy` flag |
| CMake build fails | Install missing system deps: `sudo pacman -S yaml-cpp boost eigen` |
| Robot oscillates on real hardware | Reduce Kp gains or increase `action_rate_l2` penalty and retrain |
| Real robot ignores commands | Check joint order in `deploy.yaml` vs training config |
| Ethernet can't connect to robot | Verify IP: `ping 192.168.123.161`; check that your IP is `192.168.123.222` |

---

## Appendix B: Glossary

| Term | Definition |
|---|---|
| **DOF** | Degree of Freedom — one axis of motion at one joint |
| **URDF** | Unified Robot Description Format (XML) |
| **MJCF** | MuJoCo XML Configuration Format |
| **PPO** | Proximal Policy Optimization — the RL algorithm used |
| **Policy** | The trained neural network (maps observations → actions) |
| **Observation** | The input to the neural network (sensor readings) |
| **Action** | The output of the neural network (joint position targets) |
| **Reward** | A scalar score telling the algorithm how good an action was |
| **Episode** | One simulation run from reset to termination |
| **Checkpoint** | A saved snapshot of the neural network during training |
| **ONNX** | Open Neural Network Exchange — portable AI model format |
| **PD Controller** | Proportional-Derivative controller that converts position targets to motor torques |
| **Domain Randomization** | Randomizing sim parameters to make policies robust |
| **Sim-to-Real** | The process of transferring a sim-trained policy to real hardware |
| **FSM** | Finite State Machine — the mode-switching controller (safe/stand/walk) |
| **DDS** | Data Distribution Service — the communication protocol used by ROS2 and Unitree SDK2 |

---

*🎉 Congratulations on completing the curriculum! You now have the foundation to train, customize, and deploy legged robots. The journey from here is yours — go build something amazing.*

