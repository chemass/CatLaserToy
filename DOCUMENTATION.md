# CatLaserToy — Complete Project Documentation

**Welcome to the CatLaserToy project documentation hub.**

This is your one-stop reference for understanding, contributing to, and deploying the Cat Laser Toy system.

---

## 📚 Documentation Guide

### For New Developers: Start Here
1. **[QUICKSTART.md](QUICKSTART.md)** ← **START HERE** (5-10 min read)
   - 5-minute overview of what this project does
   - Development setup instructions
   - Common tasks (add pattern, fix bug, change pins)
   - Troubleshooting quick tips

### Understanding the System
2. **[ARCHITECTURE.md](ARCHITECTURE.md)** (20-30 min read)
   - Complete system design and architecture
   - Three-layer architecture (Planning, Execution, Hardware)
   - Module breakdown and dependencies
   - Data flow examples
   - Safety features

3. **[API_REFERENCE.md](API_REFERENCE.md)** (reference)
   - Complete WebSocket API specification
   - All message types with examples
   - C++ internal API documentation
   - Example workflows

### Working on Specific Areas
4. **[PATTERNS.md](PATTERNS.md)** (reference)
   - Pattern implementation guide
   - All 5 pattern types explained
   - How to create new patterns
   - Customization options

5. **[NETWORK.md](NETWORK.md)** (reference)
   - WiFi connection setup
   - mDNS hostname configuration
   - Device compatibility
   - Troubleshooting network issues

### Testing & Quality
6. **[TESTING.md](TESTING.md)** (20 min read)
   - Comprehensive testing strategy
   - Three-layer testing approach (Unit, Integration, Hardware)
   - How to write and run tests
   - Test coverage expectations

7. **[TESTING_SETUP.md](TESTING_SETUP.md)** (reference)
   - Hardware test harness setup
   - CI/CD pipeline information

---

## 🗂️ Project Structure

```
CatLaserToy/
├── 📄 DOCUMENTATION (you are here)
│   ├── README.md                 ← Original project intro
│   ├── QUICKSTART.md             ← New developer guide (START HERE)
│   ├── ARCHITECTURE.md           ← System design & overview
│   ├── API_REFERENCE.md          ← Complete API spec
│   ├── PATTERNS.md               ← Pattern implementation
│   ├── NETWORK.md                ← WiFi & mDNS setup
│   ├── TESTING.md                ← Testing strategy
│   └── TESTING_SETUP.md          ← Test harness
│
├── 🔧 CORE FIRMWARE (ESP32 Application)
│   ├── CatLaserToy.ino           ← Main sketch (entry point)
│   ├── WebInterface.h             ← Embedded web UI (from web/index.html)
│   │
│   ├── ⚙️ Planning Layer (Pattern Generation & Mapping)
│   ├── PatternGenerator.h/cpp     ← All pattern types (zigzag, spiral, etc.)
│   ├── MotionPlanner.h/cpp        ← Coordinate mapping (normalized → servo)
│   ├── Geometry.h/cpp             ← Math (points, rectangles, quadrilaterals)
│   │
│   ├── ⚙️ Execution Layer (Command Queueing)
│   ├── MotionExecutor.h/cpp       ← Command queue & sequencing
│   │
│   ├── ⚙️ Hardware Layer (Peripheral Control)
│   ├── ServoController.h/cpp      ← PWM servo & laser control
│   ├── StorageManager.h/cpp       ← EEPROM boundary persistence
│   ├── Button.h/cpp               ← Debounced button input
│
├── 🌐 WEB INTERFACE
│   ├── web/index.html             ← Edit web UI here
│   │                               (then convert → WebInterface.h)
│
├── 🧪 TESTING (No Hardware Required)
│   ├── doctest.h                  ← Lightweight test framework
│   ├── test_geometry.cpp          ← Geometry & math tests
│   ├── test_patterns.cpp          ← Pattern generation tests
│   ├── test_motion_system.cpp     ← Integration tests with mocks
│   ├── MockServoController.h      ← Hardware simulation for tests
│   ├── build_and_run.ps1          ← Windows test runner
│   ├── run_tests.sh               ← Unix test runner
│   └── Makefile                   ← Test build configuration
│
└── 🛠️ BUILD TOOLS
    └── bin/arduino-cli            ← Offline Arduino compiler
```

---

## 🎯 Quick Reference by Task

### "I want to..."

