# Embedded scene scripts

These Lua files were extracted from `scene/RemoteAPI_UR5_fruits_Python v2 Cp4_7.ttt` so the embedded code can be read without opening CoppeliaSim. CoppeliaSim still loads the scripts from the scene file. Editing a file in this folder does not change the scene.

| File | Role in the scene |
| --- | --- |
| `main.lua` | Default main script |
| `ur5_remote_api.lua` | UR5 child script: IK motion and legacy Remote API on port 19999 |
| `robotiq_85_gripper.lua` | ROBOTIQ 85 gripper child script |
| `force_sensor_a.lua` | Force-sensor trigger callbacks |
| `force_sensor_b.lua` | Force-sensor trigger callbacks |

Each file still starts with the `--lua` language tag stored in the scene.
