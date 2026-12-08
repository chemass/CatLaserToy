# CatLaserToy Developer Quick Start

Fast-track guide for developers to understand and contribute to the project.

---

## 5-Minute Overview

**What is this?**
- ESP32-based laser toy that traces patterns using two servos
- Controlled via WiFi web interface
- Patterns generated procedurally and mapped to boundary points

**Three-layer architecture:**
1. **Planning** (PatternGenerator → MotionPlanner): Generate normalized paths
2. **Execution** (MotionExecutor): Queue and sequence motor commands
3. **Hardware** (ServoController): Send PWM to servos and laser

**Main files to know:**
- `CatLaserToy.ino` — ESP32 application entry point
- `PatternGenerator.h/cpp` — All pattern types live here
- `MotionPlanner.h/cpp` — Maps normalized [0,1] coords to servo angles
- `ServoController.h/cpp` — Sends PWM to hardware
- `web/index.html` → `WebInterface.h` — Web UI

---

## Development Setup

### Prerequisites
- Arduino IDE or `arduino-cli`
- ESP32 board package
- Python 3 (optional, for web UI conversion)
- PowerShell or Bash for test scripts

### Clone & Open
```bash
git clone https://github.com/chemass/CatLaserToy.git
cd CatLaserToy
# Open CatLaserToy.ino in Arduino IDE
```

### Configure WiFi
Edit `CatLaserToy.ino` around line 15:
```cpp
const char* ssid = "YourWiFiName";
const char* password = "YourPassword";
const char* hostname = "cattoy";
```

### Compile & Upload
**Arduino IDE:**
- Select Board: ESP32 → ESP32
- Select Port: (your USB device)
- Click Upload

**Command Line (arduino-cli):**
```bash
arduino-cli compile --fqbn esp32:esp32:esp32 .
arduino-cli upload -p /dev/ttyUSB0 --fqbn esp32:esp32:esp32 .
```

### Verify Connection
1. Open serial monitor at 115200 baud
2. Look for: `Connected to WiFi` and `mDNS responder started`
3. Open browser to `http://cattoy.local`

---

## Running Tests

### Unit Tests (No Hardware Required)

**Windows (PowerShell):**
```powershell
cd tests
.\build_and_run.ps1
```

**Linux/Mac:**
```bash
cd tests
make test
```

What gets tested:
- Geometry transformations
- All pattern generation
- Coordinate mapping
- Motion queue logic

---

## Common Tasks

### Add a New Pattern

**Step 1:** Create pattern class in `PatternGenerator.h`
```cpp
class MyCustomPattern : public PatternGenerator {
public:
    int speed = 1;  // Add configurable parameters
    
    void generatePoints(std::vector<NormalizedPoint>& points) override {
        // Generate normalized points [0, 1]
        // Example: points.push_back({0.5f, 0.5f});
    }
};
```

**Step 2:** Register in `MotionPlanner.cpp`
```cpp
PatternGenerator* MotionPlanner::getPattern(const String& patternType) {
    if (patternType == "my-pattern") {
        static MyCustomPattern pattern;
        return &pattern;
    }
    // ... other patterns
}
```

**Step 3:** Add WebSocket handler in `CatLaserToy.ino`
```cpp
if (doc["type"] == "my-pattern") {
    // Queue the pattern
    queuePattern("my-pattern");
}
```

**Step 4:** Add UI button in `web/index.html`
```html
<button id="myPatternBtn" class="pattern-button">My Pattern</button>
```

Add JavaScript:
```javascript
document.getElementById('myPatternBtn').addEventListener('click', () => {
    sendCommand({ type: 'my-pattern', speed: 1.0 });
});
```

**Step 5:** Embed HTML into firmware
- Convert `web/index.html` → `WebInterface.h` 
- Recompile and upload

---

### Fix a Bug

