#pragma once

#include <stdint.h>

namespace noisebots {

// Classic CAN standard data frames. The CAN adapter rejects RTR, extended IDs
// and DLC > 8 before dispatch. Multibyte fields are most significant byte first.
struct Frame {
    uint16_t id;
    uint8_t dlc;
    uint8_t data[8];
};

inline uint16_t read16(const uint8_t* p) {
    return (uint16_t(p[0]) << 8) | p[1];
}

inline uint32_t read32(const uint8_t* p) {
    return (uint32_t(read16(p)) << 16) | read16(p + 2);
}

// Only unassigned nodes participate. Same next bit => identical reply.
// The caller collects both possible replies for the current query.
inline bool probe(const uint8_t uid[6], const Frame& query, Frame& reply) {
    if (query.id != 0x680 || query.dlc != 8 || query.data[1] >= 48) return false;
    const unsigned length = query.data[1];
    for (unsigned i = 0; i < length; ++i) {
        const unsigned mask = 0x80u >> (i % 8);
        if ((uid[i / 8] ^ query.data[2 + i / 8]) & mask) return false;
    }
    const unsigned bit = (uid[length / 8] >> (7 - length % 8)) & 1;
    reply = Frame{uint16_t(0x700 + bit), 2, {query.data[0], uint8_t(length)}};
    return true;
}

enum class Action { ignore, start, stop };

inline bool validPulseUs(uint32_t us) { return us >= 1000 && us <= 12000; }

// Pure logic for the bench. Hardware must enforce the falling edge even
// if no more frames arrive. No GPIO access or power-stage enable here.
class KickUp {
    uint32_t epoch = 0;
    uint32_t lastBeat = 0;
    uint32_t lastHit = 0;
    uint16_t sequence[2] = {};
    uint8_t address = 0;
    uint8_t group = 0;
    bool seen[2] = {};
    bool cooling = false;

public:
    uint16_t pulseUs = 0;

    // Called after confirmed assignment, with a fresh heartbeat and a
    // separately authorized bench profile. Zero disables group addressing.
    void assign(uint8_t addr, uint8_t grp, uint32_t session, uint32_t now) {
        address = (addr > 0 && addr <= 127 && grp <= 127 && session) ? addr : 0;
        group = grp;
        epoch = session;
        lastBeat = now;
        pulseUs = 0;
        seen[0] = seen[1] = false;
    }

    bool armed() const { return address != 0; }

    Action disarm() {
        address = 0;
        pulseUs = 0;
        return Action::stop;
    }

    // Poll periodically even on a silent bus. Timestamps are uint32 microseconds.
    Action poll(uint32_t now) {
        if (cooling && now - lastHit >= 80000u) cooling = false;
        if (armed() && now - lastBeat >= 250000u) return disarm();
        return Action::ignore;
    }

    Action receive(const Frame& f, uint32_t now, bool ready) {
        if (f.id == 0 && f.dlc == 0) return disarm();
        if (poll(now) == Action::stop) return Action::stop;
        if (!armed()) return Action::ignore;
        if (f.id == 0x080 && f.dlc == 4) {
            if (read32(f.data) != epoch) return disarm();
            lastBeat = now;
            return Action::ignore;
        }
        if (f.dlc != 8 || read32(f.data) != epoch) return Action::ignore;
        const bool grouped = group && f.id == 0x180 + group;
        if (f.id != 0x100 + address && !grouped) return Action::ignore;
        const uint16_t next = read16(f.data + 4);
        const uint16_t delta = uint16_t(next - sequence[grouped]);
        if (seen[grouped] && (!delta || delta >= 0x8000)) return Action::ignore;
        sequence[grouped] = next;
        seen[grouped] = true;
        const uint16_t duration = read16(f.data + 6);
        if (!ready || cooling || !validPulseUs(duration))
            return Action::ignore;
        cooling = true;
        lastHit = now;
        pulseUs = duration;
        return Action::start;
    }
};
}  // namespace noisebots
