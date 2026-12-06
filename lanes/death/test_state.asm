%include "asm_io.inc"
%include "game.inc"

extern game_state, flags, input_buf, scratch, game_state_end
extern die, death_count, get_deaths
global _asm_main

SCRATCH_BYTES equ 4 * 4
STATE_BYTES   equ 1 + INPUT_BUF_SIZE + SCRATCH_BYTES

segment .text
_asm_main:
        push    ebx
        push    edi

        mov     edi, game_state
        cmp     edi, flags
        jne     .bad_layout
        inc     edi
        cmp     edi, input_buf
        jne     .bad_layout
        add     edi, INPUT_BUF_SIZE
        cmp     edi, scratch
        jne     .bad_layout
        add     edi, SCRATCH_BYTES
        cmp     edi, game_state_end
        jne     .bad_layout

        mov     ebx, DEATH_DARK
.next_death:
        cld
        mov     al, 0xff
        mov     edi, game_state
        mov     ecx, STATE_BYTES
        rep stosb

        push    ebx
        call    die
        add     esp, 4

        cld
        xor     eax, eax
        mov     edi, game_state
        mov     ecx, STATE_BYTES
        repe scasb
        jne     .dirty_state

        call    get_deaths
        cmp     eax, ebx
        jne     .bad_count
        cmp     eax, [death_count]
        jne     .bad_count
        inc     ebx
        cmp     ebx, DEATH_GATE
        jbe     .next_death
        xor     eax, eax
        jmp     .done

.bad_layout:
        mov     eax, 1
        jmp     .done
.dirty_state:
        dump_mem 1, game_state, 3
        mov     eax, 2
        jmp     .done
.bad_count:
        mov     eax, 3
.done:
        pop     edi
        pop     ebx
        ret
