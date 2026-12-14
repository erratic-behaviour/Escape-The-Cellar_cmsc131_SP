%include "lanes/puzzle/checks.inc"

%macro too_early 3
        mov     byte [flags], 0
        mov     dword [die_reason], 0
        expect_object %1, %2
        expect  dword [die_reason], %3
        expect  byte [flags], 0
%endmacro

segment .text
_asm_main:
        expect_object OBJ_BED, OUT_OK
        expect  byte [flags], 0x01
        expect_object OBJ_WALL_MARKINGS, OUT_OK
        expect  byte [flags], 0x03
        expect_object OBJ_LOOSE_STONE, OUT_OK
        expect  byte [flags], 0x07
        expect_object OBJ_CELL_DOOR, OUT_OK
        expect  byte [flags], 0x0F
        expect_object OBJ_WALL_PLAQUE, OUT_OK
        expect  byte [flags], 0x1F
        expect_object OBJ_LEVER, OUT_OK
        expect  byte [flags], 0x3F
        expect_object OBJ_BED, OUT_HINT         ; repeats change nothing
        expect_object OBJ_LOOSE_STONE, OUT_HINT ; and a repeat never kills
        expect  byte [flags], 0x3F
        expect  dword [die_reason], 0
        mov     byte [flags], TOKEN_FLAG
        expect_object OBJ_EXIT_GATE, OUT_WIN
        expect  byte [flags], TOKEN_FLAG
        expect  dword [die_reason], 0

        mov     byte [flags], 0
        expect_object OBJ_BED, OUT_OK
        expect_object OBJ_LOOSE_STONE, OUT_OK
        expect_object OBJ_WALL_MARKINGS, OUT_OK
        expect  byte [flags], 0x07

        too_early OBJ_WALL_MARKINGS, OUT_HINT, 0
        too_early OBJ_CELL_DOOR, OUT_HINT, 0
        too_early OBJ_WALL_PLAQUE, OUT_HINT, 0
        too_early OBJ_LEVER, OUT_HINT, 0
        too_early OBJ_LOOSE_STONE, OUT_DEATH, 1 ; input 1: do it anyway
        too_early OBJ_EXIT_GATE, OUT_DEATH, 2   ; input 1
        too_early OBJ_LOOSE_STONE, OUT_HINT, 0  ; input 9 asks again, then 2: back off
        too_early OBJ_EXIT_GATE, OUT_HINT, 0    ; input 2

        mov     byte [flags], SPARE_FLAG
        mov     dword [die_reason], 0
        expect_object OBJ_WALL_MARKINGS, OUT_HINT
        expect_object OBJ_CELL_DOOR, OUT_HINT
        expect_object OBJ_WALL_PLAQUE, OUT_HINT
        expect_object OBJ_LEVER, OUT_HINT
        expect  byte [flags], SPARE_FLAG
        expect  dword [die_reason], 0

        xor     eax, eax
.failed:
        ret
