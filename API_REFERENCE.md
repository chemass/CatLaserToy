# CatLaserToy API Reference

Complete reference for the WebSocket API and internal C++ interfaces.

---

## WebSocket API (Client ↔ ESP32)

### Base Protocol
- **URL**: `ws://cattoy.local/ws` (or `ws://<ip>/ws`)
- **Message Format**: JSON
- **Connection Type**: Persistent WebSocket
- **Response Latency**: < 100ms typical

### Message Categories

---

## 1. Motion Control Messages

### Manual Move
Direct positioning of the laser pointer.

**Request**:
```json
{
  "type": "move",
  "x": 0.5,
  "y": 0.25,
  "laser": true
}
```

**Parameters**:
- `x` (float, 0.0–1.0): Normalized X position [required]
- `y` (float, 0.0–1.0): Normalized Y position [required]
- `laser` (bool): Laser on/off [optional, default: false]

**Response**:
```json
{ "status": "moved", "x": 0.5, "y": 0.25 }
```

**Example** (cURL):
```bash
ws_send '{"type":"move","x":0.5,"y":0.5,"laser":true}'
```

---

## 2. Pattern Control Messages

### Start Pattern: Zigzag

**Request**:
```json
{
  "type": "zigzag-pattern",
  "lines": 5,
  "speed": 1.0
}
```

**Parameters**:
- `lines` (int, 1–20): Number of horizontal/vertical zigzag lines [optional, default: 5]
- `speed` (float, 0.1–2.0): Relative speed multiplier [optional, default: 1.0]

**Response**:
```json
{ "status": "pattern-started", "pattern": "zigzag" }
```

---

### Start Pattern: Spiral

**Request**:
```json
{
  "type": "spiral-pattern",
  "coils": 3,
  "speed": 1.0
}
```

**Parameters**:
- `coils` (int, 1–10): Number of spiral coils [optional, default: 3]
- `speed` (float, 0.1–2.0): Relative speed multiplier [optional, default: 1.0]

**Response**:
```json
{ "status": "pattern-started", "pattern": "spiral" }
```

---

### Start Pattern: Figure-8

**Request**:
```json
{
  "type": "figure8-pattern",
  "speed": 1.0
}
```

**Parameters**:
- `speed` (float, 0.1–2.0): Relative speed multiplier [optional, default: 1.0]

**Response**:
```json
{ "status": "pattern-started", "pattern": "figure8" }
```

---

### Start Pattern: Random Walk

**Request**:
```json
{
  "type": "random-pattern",
  "speed": 1.0
}
```

**Parameters**:
- `speed` (float, 0.1–2.0): Relative speed multiplier [optional, default: 1.0]

**Response**:
```json
{ "status": "pattern-started", "pattern": "random" }
```

---

### Start Pattern: Perimeter

**Request**:
```json
{
  "type": "perimeter-pattern",
  "speed": 1.0
}
```

**Parameters**:
- `speed` (float, 0.1–2.0): Relative speed multiplier [optional, default: 1.0]

**Response**:
```json
{ "status": "pattern-started", "pattern": "perimeter" }
```

---

### Stop Pattern

**Request**:
```json
{ "type": "stop-pattern" }
```

**Response**:
```json
{ "status": "pattern-stopped" }
```

**Behavior**: Stops current pattern gracefully (waits for queue to empty).

---

### Emergency Stop

**Request**:
```json
{ "type": "emergency-stop" }
```

**Response**:
```json
{ "status": "emergency-stopped" }
```

**Behavior**: 
- Immediately clears entire motion queue
- Turns laser OFF
- Returns to last known position
- Cannot be interrupted

---

## 3. Setup Mode Messages

### Enter Setup Mode

**Request**:
```json
{ "type": "enter-setup" }
```

**Response**:
```json
{ "status": "setup-entered" }
```

**Behavior**:
- Disables all patterns
- Accepts pointer position updates
- Ready to store corner points

---

### Store Corner Point

**Request**:
```json
{
  "type": "store-point",
  "index": 0,
  "x": 0.1,
  "y": 0.1
}
```

**Parameters**:
- `index` (int, 0–3): Corner index [optional, auto-increments if omitted]
  - 0 = Top-left
  - 1 = Top-right
  - 2 = Bottom-right
  - 3 = Bottom-left
- `x` (float, 0.0–1.0): Normalized X position [optional, uses last UI position]
- `y` (float, 0.0–1.0): Normalized Y position [optional, uses last UI position]

**Response**:
```json
{
  "status": "point-stored",
  "index": 0,
  "totalPoints": 1
}
```

---

### Exit Setup Mode / Save Boundary

**Request**:
```json
{ "type": "exit-setup" }
```

