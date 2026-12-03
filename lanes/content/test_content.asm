; ============================================================
; test_content.asm - lane test driver for screens.asm
; Content lane (Escabarte). Never linked into the real game.
;
; Calls show_intro, show_death(1..3), show_victory(0) and
; show_victory(3), the way the engine and die() will. Before each
; call EBX/ESI/EDI hold known values; if a routine changes one,
; a [REGS] line is printed and the marker check fails.
; ============================================================

%include "asm_io.inc"

        extern  show_intro, show_death, show_victory

SENTINEL_EBX    equ 0x11111111
SENTINEL_ESI    equ 0x22222222
SENTINEL_EDI    equ 0x33333333

; call_screen routine [, arg] - cdecl call, then check registers
%macro call_screen 1-2
  %if %0 = 2
        push    dword %2
  %endif
        call    %1
  %if %0 = 2
        add     esp, 4
  %endif
        call    check_regs
%endmacro

segment .data
regs_bad        db "[REGS] a screen routine changed EBX, ESI or EDI", 0

segment .text
        global  _asm_main

_asm_main:
        enter   0, 0
        pusha

        mov     ebx, SENTINEL_EBX
        mov     esi, SENTINEL_ESI
        mov     edi, SENTINEL_EDI

        call_screen show_intro
        call_screen show_death, 1
        call_screen show_death, 2
        call_screen show_death, 3
        call_screen show_victory, 0
        call_screen show_victory, 3

        popa
        mov     eax, 0
        leave
        ret

; check_regs: prints [REGS] if a sentinel register changed.
; Test helper only; it clobbers EAX.
check_regs:
        cmp     ebx, SENTINEL_EBX
        jne     .bad
        cmp     esi, SENTINEL_ESI
        jne     .bad
        cmp     edi, SENTINEL_EDI
        jne     .bad
        ret
.bad:
        mov     eax, regs_bad
        call    print_string
        call    print_nl
        ret
