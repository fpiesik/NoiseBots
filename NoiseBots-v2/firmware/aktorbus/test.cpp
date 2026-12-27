#include "tim3.hpp"
#include <assert.h>
#include <stdio.h>
#include <string.h>

using namespace noisebots;

static Frame hit(uint16_t id, uint16_t seq, uint16_t us = 12000) {
    return Frame{id, 8, {0, 0, 0, 1, uint8_t(seq >> 8), uint8_t(seq),
                         uint8_t(us >> 8), uint8_t(us)}};
}

// Simulate the controller finding every leaf via prefix queries.
static uint8_t ids[32][6];
static bool found[32];
static void scan(Frame f) {
    const unsigned n = f.data[1];
    if (n == 48) {
        for (unsigned i = 0; i < 32; ++i) {
            if (memcmp(ids[i], f.data + 2, 6) == 0) {
                assert(!found[i]);
                found[i] = true;
                return;
            }
        }
        assert(false);
    }
    bool branches[2] = {};
    for (const auto& uid : ids) {
        Frame reply{};
        if (!probe(uid, f, reply)) continue;
        assert(reply.dlc == 2 && reply.data[0] == f.data[0] && reply.data[1] == n);
        assert(reply.id == 0x700 || reply.id == 0x701);
        branches[reply.id - 0x700] = true;
    }
    for (unsigned bit = 0; bit < 2; ++bit) {
        if (!branches[bit]) continue;
        Frame child = f;
        child.data[2 + n / 8] |= bit << (7 - n % 8);
        ++child.data[1];
        scan(child);
    }
}

static void testTim3() {
    Tim3Pulse plan{};
    assert(!planTim3(0, 1000, plan));
    assert(!planTim3(72500000, 1000, plan));
    assert(!planTim3(72000000, 999, plan));
    assert(!planTim3(72000000, 12001, plan));
    assert(!planTim3(72000000, 65536u + 1000, plan));
    for (unsigned us = 1000; us <= 12000; ++us) {
        assert(planTim3(72000000, us, plan));
        assert(plan.psc == 71 && plan.ccr1 == 1);
        // Model PWM2 high for CCR1 <= CNT <= ARR, then OPM stops at zero.
        assert(plan.arr + 1u - plan.ccr1 == us);
    }
    assert(planTim3(144000000, 1000, plan) && plan.psc == 143);
}

int main() {
    testTim3();
    for (int i = 0; i < 32; ++i) {
        ids[i][0] = i < 16 ? 0x82 : 0x42;
        ids[i][5] = i;
    }
    scan(Frame{0x680, 8, {23, 0}});
    for (bool ok : found) assert(ok);
    KickUp nodes[32];
    for (unsigned i = 0; i < 32; ++i) {
        auto& k = nodes[i];
        assert(k.receive(hit(0x181, 1), 0, true) == Action::ignore);
        k.assign(i + 1, i < 16 ? 1 : 2, 1, 0);
        const auto result = k.receive(hit(0x181, 1), 1, true);
        assert(result == (i < 16 ? Action::start : Action::ignore));
        assert(k.receive(hit(0x181, 1), 100001, true) == Action::ignore);
    }
    KickUp k;
    k.assign(1, 0, 1, 0);
    int starts = 0;
    for (unsigned i = 0; i < 21; ++i) {
        if (k.receive(hit(0x101, i), i * 5000, true) == Action::start) {
            assert(k.pulseUs == 12000 && (i == 0 || i == 16));
            ++starts;
        }
    }
    assert(starts == 2);
    assert(k.receive(hit(0x101, 21, 12001), 160000, true) == Action::ignore);
    assert(k.receive(hit(0x101, 22), 160001, false) == Action::ignore);
    assert(k.receive(hit(0x101, 22), 160002, true) == Action::ignore);
    assert(k.receive(hit(0x101, 23, 1000), 160003, true) == Action::start);
    assert(k.receive(Frame{}, 160004, true) == Action::stop && !k.armed());
    k.assign(1, 0, 1, 160005);
    assert(k.receive(hit(0x101, 24), 240002, true) == Action::ignore);
    assert(k.receive(hit(0x101, 25), 240003, true) == Action::start);
    KickUp wrap;
    const uint32_t t = 0xfffff000u;
    wrap.assign(1, 0, 1, t);
    assert(wrap.receive(hit(0x101, 65535), t, true) == Action::start);
    assert(wrap.receive(hit(0x101, 0), t + 80000u, true) == Action::start);
    assert(wrap.receive(hit(0x101, 65535), t + 160000u, true) == Action::ignore);
    assert(wrap.poll(t + 250000u) == Action::stop && !wrap.armed());
    wrap.assign(1, 0, 2, 0);
    assert(wrap.receive(hit(0x101, 1), 1, true) == Action::ignore);
    assert(wrap.receive(Frame{0x80, 4, {0,0,0,3}}, 2, true) == Action::stop);
    puts("OK: 32 UIDs, 16 group hits, retrigger, bounds, readiness, stop, wrap, timeout, session");
}