| Task | Resource | Time |
|------|----------|------|
| **Get oriented fast** | [QUICKSTART.md](QUICKSTART.md) | 5 min |
| **Understand the architecture** | [ARCHITECTURE.md](ARCHITECTURE.md) | 20 min |
| **Add a new pattern** | [QUICKSTART.md § Add Pattern](QUICKSTART.md#add-a-new-pattern) | 15 min |
| **Look up an API call** | [API_REFERENCE.md](API_REFERENCE.md) | 2 min |
| **Fix a bug** | [QUICKSTART.md § Fix a Bug](QUICKSTART.md#fix-a-bug) | varies |
| **Set up WiFi** | [NETWORK.md](NETWORK.md) | 10 min |
| **Write a test** | [TESTING.md § Writing Tests](TESTING.md) | 10 min |
| **Change hardware pins** | [QUICKSTART.md § Change Pins](QUICKSTART.md#change-hardware-pins) | 5 min |
| **Deploy to ESP32** | [QUICKSTART.md § Compile & Upload](QUICKSTART.md#compile--upload) | 10 min |
| **Understand patterns** | [PATTERNS.md](PATTERNS.md) | 15 min |
| **Debug servo issues** | [QUICKSTART.md § Debug Tips](QUICKSTART.md#debug-tips) | varies |

---

## 🔑 Key Concepts

### Three-Layer Architecture

```
Layer 1: PLANNING           Layer 2: EXECUTION          Layer 3: HARDWARE
┌──────────────────┐       ┌──────────────────┐       ┌──────────────────┐
│ PatternGenerator │       │  MotionExecutor  │       │ ServoController  │
│ MotionPlanner    │  ──→  │  (Queue Manager) │  ──→  │  (PWM Control)   │
│ Geometry         │       │                  │       │  StorageManager  │
└──────────────────┘       └──────────────────┘       └──────────────────┘
  Generate normalized       Queue & sequence         Send PWM to hardware
  motion paths [0,1]        motion commands          Manage EEPROM storage
```

### Coordinate Systems

| System | Range | Use | Example |
|--------|-------|-----|---------|
| **Normalized** | [0, 1] | Pattern generation, platform-independent | `{0.5, 0.25}` |
| **Servo** | [0, 180°] | Hardware control, actual motor angles | `{90, 45}` |
| **Screen** | Variable | Web UI pointer position | `{640, 480}` |

**Conversion**: Normalized → Servo via bilinear interpolation using stored boundary.

### Boundary Points

A quadrilateral (4 corners) defines the laser movement area:
- **TL** (Top-Left)
- **TR** (Top-Right)
- **BR** (Bottom-Right)
- **BL** (Bottom-Left)

Stored in EEPROM with validation flag `0xDEADBEEF`. Set via web UI setup mode.

### Motion Queue

- Max ~200 commands
- Non-blocking, executes 1 per loop iteration
- Each command: `(x, y, duration_ms, laser_on)`
- Clearable via emergency stop

---

## 🚀 Getting Started (Two Paths)

### Path A: Just Want to Use It?
1. Load firmware to ESP32 (ask for pre-compiled binary)
2. Connect to `http://cattoy.local`
3. Set up 4 boundary corners via web UI
4. Click pattern buttons to play

### Path B: Want to Develop/Contribute?
1. Read [QUICKSTART.md](QUICKSTART.md) (5 min)
2. Clone repo and set up Arduino IDE
3. Run tests: `cd tests && .\build_and_run.ps1`
4. Read [ARCHITECTURE.md](ARCHITECTURE.md) (20 min)
5. Pick a task from "Common Tasks" in [QUICKSTART.md](QUICKSTART.md)
6. Submit a Pull Request

---

## 📋 Documentation Map

### By Audience

**New Users:**
- [README.md](README.md) — What is this project?
- [QUICKSTART.md](QUICKSTART.md) — How do I get it running?
- [NETWORK.md](NETWORK.md) — How do I connect?

**Developers:**
- [QUICKSTART.md](QUICKSTART.md) — Development setup
- [ARCHITECTURE.md](ARCHITECTURE.md) — System design
- [API_REFERENCE.md](API_REFERENCE.md) — API specification
- [TESTING.md](TESTING.md) — Testing approach

**Maintainers:**
- [ARCHITECTURE.md](ARCHITECTURE.md) — Full design context
- [TESTING.md](TESTING.md) — Quality gates & metrics
- [TESTING_SETUP.md](TESTING_SETUP.md) — CI/CD setup

**Pattern Creators:**
- [PATTERNS.md](PATTERNS.md) — Pattern implementation
- [QUICKSTART.md § Add Pattern](QUICKSTART.md#add-a-new-pattern) — Step-by-step guide

---

## 🧩 Architecture Layers Explained

### Planning Layer (Generates Paths)
**Files**: `PatternGenerator.h/cpp`, `MotionPlanner.h/cpp`, `Geometry.h/cpp`

Responsible for:
- Generating normalized [0,1] motion paths
- Mapping paths to physical boundary
- Math for coordinate transformations

**Flow**: User clicks "Spiral" → Pattern generates points → Planner maps to servo angles

### Execution Layer (Queues Commands)
**Files**: `MotionExecutor.h/cpp`

Responsible for:
- Maintaining motion queue (~200 max)
- Executing commands in sequence
- Timing between moves
- Supporting pause/resume/emergency-stop

**Flow**: Commands queued → Executed one per loop → Hardware updated

### Hardware Layer (Controls Outputs)
**Files**: `ServoController.h/cpp`, `StorageManager.h/cpp`, `Button.h/cpp`

Responsible for:
- PWM control to servo motors
- Laser on/off (inverted logic!)
- EEPROM storage of boundary
- Button debouncing

**Flow**: Command arrives → PWM pin updated → Servo moves → Laser traces pattern

---

## 🔄 Data Flow: Example

User clicks "Spiral" button in web UI:

```
1. Web UI sends WebSocket message
   └─→ { "type": "spiral-pattern", "coils": 3 }

2. CatLaserToy.ino receives via WebSocket handler
   └─→ Looks up SpiralPattern from MotionPlanner

3. SpiralPattern.generatePoints() runs
   └─→ Returns vector of NormalizedPoint {u, v} ∈ [0, 1]

4. MotionPlanner maps normalized → servo coordinates
   └─→ Each point: NormalizedPoint {u, v} 
       → Quadrilateral.interpolate(u, v) 
       → Point (servo angle in 0–180°)

5. MotionExecutor queues MotionCommand objects
   └─→ Each: (x°, y°, duration_ms, laser_on)

6. Main loop executes queue
   └─→ One command per iteration
   └─→ Calls servoController.setServoX/Y()

7. ServoController sends PWM to GPIO pins
   └─→ GPIO 16 (X servo), GPIO 17 (Y servo), GPIO 4 (laser)

8. Servos physically move
   └─→ Laser traces spiral pattern

9. Queue empties → pattern complete
   └─→ WebSocket sends: { "type": "pattern-complete" }
   └─→ Web UI re-enables buttons
```

---

## 🛠️ Common Workflows

### Adding a New Pattern
1. Create pattern class in `PatternGenerator.h`
2. Register in `MotionPlanner.cpp`
3. Add WebSocket handler in `CatLaserToy.ino`
4. Add UI button in `web/index.html`
5. Convert HTML → `WebInterface.h`
6. Recompile and upload

**[Detailed instructions →](QUICKSTART.md#add-a-new-pattern)**

### Fixing a Bug
1. Identify which layer contains the bug (Planning/Execution/Hardware)
2. Write a test that reproduces the bug
3. Fix the code
4. Run tests to verify
5. Test on device if applicable

**[Detailed instructions →](QUICKSTART.md#fix-a-bug)**

### Changing Hardware Pins
1. Edit GPIO assignments in `CatLaserToy.ino`
2. Recompile and upload
3. No other changes needed (pins are abstracted)

**[Detailed instructions →](QUICKSTART.md#change-hardware-pins)**

---

## 🧪 Testing

**Three testing layers:**

| Layer | What | Tools | Speed |
|-------|------|-------|-------|
| **Unit** | Geometry, patterns, math | doctest.h | ms |
| **Integration** | Full system with mocks | MockServoController.h | 10–100ms |
| **Hardware** | Real ESP32 & servos | Physical device | varies |

**Run unit & integration tests:**
```powershell
cd tests
.\build_and_run.ps1  # Windows
./run_tests.sh       # Linux/Mac
```

No hardware required — patterns work in pure C++.

**[Complete testing guide →](TESTING.md)**

---

## 📡 Network & WiFi

**Default configuration:**
- SSID: `"WeLoveBella"`
- Password: `"BellaIsTheBest"`
- Hostname: `cattoy` (access via `http://cattoy.local`)
- IP: Printed to serial monitor on boot

**To customize:**
Edit `CatLaserToy.ino` around line 15.

**[Full network guide →](NETWORK.md)**

---

## 🎨 Web UI

**Location**: `web/index.html` (edit this directly)

After editing:
1. Convert HTML to embedded format in `WebInterface.h`
2. Recompile sketch
3. Upload to ESP32
4. Access at `http://cattoy.local`

The web server **serves the embedded UI from firmware**, not from an external file.

---

## ⚡ Performance & Limits

| Metric | Value |
|--------|-------|
| Motion queue depth | ~200 commands |
| WebSocket message rate | 100 msg/sec max |
| Pattern generation time | < 50ms |
| Servo response time | 20ms typical |
| Command latency (WebSocket→servo) | 10–50ms |
| Laser timeout | ~5 minutes |

---

## 🐛 Troubleshooting Quick Links

**WiFi won't connect** → [NETWORK.md](NETWORK.md)  
**Servos don't move** → [QUICKSTART.md § Debug Tips](QUICKSTART.md#debug-tips)  
**Pattern seems wrong** → Run tests: `.\tests\build_and_run.ps1`  
**Hostname unreachable** → [NETWORK.md § Troubleshooting](NETWORK.md#troubleshooting)  
**Compilation error** → [QUICKSTART.md § Compilation](QUICKSTART.md#got-stuck)  

---

## 📞 For Help

1. Check the relevant doc (see "Quick Reference" table above)
2. Search for error code in [QUICKSTART.md](QUICKSTART.md)
3. Review test examples in `tests/` folder
4. Run tests to isolate the issue
5. Create a GitHub issue with details

---

## 📚 Documentation Maintenance

This documentation is the **primary source of truth** for the project.

When updating code:
- Update relevant docs immediately
- Add comments only for non-obvious logic
- Keep docs in sync with code

Documentation files:
- `README.md` — Project overview (high-level)
- `QUICKSTART.md` — Developer onboarding
- `ARCHITECTURE.md` — System design & deep dive
- `API_REFERENCE.md` — All APIs & examples
- `PATTERNS.md` — Pattern details
- `NETWORK.md` — WiFi setup
- `TESTING.md` — Testing approach
- `TESTING_SETUP.md` — Test infrastructure

---

## 📌 Important Notes

### Laser Logic is Inverted
**HIGH = OFF** | **LOW = ON**

This is intentional and matches typical relay/transistor behavior.

### Coordinates are Normalized
All patterns output [0, 1]. Mapping to physical servo angles happens in `MotionPlanner`.

### Non-Blocking Queue
The motion system never blocks. The main loop executes one command per iteration.

### EEPROM Storage
Boundary points are stored with validation flag `0xDEADBEEF`. Setup mode allows recapturing.

---

## 🎓 Learning Path

**Complete mastery** (time estimates):

1. **Day 1 Morning** (1–2 hours)
   - Read [QUICKSTART.md](QUICKSTART.md)
   - Set up development environment
   - Compile and upload to ESP32

2. **Day 1 Afternoon** (2–3 hours)
   - Read [ARCHITECTURE.md](ARCHITECTURE.md)
   - Run unit tests
   - Explore source code structure

3. **Day 2 Morning** (1–2 hours)
   - Read [API_REFERENCE.md](API_REFERENCE.md)
   - Play with WebSocket commands via test client
   - Understand data flow

4. **Day 2 Afternoon** (2–3 hours)
   - Read [PATTERNS.md](PATTERNS.md)
   - Add a new pattern
   - Write tests for it

5. **Day 3+** (ongoing)
   - Contribute fixes and features
   - Review pull requests
   - Share patterns with the community

---

## 🏁 Ready to Start?

**New to the project?**  
→ Open [QUICKSTART.md](QUICKSTART.md) and follow the 5-minute overview

**Want to understand the system?**  
→ Read [ARCHITECTURE.md](ARCHITECTURE.md)

**Need API details?**  
→ Reference [API_REFERENCE.md](API_REFERENCE.md)

**Contributing a feature?**  
→ Check [QUICKSTART.md § Common Tasks](QUICKSTART.md#common-tasks)

---

**Last Updated**: 2026-12-08  
**Documentation Version**: 1.0  
**Firmware Version**: 1.0+
