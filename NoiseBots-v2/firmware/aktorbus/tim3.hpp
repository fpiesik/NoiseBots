#pragma once

#include "aktorbus.hpp"

namespace noisebots {

struct Tim3Pulse {
    uint16_t psc, ccr1, arr;
};

// A3 and A4. Pass TIM3 input clock after APB clock selection.
// Program only for Action::start with TIM3 idle and output held low.
// Upcount, PWM2 active high, one-pulse mode, initial CNT = 0.
// The first microsecond is low. Overflow returns CNT to zero.
inline bool planTim3(uint32_t timerHz, uint32_t us, Tim3Pulse& plan) {
    plan = {};
    if (!validPulseUs(us) || !timerHz || timerHz % 1000000u) return false;
    plan.psc = uint16_t(timerHz / 1000000u - 1u);
    plan.ccr1 = 1;
    plan.arr = uint16_t(us);
    return true;
}

}  // namespace noisebots
