# CatLaserToy — Architecture & System Design

## Project Overview

**CatLaserToy** is an ESP32-based laser toy controller that uses two servo motors to move a laser pointer in programmable patterns. The system is designed to entertain cats (specifically Bella) with configurable motion patterns, boundary tracking, and remote control via WiFi.

- **Target Hardware**: ESP32 microcontroller
- **Actuators**: 2 servo motors (X/Y axes) + laser diode
- **Control Interface**: Web UI with WebSocket communication
- **Network**: WiFi with mDNS hostname support

---

## High-Level Architecture

The system is organized into **three cooperating layers**:

```
┌────────────────────────────────────────────────────────┐
│                     Web UI Layer                       │
│              (web/index.html + WebSocket)              │
└──────────────────────┬─────────────────────────────────┘
                       │ JSON WebSocket Messages
┌──────────────────────▼─────────────────────────────────┐
│              Application Layer (CatLaserToy.ino)       │
│      WebSocket handlers, pattern sequencing, storage   │
└──────────────────────┬─────────────────────────────────┘
                       │
        ┌──────────────┼──────────────┐
        │              │              │
┌───────▼──────┐ ┌────▼────────┐ ┌──▼──────────────┐
│   Planning   │ │  Execution  │ │    Hardware     │
│   Layer      │ │   Layer     │ │   Layer         │
└──────────────┘ └─────────────┘ └─────────────────┘
```

---

## Layer 1: Planning Layer

**Responsible for**: Generating normalized motion paths that map to physical servo coordinates.

### Key Components

#### **Geometry.h/cpp** — Coordinate Space & Transformations
- **Point**: Basic 2D point (x, y) in servo coordinates (0–180°)
- **Rectangle**: Axis-aligned rectangular boundary
- **Quadrilateral**: 4-point boundary defining the laser movement area
- **Functions**:
  - Point interpolation and distance calculations
  - Boundary containment checks
  - Coordinate transformation between spaces

#### **PatternGenerator.h/cpp** — Motion Path Generation
Base class for all pattern types. Each pattern generates a sequence of **NormalizedPoint** values (u, v ∈ [0, 1]).

**Available Patterns**:
1. **ZigzagPattern** — Back-and-forth lines (configurable line count)
2. **SpiralPattern** — Spiral from center outward (configurable coils & layers)
3. **Figure8Pattern** — Smooth figure-8 loops
4. **RandomWalkPattern** — Stochastic random movement
5. **PerimeterPattern** — Traces the boundary edges

**Pattern Interface**:
```cpp
class PatternGenerator {
    virtual void generatePoints(std::vector<NormalizedPoint>& points) = 0;
};
```

#### **MotionPlanner.h/cpp** — Normalized → Physical Coordinate Mapping
- Stores the 4-point boundary (from EEPROM)
- Uses **bilinear interpolation** to map normalized [0,1] coordinates to servo coordinates
- Validates patterns stay within boundary
- Exposes pattern access via public methods

**Key Method**:
```cpp
Point mapNormalizedToPhysical(const NormalizedPoint& normalized);
```

---

## Layer 2: Execution Layer

**Responsible for**: Queuing motion commands and executing them on the hardware.

### Key Components

#### **MotionExecutor.h/cpp** — Command Queue & Sequencing
- Maintains a non-blocking queue of **MotionCommand** objects (max ~200 commands)
- Executes commands in sequence, pulling timing from each command
- Supports:
  - **Immediate moves**: Direct servo positioning
  - **Emergency stop**: Clears queue and stops laser
  - **Pause/resume**: Queue manipulation

**Key Methods**:
```cpp
void queueMove(float x, float y, unsigned long durationMs, bool laserOn);
void update();  // Called every iteration to process queue
void emergencyStop();
```

#### **ServoController.h/cpp** — Hardware PWM Control
- Manages PWM pins for X servo, Y servo, and laser output
- **Important**: Laser logic is **inverted** — HIGH = OFF, LOW = ON
- Applies servo limits (min/max angles)
- Provides non-blocking position updates

