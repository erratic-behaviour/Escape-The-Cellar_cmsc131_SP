; Game state shared by the engine and puzzle routines.
%include "asm_io.inc"
%include "game.inc"

        extern  show_death
        global  game_state, flags, input_buf, scratch, game_state_end
        global  death_count, restart_game, die, get_deaths

segment .bss
game_state:
flags           resb 1
input_buf       resb INPUT_BUF_SIZE
scratch         resd 4
game_state_end:

segment .data
death_count     dd 0
death_total_msg db "Total deaths: ", 0
restart_msg     db "[RESTART]", 10, "You wake on the straw mattress. The cellar is dark again.", 0

segment .text
; restart_game(): clear flags, input_buf and scratch. Preserves EBX/ESI/EDI/EBP.
restart_game:
        enter   0, 0
        push    edi
        cld
        mov     edi, game_state
        mov     ecx, game_state_end - game_state
        xor     eax, eax
        rep     stosb
        pop     edi
        leave
        ret

; die(reason): show the cause, count the death, then restart in this process.
; Preserves EBX/ESI/EDI/EBP.
die:
        enter   0, 0
        cld
        push    dword [ebp+8]
        call    show_death
        add     esp, 4
        inc     dword [death_count]
        mov     eax, death_total_msg
        call    print_string
        mov     eax, [death_count]
        call    print_int
        call    print_nl
        call    restart_game
        mov     eax, restart_msg
        call    print_string
        call    print_nl
        leave
        ret

; get_deaths(): return the number of deaths in EAX; preserve all other registers.
get_deaths:
        mov     eax, [death_count]
        ret
