; Isolated substitutes for the engine's flags, death handler, and object table.
%include "game.inc"

global flags, die, die_reason, object_table, repeat_texts

segment .data
        align   16
flags:  db      0, 0xA5, 0x5A, 0xC3, 0x3C
        times   11 db 0                 ; fill the dump_mem paragraph
die_reason:
        dd      0

%macro object_text 2
name_%1: db %2, 0
ok_%1:   db "[OK] ", %2, 0
hint_%1: db "[HINT] ", %2, 0
again_%1: db "[HINT] Again ", %2, 0
%endmacro

        object_text bed,      "Bed"
        object_text markings, "Wall markings"
        object_text stone,    "Loose stone"
        object_text door,     "Cell door"
        object_text plaque,   "Wall plaque"
        object_text lever,    "Lever"
        object_text vault,    "Vault panel"
        object_text gate,     "Exit gate"

%macro object_row 5
        dd      name_%1, ok_%1, hint_%1
        db      %2, %3, %4, %5
%endmacro

        align   4
object_table:
        object_row bed,      0x00, 0x01, TYPE_NORMAL, 0
        object_row markings, 0x01, 0x02, TYPE_NORMAL, 0
        object_row stone,    0x01, 0x04, TYPE_NORMAL, 1
        object_row door,     0x04, 0x08, TYPE_NORMAL, 0
        object_row plaque,   0x08, 0x10, TYPE_NORMAL, 0
        object_row lever,    0x08, 0x20, TYPE_NORMAL, 0
        object_row vault,    0x32, 0x40, TYPE_LOCK,   0
        object_row gate,     0x40, 0x00, TYPE_EXIT,   1

repeat_texts:
        dd      again_bed, again_markings, again_stone, again_door
        dd      again_plaque, again_lever, again_vault, 0

segment .text
die:
        mov     eax, [esp+4]
        mov     [die_reason], eax
        ret

%ifdef ELF_TYPE
section .note.GNU-stack noalloc noexec nowrite progbits
%endif
