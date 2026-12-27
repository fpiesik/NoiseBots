#include "note_counter.hpp"

#include <assert.h>
#include <stdio.h>

int main() {
    noisebots::NoteCounter computer, keyboard;
    const uint8_t computer_note[] = {0x09, 0x91, 24, 100};
    const uint8_t keyboard_notes[] = {
        0x19, 0x9f, 127, 127,  // cable 1, channel 16
        0x09, 0x90, 0, 1,     // channel 1, lowest note
        0x09, 0x90, 0, 0,     // release
        0x18, 0x8f, 127, 64,  // explicit note off
        0x0b, 0xb0, 1, 80,    // controller
        0x0f, 0xf8, 0, 0,     // clock
    };
    const uint8_t invalid[] = {
        0x08, 0x90, 24, 64,  0x09, 0x80, 24, 64,
        0x09, 0x90, 128, 1,  0x09, 0x90, 24, 128,
    };
    assert(!computer.receive(nullptr, 4));
    assert(!computer.receive(keyboard_notes, 7));
    assert(computer.receive(invalid, sizeof invalid));
    assert(computer.count == 0);

    for (unsigned i = 0; i < 50; ++i) {
        assert(computer.receive(computer_note, sizeof computer_note));
        assert(keyboard.receive(keyboard_notes, sizeof keyboard_notes));
        assert(computer.receive(computer_note, sizeof computer_note));
    }
    assert(computer.count == 100 && keyboard.count == 100);
    puts("USB-MIDI simulation OK: 100 computer, 100 keyboard");
}
