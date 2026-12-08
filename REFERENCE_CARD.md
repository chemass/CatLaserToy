# CatLaserToy Documentation Reference Card

**Quick reference for finding the right documentation.**

## 🎯 Find What You Need

### I Want To...

| Goal | Document | Section | Time |
|------|----------|---------|------|
| **Understand what this is** | README.md | — | 2 min |
| **Get started quickly** | QUICKSTART.md | — | 5 min |
| **Find any documentation** | DOCUMENTATION.md | — | 2 min |
| **Set up my development environment** | QUICKSTART.md | Development Setup | 10 min |
| **Understand the architecture** | ARCHITECTURE.md | High-Level Architecture | 20 min |
| **Look up an API call** | API_REFERENCE.md | WebSocket API | 1 min |
| **Write a C++ function** | API_REFERENCE.md | C++ Internal APIs | 2 min |
| **Add a new pattern** | QUICKSTART.md | Add a New Pattern | 15 min |
| **Fix a bug** | QUICKSTART.md | Fix a Bug | 20 min |
| **Contribute to the project** | CONTRIBUTING.md | — | 15 min |
| **Write a test** | TESTING.md | Writing Tests | 10 min |
| **Debug servo issues** | QUICKSTART.md | Debug Tips | varies |
| **Configure WiFi** | NETWORK.md | — | 10 min |
| **Change hardware pins** | QUICKSTART.md | Change Hardware Pins | 5 min |
| **Compile and upload firmware** | QUICKSTART.md | Compile & Upload | 10 min |
| **Understand patterns** | PATTERNS.md | — | 15 min |

---

## 📚 Documentation by Type

### Getting Started
- [README.md](README.md) — What is this project?
- [QUICKSTART.md](QUICKSTART.md) — How to get it running
- [DOCUMENTATION.md](DOCUMENTATION.md) — Where to find everything

### Understanding the System
- [ARCHITECTURE.md](ARCHITECTURE.md) — System design & layers
- [PATTERNS.md](PATTERNS.md) — Pattern implementation
- [NETWORK.md](NETWORK.md) — WiFi & network setup

### API & Reference
- [API_REFERENCE.md](API_REFERENCE.md) — All APIs (WebSocket & C++)
- [TESTING.md](TESTING.md) — Testing approach & examples
- [TESTING_SETUP.md](TESTING_SETUP.md) — Test infrastructure

### Contributing
- [CONTRIBUTING.md](CONTRIBUTING.md) — How to contribute
- [QUICKSTART.md](QUICKSTART.md) — Common development tasks

---

## 🗺️ Documentation Structure

```
DOCUMENTATION.md ← START HERE (hub & navigation)
│
├── For New Users
│   ├── README.md (what is this?)
│   ├── QUICKSTART.md (how do I use it?)
│   └── NETWORK.md (how do I connect?)
│
├── For Developers
│   ├── QUICKSTART.md (setup & tasks)
│   ├── ARCHITECTURE.md (how does it work?)
│   ├── API_REFERENCE.md (what are the APIs?)
│   └── TESTING.md (how do I test?)
│
└── For Contributors
    ├── CONTRIBUTING.md (contribution workflow)
    ├── QUICKSTART.md (common tasks)
    └── API_REFERENCE.md (API spec)
```

---

## 💡 Key Concepts Summary

### Three-Layer Architecture
- **Planning**: PatternGenerator → MotionPlanner → Geometry
- **Execution**: MotionExecutor (queues & sequences)
- **Hardware**: ServoController, StorageManager, Button

### Coordinate Systems
- **Normalized [0,1]**: Platform-independent (patterns use this)
- **Servo [0,180°]**: Hardware angles (final target)
- **Screen**: Web UI (variable)

### Important Details
- Laser logic is **inverted**: HIGH = OFF, LOW = ON
- Boundary is **4-point quadrilateral**: Stored in EEPROM
- Motion queue is **non-blocking**: Max ~200 commands
- Patterns use **bilinear interpolation**: Maps normalized → servo angles

---

## 🚀 Common Workflows

### Add a New Pattern (15 min)
1. Create pattern class in `PatternGenerator.h`
2. Register in `MotionPlanner.cpp`
3. Add WebSocket handler in `CatLaserToy.ino`
4. Add UI button in `web/index.html`
5. Convert HTML → `WebInterface.h`
6. Recompile and upload

