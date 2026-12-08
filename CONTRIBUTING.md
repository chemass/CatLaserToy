# CONTRIBUTING to CatLaserToy

Guidelines for contributing to the Cat Laser Toy project.

---

## Welcome! 👋

This project welcomes contributions from anyone interested in embedded systems, robotics, motion control, or just having fun with laser toys.

**What we value:**
- Code quality and clarity
- Comprehensive testing
- Well-documented changes
- Collaborative discussion

---

## Before You Start

### Read the Docs
1. [QUICKSTART.md](QUICKSTART.md) — Development setup
2. [ARCHITECTURE.md](ARCHITECTURE.md) — System design
3. [TESTING.md](TESTING.md) — Testing approach

### Set Up Your Environment
```bash
git clone https://github.com/chemass/CatLaserToy.git
cd CatLaserToy

# Configure WiFi credentials in CatLaserToy.ino
# (Or use mock testing for development)
```

### Run Tests
```powershell
cd tests
.\build_and_run.ps1  # Windows
./run_tests.sh       # Linux/Mac
```

You should see all tests passing before making changes.

---

## Types of Contributions

### 1. Bug Fixes

**Found a bug?**

1. **Create an Issue** (if one doesn't exist)
   - Describe the bug clearly
   - Include steps to reproduce
   - Mention your hardware/environment

2. **Write a Test** That fails and demonstrates the bug
   ```cpp
   TEST_CASE("Bug description: X should do Y but does Z") {
       // Arrange
       MyComponent component;
       
       // Act
       auto result = component.doSomething();
       
       // Assert
       CHECK_EQ(result, expectedValue);  // This should fail before fix
   }
   ```

3. **Fix the Bug**
   - Make minimal, focused changes
   - Don't refactor unrelated code
   - Ensure test now passes

4. **Submit PR**
   - Reference the issue: "Fixes #123"
   - Describe the fix clearly
   - Mention any testing done on device

### 2. New Features

**Adding a new pattern or feature?**

1. **Discuss First** (create an Issue or Discussion)
   - Describe the feature
   - Explain why it's valuable
   - Ask for feedback

2. **Design Review** (if complex)
   - Comment on the issue with your design approach
   - Discuss where code should live
   - Confirm it fits the architecture

3. **Implement with Tests**
   ```cpp
   TEST_CASE("New feature: description") {
       // Unit test for new functionality
   }
   ```

4. **Document Thoroughly**
   - Add code comments for non-obvious logic
   - Update relevant .md files
   - Include usage examples

5. **Submit PR**
   - Link to the design discussion
   - Include test results
   - Highlight any breaking changes

### 3. Documentation

**Improving docs?**

We love documentation improvements! 

- **Typos/clarifications** → Direct PR welcome
- **New guides** → Create issue first to discuss scope
- **Code examples** → Ensure they're accurate and tested

### 4. Tests

**Adding more test coverage?**

We aim for 90%+ coverage on core logic.

- **New test coverage** → Always welcome
- **Edge cases** → Especially appreciated
- **Performance tests** → Useful for performance-critical code

---

## Development Workflow

### 1. Create a Branch
```bash
git checkout -b feature/my-feature-name
# or
git checkout -b fix/bug-description
```

Branch naming:
- `feature/` for new functionality
- `fix/` for bug fixes
- `docs/` for documentation
- `test/` for test improvements

### 2. Make Changes
- Keep commits focused and logical
- Write clear commit messages
- Reference issues: "See #123"

**Commit message format:**
```
Brief description (< 50 chars)

Longer explanation if needed (wrap at 72 chars)

Fixes #123
```

### 3. Test Your Changes

**Run unit tests** (always):
```powershell
cd tests
.\build_and_run.ps1
```

**Test on device** (if applicable):
```bash
# Upload to ESP32
arduino-cli upload -p /dev/ttyUSB0 --fqbn esp32:esp32:esp32 .

# Test via web UI at http://cattoy.local
# Or via serial monitor
```

### 4. Submit a Pull Request

**PR Checklist:**
- [ ] All tests passing locally
- [ ] Code follows project style (see below)
- [ ] Added tests for new functionality
- [ ] Updated documentation
- [ ] Commit message is descriptive
- [ ] No unrelated changes

**PR Description Template:**
```markdown
## Description
Brief summary of changes.

## Motivation
Why is this change needed?

## Testing
How did you test this?
- [ ] Unit tests added/updated
- [ ] Manual testing on device
- [ ] Edge cases verified

## Related Issues
Closes #123

## Checklist
- [ ] Tests passing
- [ ] Docs updated
- [ ] No breaking changes
```

### 5. Code Review
- Respond to feedback promptly
- Ask questions if unclear
- Push additional commits if changes requested
- Don't force-push (keeps review history clean)

---

## Code Style Guide

### C++ Code

**Naming:**
```cpp
// Classes: PascalCase
class PatternGenerator { };
class MotionExecutor { };

// Functions: camelCase
void generatePoints(std::vector<NormalizedPoint>& points);
int getQueueSize() const;

// Constants: UPPER_SNAKE_CASE
const int MAX_QUEUE_SIZE = 200;
const uint32_t VALIDATION_FLAG = 0xDEADBEEF;

// Member variables: snake_case (private: prefix with underscore)
int servo_x_;
bool is_active;
```

**Formatting:**
```cpp
// Opening brace on same line
class MyClass {
public:
    // Public methods first
    void publicMethod();
    
private:
    // Private members
    int private_member_;
};

// Use 4-space indentation
if (condition) {
    doSomething();
}

// Space around operators
int result = a + b;
bool valid = x > 0 && y < 100;
```

**Comments:**
- Comment *why*, not *what*
- Avoid obvious comments
- Use `// TODO:` for future work

```cpp
// Good: Explains the reasoning
// Use bilinear interpolation to map normalized coords to boundary
Point mapped = quad.interpolate(u, v);

// Bad: States the obvious
x = x + 1;  // Add 1 to x
```

**Headers:**
- Include guards (not `#pragma once`)
- Group includes: std > ESP32 > project
- Minimal includes (reduce dependencies)

```cpp
#ifndef MOTION_EXECUTOR_H
#define MOTION_EXECUTOR_H

#include <vector>
#include <cstdint>

#include "ServoController.h"
#include "Geometry.h"

class MotionExecutor { /* ... */ };

#endif
```

### Web UI (HTML/CSS/JavaScript)

**Follow existing patterns in `web/index.html`**

- Semantic HTML
- CSS classes with hyphens: `pattern-button`
- JavaScript: camelCase for functions/variables
- Comments for non-obvious logic

---

## Testing Standards

### What to Test
- **New public methods** → Always add tests
- **Algorithm changes** → Comprehensive test coverage
- **Edge cases** → Especially important
- **Error conditions** → "What if X fails?"

### What NOT to Test
- Trivial getters/setters
- Library/framework behavior
- Constants and configuration

### Test Structure (AAA Pattern)
```cpp
TEST_CASE("Component behavior description") {
    // ARRANGE: Set up test data
    PatternGenerator* pattern = new ZigzagPattern();
    pattern->lines = 3;
    
    // ACT: Execute the behavior
    std::vector<NormalizedPoint> points;
    pattern->generatePoints(points);
    
    // ASSERT: Verify results
    CHECK_GT(points.size(), 0);
    for (const auto& pt : points) {
        CHECK_GE(pt.u, 0.0f);
        CHECK_LE(pt.u, 1.0f);
        CHECK_GE(pt.v, 0.0f);
        CHECK_LE(pt.v, 1.0f);
    }
}
```

### Test Naming
```cpp
// Good: Descriptive and testable
TEST_CASE("ZigzagPattern generates correct number of points")
TEST_CASE("MotionPlanner maps normalized to servo coordinates")
TEST_CASE("ServoController inverts laser logic correctly")

// Bad: Vague or incomplete
TEST_CASE("test_pattern")
TEST_CASE("does_it_work")
```

### Running Tests
```bash
# Windows
cd tests
.\build_and_run.ps1

# Linux/Mac
cd tests
make test

# Specific test file
make test_geometry  # Runs just geometry tests
```

---

## Documentation Standards

### Code Comments
```cpp
// Use for non-obvious logic or important algorithms
// Explain the "why", not the "what"

// Bilinear interpolation maps normalized [0,1] coords
// to physical servo angles using the stored boundary
Point physical = quad.interpolate(normalized.u, normalized.v);
```

### Code Examples
```cpp
// Always test code examples before documenting them
// Include realistic usage

// Example:
MotionPlanner planner;
planner.setBoundary(boundary);
Point physical = planner.mapNormalizedToPhysical({0.5f, 0.5f});
```

### Documentation Files
- Use Markdown format
- Include table of contents for long files
- Link to related docs
- Include diagrams where helpful
- Keep line length ~80 characters

### Updating Docs
When you change code:
1. Update relevant .md files in the same PR
2. Keep docs in sync with implementation
3. Add examples if documenting new APIs
4. Update ARCHITECTURE.md if structure changes

---

## Commit Guidelines

### Commit Messages
```
Capitalize first line (< 50 characters)

If needed, add more details here. Wrap at 72 characters.
Explain *why* the change was made, not *what* was changed
(the diff shows the what).

- Bullet points are fine
- Keep it concise
- Reference issues: Fixes #123, See #456

Co-authored-by: Copilot <223556219+Copilot@users.noreply.github.com>
```

### Keep Commits Atomic
Each commit should:
- Represent one logical change
- Pass all tests independently (if possible)
- Be reviewable and understandable

### Avoid
- Mixing unrelated changes
- Large commits with multiple unrelated fixes
- Forcing new conventions on existing code

---

## Review Process

### What We Review For
✅ **Code quality**: Clear, maintainable, follows style  
✅ **Testing**: Comprehensive and meaningful tests  
✅ **Documentation**: Changes documented, examples work  
✅ **Architecture**: Fits with system design  
✅ **Performance**: No unnecessary overhead  
✅ **Safety**: Handles errors, boundary conditions  

### Responding to Feedback
- Ask clarifying questions
- Explain your reasoning if you disagree
- Push new commits for changes (don't force-push)
- Request re-review when ready

### Becoming a Reviewer
Maintainers are always welcome! To help review PRs:
1. Start by reviewing other's PRs with feedback
2. Demonstrate code quality and architectural knowledge
3. Help maintain documentation and tests
4. Ask to be added as a reviewer

---

## Reporting Issues

### Good Issue Reports Include
- **Title**: Clear and descriptive
- **Environment**: ESP32? Windows? Arduino IDE version?
- **Steps to reproduce**: Exact steps to see the bug
- **Expected behavior**: What should happen?
- **Actual behavior**: What actually happens?
- **Logs/output**: Serial monitor output, error messages
- **Screenshots**: If UI-related

### Example Issue
```markdown
## Title: Spiral pattern doesn't complete on skewed boundary

## Environment
- ESP32 (generic)
- Arduino IDE 2.0.3
- CatLaserToy firmware v1.0

## Steps to Reproduce
1. Configure boundary with skewed corners (not rectangular)
2. Click "Spiral" pattern button
3. Wait for pattern to complete

## Expected
Pattern should trace spiral and complete gracefully

## Actual
Servo Y angle jumps to invalid value (~200°) during pattern

## Logs
```
[Serial output here]
```

## Screenshots
[Attach if relevant]
```

---

## Project Roadmap

**Current Focus:**
- Core functionality (5 patterns, boundary setup, manual control)
- Reliability and safety
- Documentation and testing

**Future Enhancements:**
- More pattern types (circles, sine waves, etc.)
- Mobile app
- Pattern recording/playback
- Performance optimization
- Multi-device coordination

See [ARCHITECTURE.md § Future Enhancements](ARCHITECTURE.md#future-enhancements) for details.

---

## Communication

### Discussions & Questions
- Use GitHub Discussions for questions
- Ask in Issues before starting work on large features
- Comment on PRs to discuss implementation

### Where to Ask
- **"How do I...?"** → Check docs first, then Discussions
- **"I found a bug"** → Create an Issue
- **"I have an idea"** → Create a Discussion or Issue
- **"I want to contribute"** → Check CONTRIBUTING.md (this file!)

### Be Respectful
- Assume good intent
- Be specific in criticism (not just "this is wrong")
- Help others learn
- Celebrate contributions!

---

## Code of Conduct

**TL;DR:** Be respectful, inclusive, and helpful.

We're committed to providing a welcoming environment for all contributors regardless of experience level, background, or identity.

**Unacceptable behavior:**
- Harassment, discrimination, or exclusion
- Disrespectful comments or tone
- Spam or off-topic content

---

## Getting Help

### Documentation
1. [QUICKSTART.md](QUICKSTART.md) — Development setup
2. [ARCHITECTURE.md](ARCHITECTURE.md) — System design
3. [API_REFERENCE.md](API_REFERENCE.md) — API specification
4. [TESTING.md](TESTING.md) — Testing approach

### Community
- Create a GitHub Discussion for questions
- Ask in Issues for feedback on ideas
- Comment on PRs to discuss implementation

### Stuck?
1. Read the relevant docs
2. Check test examples
3. Run tests locally to isolate the issue
4. Create a Discussion with what you've tried

---

## Thank You! 🙏

Every contribution helps make CatLaserToy better—whether it's code, tests, documentation, bug reports, or ideas.

**Happy Contributing!**

---

## Quick Links

- [Issues](https://github.com/chemass/CatLaserToy/issues)
- [Pull Requests](https://github.com/chemass/CatLaserToy/pulls)
- [Discussions](https://github.com/chemass/CatLaserToy/discussions)
- [QUICKSTART.md](QUICKSTART.md)
- [ARCHITECTURE.md](ARCHITECTURE.md)
- [TESTING.md](TESTING.md)
