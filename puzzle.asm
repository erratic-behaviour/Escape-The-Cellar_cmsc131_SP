; Escape the Cellar puzzle routines. All arguments are cdecl dwords.

%include "asm_io.inc"
%include "game.inc"

extern  flags, die
global  check_prereq, grant_flags, clear_flag, use_object, check_code

segment .data
combo_prompt    db "[CODE] Enter the vault code:", 0

segment .text

; check_prereq(required): return EAX = 1 if every bit of required is set,
; including the empty mask, else 0. Reads one byte at flags.
; The mask is the low byte of [ebp+8]. Preserves EBX/ESI/EDI/EBP.
check_prereq:
        enter   0, 0
        mov     al, [flags]
        not     al                      ; bits for flags the player lacks
        test    al, [ebp+8]
        setz    al
        movzx   eax, al
        leave
        ret

; grant_flags(mask): OR the low byte of [ebp+8] into flags. No return value.
; Preserves EBX/ESI/EDI/EBP.
grant_flags:
        enter   0, 0
        mov     al, [ebp+8]
        or      [flags], al
        leave
        ret

; clear_flag(mask): remove only the bits in the low byte of [ebp+8]
; from flags. No return value. Preserves EBX/ESI/EDI/EBP.
clear_flag:
        enter   0, 0
        mov     al, [ebp+8]
        not     al
        and     [flags], al
        leave
        ret