**Detailed guide**: [QUICKSTART.md § Add a New Pattern](QUICKSTART.md#add-a-new-pattern)

### Fix a Bug (20 min)
1. Identify which layer (Planning/Execution/Hardware)
2. Write failing test
3. Fix code
4. Verify test passes
5. Test on device

**Detailed guide**: [QUICKSTART.md § Fix a Bug](QUICKSTART.md#fix-a-bug)

### Set Up for Development (10 min)
1. Clone repo
2. Configure WiFi in `CatLaserToy.ino`
3. Compile and upload to ESP32
4. Access web UI at `http://cattoy.local`

**Detailed guide**: [QUICKSTART.md § Development Setup](QUICKSTART.md#development-setup)

### Contribute a Feature
1. Create GitHub issue to discuss
2. Write tests for new code
3. Implement feature
4. Run all tests
5. Update documentation
6. Submit pull request

**Detailed guide**: [CONTRIBUTING.md § Types of Contributions](CONTRIBUTING.md#types-of-contributions)

---

## 📡 WebSocket Commands (Quick Reference)

### Movement
```json
{ "type": "move", "x": 0.5, "y": 0.25, "laser": true }
```

### Patterns
```json
{ "type": "zigzag-pattern", "lines": 5 }
{ "type": "spiral-pattern", "coils": 3 }
{ "type": "figure8-pattern" }
{ "type": "random-pattern" }
{ "type": "perimeter-pattern" }
```

### Control
```json
{ "type": "stop-pattern" }
{ "type": "emergency-stop" }
```

### Setup
```json
{ "type": "enter-setup" }
{ "type": "store-point", "x": 0.1, "y": 0.1 }
{ "type": "exit-setup" }
```

### Status
```json
{ "type": "get-status" }
{ "type": "get-boundary" }
```

**Complete reference**: [API_REFERENCE.md § WebSocket API](API_REFERENCE.md#websocket-api-client--esp32)

---

## 🧪 Testing Quick Commands

### Run All Tests (Windows)
```powershell
cd tests
.\build_and_run.ps1
```

### Run All Tests (Linux/Mac)
```bash
cd tests
make test
```

### Run Specific Test
```bash
make test_patterns  # Just pattern tests
```

**Complete guide**: [TESTING.md](TESTING.md)

---

## 🐛 Troubleshooting Quick Links

| Problem | Solution |
|---------|----------|
| WiFi won't connect | [NETWORK.md § Troubleshooting](NETWORK.md#troubleshooting) |
| Servos don't move | [QUICKSTART.md § Debug Tips](QUICKSTART.md#debug-tips) |
| Compilation error | [QUICKSTART.md § Got Stuck](QUICKSTART.md#got-stuck) |
| Hostname unreachable | [NETWORK.md § Troubleshooting](NETWORK.md#troubleshooting) |
| Pattern seems wrong | Run tests in `tests/build_and_run.ps1` |
| Laser always on/off | Check inverted logic in [ARCHITECTURE.md § Hardware Layer](ARCHITECTURE.md#layer-3-hardware--storage-layer) |

---

## ✅ Verification Checklist

Before submitting a PR:

- [ ] All tests passing: `.\tests\build_and_run.ps1`
- [ ] Code follows style guide (see [CONTRIBUTING.md § C++ Code](CONTRIBUTING.md#c-code))
- [ ] New tests written for new functionality
- [ ] Documentation updated
- [ ] Commit message is descriptive
- [ ] No unrelated changes

**Full checklist**: [CONTRIBUTING.md § PR Checklist](CONTRIBUTING.md#pr-checklist)

---

## 🎓 Learning Paths

### Path 1: User (1 hour)
1. [README.md](README.md) — What is this?
2. [NETWORK.md](NETWORK.md) — How to connect
3. Use web UI

### Path 2: Developer (3 days)
1. **Day 1 AM**: [QUICKSTART.md](QUICKSTART.md)
2. **Day 1 PM**: [ARCHITECTURE.md](ARCHITECTURE.md)
3. **Day 2 AM**: [API_REFERENCE.md](API_REFERENCE.md)
4. **Day 2 PM**: Add a pattern or fix a bug
5. **Day 3**: Contribute a feature

### Path 3: Specific Task (varies)
- **Add pattern**: [QUICKSTART.md § Add Pattern](QUICKSTART.md#add-a-new-pattern)
- **Fix bug**: [QUICKSTART.md § Fix Bug](QUICKSTART.md#fix-a-bug)
- **Change pins**: [QUICKSTART.md § Change Pins](QUICKSTART.md#change-hardware-pins)
- **Write test**: [TESTING.md](TESTING.md)

---

## 🔗 Important Files

### Core Firmware
- `CatLaserToy.ino` — Main application
- `PatternGenerator.h/cpp` — All 5 patterns
- `MotionPlanner.h/cpp` — Coordinate mapping
- `MotionExecutor.h/cpp` — Command queue
- `ServoController.h/cpp` — Hardware control

### Documentation
- `DOCUMENTATION.md` — Hub (START HERE)
- `QUICKSTART.md` — For new developers
- `ARCHITECTURE.md` — System design
- `API_REFERENCE.md` — API spec
- `CONTRIBUTING.md` — Contributor guide

### Testing
- `tests/test_*.cpp` — Unit tests
- `tests/MockServoController.h` — Mocks
- `tests/build_and_run.ps1` — Windows runner
- `tests/run_tests.sh` — Unix runner

---

## 🌐 Quick Links

- **GitHub**: https://github.com/chemass/CatLaserToy
- **WiFi**: `http://cattoy.local` (default)
- **Issues**: https://github.com/chemass/CatLaserToy/issues
- **Discussions**: https://github.com/chemass/CatLaserToy/discussions

---

## ⚡ Performance Reference

| Metric | Value |
|--------|-------|
| Motion queue depth | ~200 commands |
| WebSocket latency | 10–50ms |
| Pattern gen time | < 50ms |
| Servo response | 20ms typical |
| Laser timeout | ~5 minutes |
| Update rate | 60Hz (main loop) |

---

## 📌 Remember

- **Laser logic is inverted** (HIGH = OFF)
- **Coordinates are normalized** (0–1 range)
- **Queue is non-blocking** (never stalls)
- **Boundary is 4-point** (stored in EEPROM)
- **Tests run offline** (no hardware needed)

---

## 🆘 Still Need Help?

1. Check the relevant document (see table at top)
2. Run tests to isolate the issue
3. Search for error code in [QUICKSTART.md](QUICKSTART.md)
4. Create a GitHub issue with details
5. Ask in GitHub Discussions

---

**Last Updated**: 2026-12-08  
**Documentation Version**: 1.0  
**Firmware Target**: ESP32
