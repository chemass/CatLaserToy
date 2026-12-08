
## Cat Laser Toy — Quick AI contributor notes

This repo runs on an ESP32 and is split into three cooperating layers:

- Planning: `MotionPlanner.*`, `PatternGenerator.*`, and `Geometry.*` generate normalized (0..1) paths and map them into a stored 4-point boundary.
- Execution: `MotionExecutor.*` queues MotionCommands (non-blocking, max ~200), supports immediate moves and emergency stop.
- Hardware: `ServoController.*` sends PWM to servos and controls the laser (note: laser logic is inverted — HIGH means OFF).

Key files to edit or inspect

- `CatLaserToy.ino` — main setup/loop, WebSocket `/ws` handlers.
- `web/index.html` — live UI; edit here and then copy/convert into `WebInterface.h` before flashing.
- `PatternGenerator.h/.cpp` — add new patterns by subclassing (examples: zigzag, spiral, figure-8).
- `MotionPlanner.*` — maps normalized points to the stored boundary using bilinear interpolation.
- `StorageManager.*` — EEPROM storage for the 4-point boundary; validation flag is `0xDEADBEEF`.
- `tests/` — unit tests and `MockServoController.h` for CI without hardware.

Project-specific conventions and important examples

- Coordinates are normalized floats in [0,1]. All patterns output normalized points which `MotionPlanner` maps to servo coordinates.
- WebSocket control examples sent to `/ws`:
  - Move: `{ "type": "move", "x": 0.5, "y": 0.25 }`
  - Start pattern: `{ "type": "zigzag-pattern" }` or `{ "type": "spiral-pattern" }`
  - Setup/capture: `{ "type": "enter-setup" }`, `{ "type": "store-point" }`
- Safety: motion queue limited (~200). Emergency stop clears queue and turns laser off. Laser auto-timeout is implemented (~5 minutes).

Build & test workflows (repo-specific)

- On Windows (PowerShell): run tests and build helper: `tests\\build_and_run.ps1` (uses local toolchain/mocks).
- POSIX: use `tests/run_tests.sh` for unit tests.
- An `arduino-cli` binary is included in `bin/arduino-cli` for local builds; prefer that or the system `arduino-cli` when compiling the sketch.

Quick tips for contributors

- To add a new pattern: create a `PatternGenerator` subclass, update `MotionPlanner` to expose it, then add a button/command in `web/index.html` and the WebSocket handler in `CatLaserToy.ino`.
- To test without hardware: use `tests/MockServoController.h` and run unit tests under `tests/`.
- When changing the web UI, copy `web/index.html` into `WebInterface.h` before flashing — the firmware serves the embedded HTML.

If anything here is unclear or you want more detail (build commands, example WebSocket messages, or a mapping of functions to responsibilities), tell me which area to expand and I will iterate.