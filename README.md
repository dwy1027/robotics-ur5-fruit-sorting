# UR5 fruit-sorting scene (CoppeliaSim)

University course project from UAB Robotics, Language and Planning. This repository keeps the CoppeliaSim scene used for a simulated UR5 fruit-sorting setup. The scene file is course-provided / academic project material and is retained in the tree.

## English summary

The repository contains one CoppeliaSim scene with a UR5 arm, a ROBOTIQ 85 gripper, a vision sensor, and objects named Apple, Orange, scissors, TVremote, Box, and Cuboid. Control logic lives in Lua scripts embedded in the scene. Readable copies of those scripts are in `scene/embedded-scripts/`. There is no standalone Python client, speech module, or YOLO detector in this repository. Demonstration videos are not included. A complete simulation run was not verified in this update.

## What is in the repository

- `scene/RemoteAPI_UR5_fruits_Python v2 Cp4_7.ttt` — CoppeliaSim scene. The file header records CoppeliaSim 4.5.1 revision 4. The filename mentions CoppeliaSim 4.7.
- `scene/embedded-scripts/` — Lua extracted from the scene so the embedded code can be read on GitHub. The scene remains the file CoppeliaSim loads.
- `demos/README.md` — demonstration status.

The scene hierarchy includes `UR5`, `ROBOTIQ_85`, `Vision_sensor`, `ikTip`, `ikTarget`, `Apple`, `Orange`, `scissors`, `TVremote`, `Box`, `Cuboid`, `Table`, `Floor`, and `Plane`. Model notes in the scene credit Universal Robots for the UR5 CAD data and ROBOTIQ for the gripper CAD data.

## Embedded control

The extracted scripts show:

- `main.lua` loads CoppeliaSim's default main script.
- `ur5_remote_api.lua` starts the legacy Remote API on port 19999, builds an IK group for `ikTip` / `ikTarget`, and exposes `remoteApi_setSpeed`, `remoteApi_movePosition`, and `remoteApi_getPosition`. On start it also runs a short pose move, then waits for Remote API move commands.
- `robotiq_85_gripper.lua` opens or closes the gripper from the `gripper` Remote API callback and attaches a nearby respondable shape while closing.
- `force_sensor_a.lua` and `force_sensor_b.lua` contain force-sensor trigger callbacks.

A Python program that would call these Remote API functions is not in the repository. Speech recognition and YOLO detection are also absent. Those parts are unfinished here.

## How to open the scene

1. Install CoppeliaSim. The scene was written by version 4.5.1; a 4.5.x or later 4.x build is the expected starting point. Opening it in another version has not been verified in this repository.
2. Open `scene/RemoteAPI_UR5_fruits_Python v2 Cp4_7.ttt`.
3. Start the simulation. The UR5 child script starts the legacy Remote API server on port 19999.
4. If you add an external client, use the legacy Remote API (`simRemoteApi`) on that port and call the functions listed above. No client code is supplied.

## Status

- Scene file: present and kept in the repository.
- Embedded Lua: present in the scene and copied under `scene/embedded-scripts/`.
- External Python, speech, and vision pipeline: not included; unfinished.
- Demonstration videos: not included.
- Simulation run: CoppeliaSim Edu 4.11 started in the review environment, but a complete scene load and simulation were not finished there. Treat runtime behavior as unverified.

## Credits

UAB Robotics, Language and Planning course project. Course-provided scene material stays in this repository. UR5 CAD data is courtesy of Universal Robots. Gripper CAD data is courtesy of ROBOTIQ. Those third-party assets keep their original ownership.
