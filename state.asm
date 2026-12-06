; Shared state and death/restart routines. All calls use cdecl.

%include "asm_io.inc"
%include "game.inc"

extern show_death

global game_state, flags, input_buf, scratch, gs_place, game_state_end
global death_count, restart_game, die, get_deaths

segment .bss

game_state:
flags           resb 1

input_buf       resb 32

scratch         resd 4

; Retained for the current engine's place/status display.
gs_place        resb 1

game_state_end:

segment .data

; This counter survives clearing the resettable block.
death_count     dd 0

death_total_msg db "Total deaths: ", 0

restart_marker  db "[RESTART]", 0

restart_msg     db "You wake on the straw mattress. The cellar is dark again.", 0

segment .text

; restart_game(): clear the state block and restore the starting place.
; No arguments, no return value, no output. Death count is unchanged.
; Preserves EBX/ESI/EDI/EBP; EAX/ECX/EFLAGS may change. Returns with DF clear.
restart_game:
        enter   0, 0

        push    edi

        cld

        mov     edi, game_state

        mov     ecx, game_state_end - game_state

        xor     eax, eax

        rep     stosb

        mov     byte [gs_place], START_PLACE

        pop     edi

        leave

        ret

; die(reason): show the screen, count the death, reset, then print [RESTART].
; [ebp+8] = death reason (dword). No return value; returns to the caller.
; Preserves EBX/ESI/EDI/EBP; EAX/ECX/EDX/EFLAGS may change. DF is cleared.
die:
        enter   0, 0

        cld

        push    dword [ebp+8]

        call    show_death

        add     esp, 4

        inc     dword [death_count]

        mov     eax, death_total_msg

        call    print_string

        call    get_deaths

        call    print_int

        call    print_nl

        call    restart_game

        mov     eax, restart_marker

        call    print_string

        call    print_nl

        mov     eax, restart_msg

        call    print_string

        call    print_nl

        leave

        ret

; get_deaths(): no arguments; return the persistent death count in EAX.
; Preserves all other registers and EFLAGS.
get_deaths:
        mov     eax, [death_count]

        ret