**Key Methods**:
```cpp
void setServoX(int angle);
void setServoY(int angle);
void setLaser(bool on);  // Note: inverted logic
void setLimits(int xMin, int xMax, int yMin, int yMax);
```

---

## Layer 3: Hardware & Storage Layer

### Key Components

#### **StorageManager.h/cpp** — EEPROM Boundary Persistence
- Stores 4 corner points that define the laser movement boundary
- Uses validation flag `0xDEADBEEF` to detect uninitialized EEPROM
- Provides load/save operations for boundary points

**Data Structure**:
```cpp
struct StorageData {
    uint32_t validationFlag;      // 0xDEADBEEF = valid
    Point corners[4];              // TL, TR, BR, BL
};
```

#### **Button.h/cpp** — Input Debouncing
- Debounced button reading
- Supports press/release events
- Used for manual activation/deactivation

#### **WebInterface.h** — Embedded Web UI
- Compiled HTML/CSS/JavaScript served by the ESP32
- Generated from `web/index.html` (must be manually converted and embedded)
- Communicates via WebSocket to CatLaserToy.ino

---

## Application Layer: Main Sketch

### File: **CatLaserToy.ino**

#### Setup Phase
1. Initialize serial communication
2. Load stored boundary points from EEPROM
3. Initialize servo controller
4. Connect to WiFi (SSID: "WeLoveBella")
5. Start web server and WebSocket listener
6. Set up mDNS hostname ("cattoy" by default)

#### Main Loop
1. Check for button presses (manual activation)
2. Update motion executor (process queued commands)
3. Apply safety timeouts (5-minute laser auto-off)
4. Poll WebSocket for new commands
5. Update status displays

#### WebSocket Command Handlers
Processes incoming JSON commands:

```json
// Manual movement
{ "type": "move", "x": 0.5, "y": 0.25 }

// Pattern control
{ "type": "zigzag-pattern", "lines": 5 }
{ "type": "spiral-pattern", "coils": 3 }
{ "type": "figure8-pattern" }
{ "type": "random-pattern", "speed": 0.8 }
{ "type": "perimeter-pattern" }

// Setup mode
{ "type": "enter-setup" }
{ "type": "store-point" }  // Stores current pointer position

// Control
{ "type": "stop-pattern" }
{ "type": "emergency-stop" }

// Status
{ "type": "get-status" }
```

---

## Coordinate Systems

### 1. **Normalized Coordinates** [0, 1]
- Used by all pattern generators
- Platform-independent
- Maps directly via bilinear interpolation

### 2. **Servo Coordinates** [0, 180]
- Physical servo angle range
- After mapping by MotionPlanner
- Hardware limits: typically 0–180°

### 3. **Screen Coordinates** (Web UI)
- Used in setup mode for pointer positioning
- Varies with device screen size
- Converted to normalized in JavaScript

---

## Safety Features

1. **Motion Queue Limits**: Max ~200 commands prevents memory overflow
2. **Laser Timeout**: Auto-disable after ~5 minutes of continuous operation
3. **Emergency Stop**: Clears entire queue and immediately stops laser
4. **Boundary Enforcement**: All patterns validated to stay within 4-point boundary
5. **Input Validation**: WebSocket commands sanitized before processing

---

## Data Flow: Pattern Execution Example

```
1. User clicks "Spiral" button in web UI
   ↓
2. WebSocket sends: { "type": "spiral-pattern", "coils": 3 }
   ↓
3. CatLaserToy.ino receives command
   - Looks up SpiralPattern from MotionPlanner
   - Calls generatePoints() → vector of NormalizedPoint
   ↓
4. MotionPlanner maps normalized → physical coordinates
   - Applies bilinear interpolation to boundary
   ↓
5. MotionExecutor queues MotionCommand objects
   - Each with (x, y, duration, laserOn)
   ↓
6. Main loop calls motionExecutor.update()
   - Fetches next command from queue
   - Calls servoController.setServoX/Y()
   - Updates servo PWM pins
   ↓
7. Servos physically move
   - Laser traces pattern
   ↓
8. Queue depletes → pattern complete
   - WebSocket sends: "pattern-complete"
   - Web UI re-enables buttons
```

