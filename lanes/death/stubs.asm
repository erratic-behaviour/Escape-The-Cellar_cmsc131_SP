; Test-only screen: record its argument and the state visible at call time.
%include "asm_io.inc"

extern flags, death_count

global show_death, last_reason, screen_deaths, screen_flags

segment .bss
last_reason     resd 1
screen_deaths   resd 1
screen_flags    resb 1

segment .data
dead_marker     db "[DEAD]", 0

segment .text
show_death:
        enter   0, 0
        mov     eax, [ebp+8]
        mov     [last_reason], eax
        mov     eax, [death_count]
        mov     [screen_deaths], eax
        mov     al, [flags]
        mov     [screen_flags], al
        mov     eax, dead_marker
        call    print_string
        call    print_nl

        ; A valid cdecl callee may overwrite scratch registers.
        mov     eax, -1
        mov     ecx, -1
        mov     edx, -1
        leave
        ret