**Response**:
```json
{
  "status": "boundary-saved",
  "points": [
    {"x": 10, "y": 20},
    {"x": 170, "y": 25},
    {"x": 165, "y": 170},
    {"x": 15, "y": 165}
  ]
}
```

**Behavior**:
- Saves all 4 corner points to EEPROM
- Writes validation flag `0xDEADBEEF`
- Exits setup mode
- Enables pattern controls

---

## 4. Status & Query Messages

### Get Status

**Request**:
```json
{ "type": "get-status" }
```

**Response**:
```json
{
  "status": "ready",
  "laserActive": false,
  "patternActive": false,
  "currentPattern": null,
  "boundaryStored": true,
  "inSetupMode": false,
  "queueSize": 0,
  "uptime": 3600000,
  "ipAddress": "192.168.1.100",
  "hostname": "cattoy"
}
```

---

### Get Boundary

**Request**:
```json
{ "type": "get-boundary" }
```

**Response**:
```json
{
  "status": "boundary",
  "points": [
    {"x": 10, "y": 20},
    {"x": 170, "y": 25},
    {"x": 165, "y": 170},
    {"x": 15, "y": 165}
  ],
  "isValid": true
}
```

---

### Update Pointer Position (UI Tracking)

**Request**:
```json
{
  "type": "pointer-moved",
  "x": 0.45,
  "y": 0.55
}
```

**Parameters**:
- `x` (float, 0.0–1.0): Normalized X position from UI
- `y` (float, 0.0–1.0): Normalized Y position from UI

**Response**:
```json
{ "status": "pointer-updated" }
```

**Behavior**: Used during setup mode to track UI crosshair position.

---

## Server-Initiated Messages

The ESP32 may send these messages without a request:

### Pattern Complete

**Message**:
```json
{ "type": "pattern-complete", "pattern": "zigzag" }
```

**When**: Sent when a pattern finishes naturally.

---

### Pattern Stopped

**Message**:
```json
{ "type": "pattern-stopped" }
```

**When**: Sent when user clicks stop or emergency-stop is triggered.

---

### Status Update (Periodic)

**Message**:
```json
{
  "type": "status-update",
  "laserActive": false,
  "patternActive": false,
  "queueSize": 0
}
```

**When**: Sent every 1 second to keep UI synchronized.

---

### Connection Acknowledgment

**Message**:
```json
{
  "type": "connected",
  "firmware": "1.0.0",
  "hostname": "cattoy",
  "ipAddress": "192.168.1.100"
}
```

**When**: Sent immediately when WebSocket connection is established.

---

## Error Responses

### Generic Error

**Message**:
```json
{
  "status": "error",
  "code": "INVALID_JSON",
  "message": "Failed to parse JSON message"
}
```

**Common Error Codes**:
- `INVALID_JSON` — Malformed JSON received
- `UNKNOWN_TYPE` — Unrecognized message type
- `INVALID_PARAM` — Parameter out of valid range
- `BOUNDARY_NOT_SET` — Tried pattern without boundary
- `QUEUE_FULL` — Motion queue at capacity
- `PATTERN_RUNNING` — Attempted to start pattern while one is active

---

## C++ Internal APIs

### Geometry.h

#### Point Class
```cpp
struct Point {
    float x, y;
    
    // Constructors
    Point();
    Point(float x, float y);
    
    // Operations
    float distance(const Point& other) const;
    Point operator+(const Point& other) const;
    Point operator*(float scale) const;
    bool operator==(const Point& other) const;
};
```

#### Quadrilateral Class
```cpp
class Quadrilateral {
public:
    Quadrilateral(const Point& tl, const Point& tr, 
                  const Point& br, const Point& bl);
    
    // Coordinate mapping
    Point interpolate(float u, float v) const;
    bool contains(const Point& p) const;
    
    // Accessors
    Point getCorner(int index) const;  // 0=TL, 1=TR, 2=BR, 3=BL
};
```

---

### PatternGenerator.h

#### Base Pattern Class
```cpp
struct NormalizedPoint {
    float u, v;  // Normalized coordinates [0, 1]
};

class PatternGenerator {
public:
    virtual ~PatternGenerator() = default;
    virtual void generatePoints(std::vector<NormalizedPoint>& points) = 0;
};
```

#### Concrete Patterns
```cpp
class ZigzagPattern : public PatternGenerator {
public:
    int lines = 5;
    void generatePoints(std::vector<NormalizedPoint>& points) override;
};

class SpiralPattern : public PatternGenerator {
public:
    int coils = 3;
    void generatePoints(std::vector<NormalizedPoint>& points) override;
};

class Figure8Pattern : public PatternGenerator {
public:
    void generatePoints(std::vector<NormalizedPoint>& points) override;
};

class RandomWalkPattern : public PatternGenerator {
public:
    float speed = 1.0;
    void generatePoints(std::vector<NormalizedPoint>& points) override;
};

class PerimeterPattern : public PatternGenerator {
public:
    void generatePoints(std::vector<NormalizedPoint>& points) override;
};
```

