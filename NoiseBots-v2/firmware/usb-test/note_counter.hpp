#pragma once

#include <stddef.h>
#include <stdint.h>

namespace noisebots {

// One instance per input, called from the event loop. USB-MIDI 1.0, not UMP.
struct NoteCounter {
    uint32_t count = 0;

    // A transfer can contain several four-byte USB-MIDI event packets.
    // Reject malformed lengths before changing the counter.
    bool receive(const uint8_t* data, size_t size) {
        if (!data || size % 4 != 0) return false;
        for (size_t i = 0; i < size; i += 4) {
            const uint8_t* packet = data + i;
            if ((packet[0] & 0x0f) == 0x09 && (packet[1] & 0xf0) == 0x90 &&
                packet[2] <= 127 && packet[3] > 0 && packet[3] <= 127) {
                ++count;
            }
        }
        return true;
    }
};

}  // namespace noisebots
