# UR5 Fruit Sorting | Robotics and AI

Academic simulation project exploring fruit sorting with a UR5 robot in CoppeliaSim. The supplied submission contains a simulation scene and separate recordings named for voice identification, YOLO identification and sorting by type. The recordings will be added by the portfolio owner.

## System concept

```mermaid
flowchart LR
 A[Voice command] --> C[Target selection]
 B[Camera / YOLO] --> C
 C --> D[Robot control]
 D --> E[Pick and place]
 E --> F[Sorting destination]
```

This diagram describes the intended workflow, not a verified software architecture.

## Run

Open the scene in a compatible CoppeliaSim version. Inspect embedded scripts and configure any external Python, speech or vision dependencies before starting simulation. Standalone controller source was not present in the supplied submission; a fully reproducible external pipeline is not established.

## Demonstrations

See [demo index](demos/README.md).

## Credits and status

UAB Robotics, Language and Planning academic project; course and third-party assets retain their original ownership. Simulation has not been rerun during this packaging pass.