1. **Identify Layer:**
   - Pattern generation? → Check `PatternGenerator.cpp`
   - Coordinate mapping? → Check `MotionPlanner.cpp`
   - Servo movement? → Check `ServoController.cpp`
   - Web UI? → Check `web/index.html`

2. **Write Test First** (if possible)
   ```cpp
   TEST_CASE("Bug fix verification") {
       // Test code that would fail before fix
       CHECK(expectedBehavior);
   }
   ```

3. **Run Tests**
   ```powershell
   cd tests
   .\build_and_run.ps1
   ```

4. **Test on Device**
   - Upload to ESP32
   - Verify fix via web UI or serial monitor

---

### Change Hardware Pins

Edit `CatLaserToy.ino` around line 34:
```cpp
ServoController servoController(16, 17, 4);  // X, Y, laser pins
const int buttonPin = 18;
const int pirPin = 19;
```

Then recompile and upload.

**Pin Reference:**
- GPIO 16 → Servo X (PWM)
- GPIO 17 → Servo Y (PWM)
- GPIO 4 → Laser (inverted: HIGH = OFF)
- GPIO 18 → Button input
- GPIO 19 → PIR motion sensor

---

### Update Web UI

1. Edit `web/index.html`
2. Test locally in browser (open file directly)
3. Convert to embedded format:
   ```bash
   # Manual: Copy HTML into WebInterface.h as C++ string
   # Or use a conversion tool (if available)
   ```
4. Recompile: `CatLaserToy.ino` now serves updated UI
5. Upload to ESP32
6. Access at `http://cattoy.local`

---

## Code Organization

```
CatLaserToy/
├── CatLaserToy.ino             # Main sketch
├── ARCHITECTURE.md              # System design (THIS FILE)
├── API_REFERENCE.md             # Complete API spec
├── PATTERNS.md                  # Pattern docs
├── NETWORK.md                   # WiFi/mDNS setup
├── TESTING.md                   # Test strategy
├── 
├── Core Headers (.h) & Implementations (.cpp)
├── Geometry.h/cpp               # Point, Rectangle, Quadrilateral
├── PatternGenerator.h/cpp       # All pattern types
├── MotionPlanner.h/cpp          # Coordinate mapping
├── MotionExecutor.h/cpp         # Command queue
├── ServoController.h/cpp        # PWM hardware control
├── StorageManager.h/cpp         # EEPROM boundary storage
├── Button.h/cpp                 # Debounced button input
├── WebInterface.h               # Embedded HTML/CSS/JS
├── 
├── web/
│   └── index.html               # Web UI source (edit this)
├── 
├── tests/
│   ├── doctest.h                # Lightweight test framework
│   ├── test_geometry.cpp        # Geometry tests
│   ├── test_patterns.cpp        # Pattern generation tests
│   ├── test_motion_system.cpp   # Integration tests
│   ├── MockServoController.h    # Hardware mock
│   ├── build_and_run.ps1        # Windows test runner
│   ├── run_tests.sh             # Unix test runner
│   └── Makefile                 # Test build config
├── 
└── bin/
    └── arduino-cli              # Offline Arduino build tool
```

---

## Key Design Patterns

### 1. Normalized Coordinates
All patterns output [0, 1] coordinates. Mapping to physical servos happens in `MotionPlanner`.

**Why?** Platform independence — patterns work with any boundary shape.

```cpp
// Pattern outputs this
points.push_back({0.5f, 0.5f});  // Normalized

// MotionPlanner maps it to this
Point physical = planner.mapNormalizedToPhysical({0.5f, 0.5f});  // Servo angles
```

### 2. Command Queue
All motion goes through a queue. This prevents blocking and allows safe stop.

**Queue depth:** ~200 commands (each is a move + duration)

```cpp
// Generate pattern
pattern.generatePoints(points);

// Queue each point as a command
for (auto& pt : points) {
    executor.queueMove(pt.u, pt.v, 50, true);  // 50ms per point
}

// Main loop executes queue
void loop() {
    executor.update();  // Process one command
}
```

