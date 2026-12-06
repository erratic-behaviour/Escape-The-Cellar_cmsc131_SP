; Isolated checks for state clearing, persistent deaths, and cdecl calls.
%include "asm_io.inc"

extern game_state, game_state_end, flags, death_count
extern restart_game, die, get_deaths
extern last_reason, screen_deaths, screen_flags

global _asm_main

%assign CHECK 0
%macro expect 2
  %assign CHECK CHECK + 1
        cmp     %1, %2
        je      %%pass
        mov     eax, CHECK
        jmp     .failed
%%pass:
%endmacro

%macro expect_preserved 0
        expect  ebx, 11
        expect  esi, 22
        expect  edi, 33
        expect  ebp, 44
        expect  esp, [saved_esp]
%endmacro

%macro expect_forward_direction 0
        pushfd
        pop     eax
        and     eax, 0x400
        expect  eax, 0
%endmacro

segment .bss
saved_esp       resd 1

segment .text
_asm_main:
        push    ebx
        push    esi
        push    edi
        push    ebp
        mov     [saved_esp], esp
        mov     ebx, 11
        mov     esi, 22
        mov     edi, 33
        mov     ebp, 44

        ; A new process starts with zero deaths.
        call    get_deaths
        expect  eax, 0
        expect_preserved

        ; Restart must clear every byte even when the caller sets DF.
        call    fill_state
        mov     dword [death_count], 7
        std
        call    restart_game
        expect_preserved
        expect_forward_direction
        call    state_is_zero
        expect  eax, 1
        call    get_deaths
        expect  eax, 7
        expect_preserved

        ; The screen receives the reason and sees state before it is reset.
        mov     dword [death_count], 0
        call    fill_state
        push    dword 1
        call    die
        add     esp, 4
        expect_preserved
        expect_forward_direction
        expect  dword [last_reason], 1
        expect  dword [screen_deaths], 0
        expect  byte [screen_flags], 0xA5
        call    state_is_zero
        expect  eax, 1
        call    get_deaths
        expect  eax, 1
        expect_preserved

        ; Refill all state so a second death proves a fresh reset.
        call    fill_state
        push    dword 2
        call    die
        add     esp, 4
        expect_preserved
        expect_forward_direction
        expect  dword [last_reason], 2
        expect  dword [screen_deaths], 1
        expect  byte [screen_flags], 0xA5
        call    state_is_zero
        expect  eax, 1
        call    get_deaths
        expect  eax, 2
        expect_preserved

        xor     eax, eax
.failed:
        cld
        pop     ebp
        pop     edi
        pop     esi
        pop     ebx
        ret

; Fill the entire reset block, including input_buf, scratch, and place.
fill_state:
        push    edi
        cld
        mov     edi, game_state
        mov     ecx, game_state_end
        sub     ecx, game_state
        mov     al, 0xA5
        rep     stosb
        pop     edi
        ret

; Return 1 only if every byte was cleared (Cellar's place value is zero).
state_is_zero:
        push    edi
        mov     edi, game_state
        mov     ecx, game_state_end
        sub     ecx, game_state
        xor     eax, eax
.next:
        cmp     byte [edi], 0
        jne     .done
        inc     edi
        loop    .next
        mov     eax, 1
.done:
        pop     edi
        ret