---

## Module Dependencies

```
CatLaserToy.ino (main)
├── Geometry.h          (Point, Rectangle, Quadrilateral)
├── StorageManager.h    (EEPROM boundary storage)
├── MotionPlanner.h     (Pattern access + coordinate mapping)
│   ├── PatternGenerator.h (Base pattern class)
│   │   ├── ZigzagPattern
│   │   ├── SpiralPattern
│   │   ├── Figure8Pattern
│   │   ├── RandomWalkPattern
│   │   └── PerimeterPattern
│   └── Geometry.h      (Quadrilateral for boundary)
├── MotionExecutor.h    (Command queue & sequencing)
│   └── ServoController.h (Hardware PWM)
├── Button.h            (Button input debouncing)
├── WebInterface.h      (Embedded HTML/CSS/JS)
└── WiFi libraries      (AsyncWebServer, ESPmDNS)
```

---

## Configuration & Customization

### WiFi Credentials
Edit in **CatLaserToy.ino** (lines ~15–16):
```cpp
const char* ssid = "WeLoveBella";
const char* password = "BellaIsTheBest";
const char* hostname = "cattoy";  // mDNS name
```

### Hardware Pin Assignments
Edit in **CatLaserToy.ino** (line ~34):
```cpp
ServoController servoController(16, 17, 4);  // X, Y, laser pins
const int buttonPin = 18;
const int pirPin = 19;
```

### Servo Limits
Default range is 0–180°, adjustable via:
```cpp
servoController.setLimits(0, 180, 0, 180);
```

### Boundary Setup
1. Connect to `http://cattoy.local`
2. Enter setup mode
3. Use pointer to set 4 corners (top-left, top-right, bottom-right, bottom-left)
4. Save boundary to EEPROM

---

## Testing Strategy

See [TESTING.md](TESTING.md) for detailed testing approach.

**Quick Summary**:
- **Unit Tests**: Geometry, pattern generation, motion planning (no hardware)
- **Integration Tests**: Full motion system with MockServoController
- **Hardware Tests**: On-device validation with real servos

**Run Tests** (Windows PowerShell):
```powershell
cd tests
.\build_and_run.ps1
```

---

## Build & Deployment

### Prerequisites
- Arduino IDE or `arduino-cli`
- ESP32 board package installed
- Python 3 (for web UI conversion tool)

### Compile & Upload
```bash
# Using arduino-cli
arduino-cli compile --fqbn esp32:esp32:esp32 .
arduino-cli upload -p /dev/ttyUSB0 --fqbn esp32:esp32:esp32 .

# Or via Arduino IDE
# File → Upload
```

### Web UI Update Workflow
1. Edit `web/index.html`
2. Convert HTML → C++ string (embedded in WebInterface.h)
3. Recompile and upload
4. Access at `http://cattoy.local`

---

## Future Enhancements

- [ ] Pattern library expansion (circles, sine waves, etc.)
- [ ] Remote camera feedback for position verification
- [ ] Mobile app with app-specific UI
- [ ] Pattern recording and playback
- [ ] Intensity control for laser brightness
- [ ] Multi-day scheduling via WiFi time sync
- [ ] Motion analytics and historical data

---

## Troubleshooting Quick Links

- **WiFi won't connect**: Check SSID/password in CatLaserToy.ino; verify router is 2.4GHz
- **Hostname not resolving**: Ensure device supports mDNS; try IP address directly
- **Servos not moving**: Check pin assignments; verify PWM signals with oscilloscope
- **Laser always on/off**: Check inverted logic in ServoController.cpp
- **Boundary errors**: Re-enter setup mode and recapture 4 corners
- **WebSocket disconnects**: Ensure web server is running; check firewall rules

---

## Related Documentation

- [PATTERNS.md](PATTERNS.md) — Pattern implementation details
- [NETWORK.md](NETWORK.md) — WiFi and mDNS setup
- [TESTING.md](TESTING.md) — Comprehensive testing guide
- [TESTING_SETUP.md](TESTING_SETUP.md) — Hardware test harness setup