---

### MotionPlanner.h

```cpp
class MotionPlanner {
public:
    // Coordinate mapping
    Point mapNormalizedToPhysical(const NormalizedPoint& normalized);
    
    // Pattern access
    PatternGenerator* getPattern(const String& patternType);
    
    // Boundary management
    void setBoundary(const Quadrilateral& boundary);
    Quadrilateral getBoundary() const;
    
    // Validation
    bool isBoundaryValid() const;
};
```

---

### MotionExecutor.h

```cpp
struct MotionCommand {
    int x, y;              // Servo angles (0-180)
    unsigned long durationMs;
    bool laserOn;
};

class MotionExecutor {
public:
    MotionExecutor(ServoController& servo);
    
    // Queue management
    void queueMove(int x, int y, unsigned long durationMs, bool laserOn);
    bool queueMove(float normX, float normY, unsigned long durationMs, 
                   bool laserOn, const MotionPlanner& planner);
    
    // Execution
    void update();  // Call every loop iteration
    
    // Control
    void emergencyStop();
    void pauseQueue();
    void resumeQueue();
    
    // Status
    int getQueueSize() const;
    bool isQueueEmpty() const;
};
```

---

### ServoController.h

```cpp
class ServoController {
public:
    ServoController(int pinX, int pinY, int pinLaser);
    
    // Initialization
    void begin();
    
    // Servo control
    void setServoX(int angle);  // 0-180
    void setServoY(int angle);  // 0-180
    void setLaser(bool on);     // Note: HIGH = off, LOW = on (inverted)
    
    // Limits
    void setLimits(int xMin, int xMax, int yMin, int yMax);
    
    // Status
    int getServoX() const;
    int getServoY() const;
    bool getLaser() const;
};
```

---

### StorageManager.h

```cpp
class StorageManager {
public:
    static const int MAX_POINTS = 4;
    
    // Initialization
    void begin();
    
    // Storage operations
    bool savePoints(const Point points[MAX_POINTS]);
    bool loadPoints(Point points[MAX_POINTS]);
    
    // Validation
    bool isValid() const;
    void clearStorage();
};
```

---

## Example Workflows

### Complete Pattern Execution

```json
// 1. Client: Request zigzag pattern
{
  "type": "zigzag-pattern",
  "lines": 3,
  "speed": 1.0
}

// 2. Server: Acknowledge
{
  "status": "pattern-started",
  "pattern": "zigzag"
}

// ... (servo movements occur) ...

// 3. Server: Pattern complete (sent when finished)
{
  "type": "pattern-complete",
  "pattern": "zigzag"
}
```

---

### Complete Boundary Setup

```json
// 1. Enter setup
{ "type": "enter-setup" }
// → { "status": "setup-entered" }

// 2. Move pointer, store top-left
{ "type": "pointer-moved", "x": 0.1, "y": 0.1 }
{ "type": "store-point" }
// → { "status": "point-stored", "index": 0, "totalPoints": 1 }

// 3. Move pointer, store top-right
{ "type": "pointer-moved", "x": 0.9, "y": 0.1 }
{ "type": "store-point" }
// → { "status": "point-stored", "index": 1, "totalPoints": 2 }

// 4. Move pointer, store bottom-right
{ "type": "pointer-moved", "x": 0.9, "y": 0.9 }
{ "type": "store-point" }
// → { "status": "point-stored", "index": 2, "totalPoints": 3 }

// 5. Move pointer, store bottom-left
{ "type": "pointer-moved", "x": 0.1, "y": 0.9 }
{ "type": "store-point" }
// → { "status": "point-stored", "index": 3, "totalPoints": 4 }

// 6. Exit setup and save
{ "type": "exit-setup" }
// → { "status": "boundary-saved", "points": [...] }
```

---

## Rate Limiting & Performance

- **WebSocket Message Rate**: Up to 100 msg/sec
- **Motion Queue Depth**: ~200 commands max
- **Pattern Generation Time**: < 50ms
- **Servo Response Time**: 20ms typical
- **Command Latency**: 10–50ms from WebSocket to servo

---

## Backward Compatibility

Current API version: **1.0**

Reserved for future versions:
```json
{ "version": "1.0", "type": "move", ... }
```

---

## See Also

- [ARCHITECTURE.md](ARCHITECTURE.md) — System design overview
- [PATTERNS.md](PATTERNS.md) — Pattern implementation details