### 3. Inverted Laser Logic
**IMPORTANT:** Laser pin is inverted: HIGH = OFF, LOW = ON

```cpp
// In ServoController.cpp
void ServoController::setLaser(bool on) {
    // Inverted logic!
    digitalWrite(laserPin, on ? LOW : HIGH);
}
```

This matches typical relay/transistor behavior.

---

## Common Mistakes

| Mistake | Fix |
|---------|-----|
| Forgot that laser logic is inverted | Remember: `HIGH = OFF`, `LOW = ON` |
| Pattern coordinates out of [0, 1] | Add `CHECK(pt.u >= 0 && pt.u <= 1)` to tests |
| Servo angles outside [0, 180] | MotionPlanner maps normalized → angles |
| WebSocket message malformed | Use online JSON validator |
| Patterns don't appear in UI | Remember to convert `web/index.html` → `WebInterface.h` |
| WiFi won't connect | Check SSID/password; ensure 2.4GHz network |
| Hostname unreachable | Try IP address; check mDNS support |

---

## Debug Tips

### View Serial Output
```
Arduino IDE → Tools → Serial Monitor (115200 baud)
```

Look for:
- Startup messages
- WebSocket commands received
- Pattern generation progress
- Error codes

### Check Queue Size
Add to `loop()`:
```cpp
Serial.print("Queue: "); Serial.println(motionExecutor.getQueueSize());
```

### Verify Servo Movement
Use an oscilloscope to check PWM:
- GPIO 16 (X servo): ~1.0–2.0ms pulse width for 0–180°
- GPIO 17 (Y servo): same as X
- GPIO 4 (laser): 0V = on, 3.3V = off

### Test Pattern Offline
Build and run unit tests:
```powershell
cd tests
.\build_and_run.ps1
```

No hardware needed — patterns work in pure C++.

---

## Contributing Workflow

1. **Fork & Clone** the repository
2. **Create feature branch**: `git checkout -b feature/my-feature`
3. **Write tests** for new functionality
4. **Implement code** to pass tests
5. **Run full test suite**: `.\tests\build_and_run.ps1`
6. **Test on device** if possible
7. **Commit** with descriptive message
8. **Push** and create a Pull Request

---

## Resources

- [ARCHITECTURE.md](ARCHITECTURE.md) — Full system design
- [API_REFERENCE.md](API_REFERENCE.md) — Complete API specification
- [TESTING.md](TESTING.md) — Testing strategy & examples
- [ESP32 Arduino Docs](https://docs.espressif.com/projects/arduino-esp32/en/latest/)
- [WebSocket Protocol](https://tools.ietf.org/html/rfc6455)

---

## Got Stuck?

**Problem**: Compilation error  
**Solution**: 
1. Verify ESP32 board is installed (Tools → Boards Manager)
2. Check all #include paths are correct
3. Ensure Arduino IDE recognizes .h and .cpp files

**Problem**: Device won't connect to WiFi  
**Solution**:
1. Check SSID/password in `CatLaserToy.ino`
2. Ensure router broadcasts 2.4GHz (not 5GHz only)
3. Watch serial monitor for connection attempts

**Problem**: Servos don't move  
**Solution**:
1. Verify GPIO pins are correct (line 34 of `CatLaserToy.ino`)
2. Check servo power supply (5V, adequate current)
3. Test with direct PWM command via serial

**Problem**: Patterns seem wrong  
**Solution**:
1. Run unit tests: `.\tests\build_and_run.ps1`
2. Check normalized coordinates stay in [0, 1]
3. Verify boundary is properly stored and loaded

---

## Next Steps

- Read [ARCHITECTURE.md](ARCHITECTURE.md) for deep dive into system design
- Explore [API_REFERENCE.md](API_REFERENCE.md) for all WebSocket commands
- Try adding your own pattern to `PatternGenerator.h/cpp`
- Run tests and explore the test suite to understand existing code
