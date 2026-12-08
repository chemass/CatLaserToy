// Host-side stub of the two ServoController methods MotionExecutor calls,
// so tests link without the ESP32 PWM code in ../ServoController.cpp.
#include "../ServoController.h"

void ServoController::moveTo(const Point& position) {
    currentPosition = position;
}

void ServoController::setLaser(bool) {}
