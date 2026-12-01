; ============================================================
; escape.asm - Escape the Cellar: engine skeleton
; Group AssMB | CMSC 131
;
; Build (Linux / elf32), using the course Makefile pattern:
;   nasm -f elf32 -d ELF_TYPE escape.asm -o escape.o
; ============================================================

%include "asm_io.inc"
%include "game.inc"
%include "objects.inc"

; ------------------------------------------------------------
segment .data
; ------------------------------------------------------------
title_msg       db "=== ESCAPE THE CELLAR ===", 0
menu_head       db "What do you do?", 0
menu_walk1      db "  1) Walk 1", 0
menu_walk2      db "  2) Walk 2", 0
menu_die        db "  3) Die", 0
menu_quit       db "  0) Quit", 0
prompt_msg      db "> ", 0
invalid_msg     db "Invalid choice. Pick 0 to 3.", 0

walk_pre        db "You walked ", 0
walk_post       db " step", 0

die_msg         db "*** YOU DIED. All progress is lost. ***", 0
die_count_msg   db "Total deaths so far: ", 0
bye_msg         db "You give up. Goodbye.", 0

st_place        db "[Place: ", 0
st_walks        db " | Walks: ", 0
st_steps        db " | Steps: ", 0
st_deaths       db " | Deaths: ", 0
st_end          db "]", 0

place_cellar    db "Cellar", 0
place_corridor  db "Corridor", 0
place_vault     db "Vault", 0

; Indexed by PLACE_* (base + index * 4)
place_names     dd place_cellar, place_corridor, place_vault

; ------------------------------------------------------------
segment .bss
; ------------------------------------------------------------
; Everything that must be wiped on death lives in ONE block so
; a single rep stosb clears it.
game_state:
gs_flags        resb 1          ; puzzle flag bits (see game.inc)
gs_place        resb 1          ; current PLACE_*
gs_pad          resb 2          ; keeps the dwords below aligned
gs_walk_count   resd 1          ; how many times a Walk choice was made
gs_steps        resd 1          ; total steps walked
GAME_STATE_SIZE equ $ - game_state

; Lives OUTSIDE the block so it survives restarts.
death_count     resd 1

; ------------------------------------------------------------
segment .text
        global  _asm_main
; ------------------------------------------------------------

; ============================================================
; _asm_main - program entry, called by the C driver
; ============================================================
_asm_main:
        enter   0, 0
        pusha

        mov     dword [death_count], 0  ; only set once per program run
        call    reset_game

        mov     eax, title_msg
        call    print_string
        call    print_nl

.main_loop:
        call    print_status
        call    print_menu
        call    read_choice             ; eax = 0..CHOICE_MAX

        cmp     eax, CHOICE_QUIT
        je      .quit
        cmp     eax, CHOICE_WALK1
        je      .walk1
        cmp     eax, CHOICE_WALK2
        je      .walk2
        ; otherwise CHOICE_DIE
        call    do_die
        jmp     .main_loop

.walk1:
        push    dword 1
        call    do_walk
        add     esp, 4
        jmp     .main_loop

.walk2:
        push    dword 2
        call    do_walk
        add     esp, 4
        jmp     .main_loop

.quit:
        mov     eax, bye_msg
        call    print_string
        call    print_nl

        popa
        mov     eax, 0                  ; return 0 to the C driver
        leave
        ret

; ============================================================
; reset_game()
;   Clears the whole game-state block with rep stosb, then sets
;   the start place. death_count is NOT touched.
;   Args: none   Returns: nothing
;   Preserves: all registers except EAX (cdecl scratch) and EFLAGS
; ============================================================
reset_game:
        enter   0, 0
        push    edi
        push    ecx

        cld
        mov     edi, game_state
        mov     ecx, GAME_STATE_SIZE
        mov     al, 0
        rep stosb

        mov     byte [gs_place], START_PLACE

        pop     ecx
        pop     edi
        leave
        ret

; ============================================================
; check_prereq(required_mask)
;   Args: [ebp+8] = REC_REQUIRES mask (low byte of a dword)
;   Returns: EAX = 1 if all required flags are held, else 0
;   Preserves: all registers except EAX and EFLAGS
; ============================================================
check_prereq:
        enter   0, 0
        mov     al, [gs_flags]
        not     al                      ; bits for flags the player lacks
        test    al, [ebp+8]             ; is any missing flag required?
        setz    al
        and     eax, 1                  ; return a full dword boolean
        leave
        ret

; ============================================================
; grant_flags(grant_mask)
;   Args: [ebp+8] = REC_GRANTS mask (low byte of a dword)
;   Returns: nothing
;   Preserves: all registers except EAX and EFLAGS
; ============================================================
grant_flags:
        enter   0, 0
        mov     al, [ebp+8]
        or      [gs_flags], al
        leave
        ret

; ============================================================
; print_status()
;   Prints: [Place: X | Walks: n | Steps: n | Deaths: n]
;   Args: none   Returns: nothing
;   Preserves: all registers except EAX
; ============================================================
print_status:
        enter   0, 0

        call    print_nl
        mov     eax, st_place
        call    print_string
        movzx   eax, byte [gs_place]
        mov     eax, [place_names + eax*4]
        call    print_string

        mov     eax, st_walks
        call    print_string
        mov     eax, [gs_walk_count]
        call    print_int

        mov     eax, st_steps
        call    print_string
        mov     eax, [gs_steps]
        call    print_int

        mov     eax, st_deaths
        call    print_string
        mov     eax, [death_count]
        call    print_int

        mov     eax, st_end
        call    print_string
        call    print_nl

        leave
        ret

; ============================================================
; print_menu()
;   Args: none   Returns: nothing
;   Preserves: all registers except EAX
; ============================================================
print_menu:
        enter   0, 0

        mov     eax, menu_head
        call    print_string
        call    print_nl
        mov     eax, menu_walk1
        call    print_string
        call    print_nl
        mov     eax, menu_walk2
        call    print_string
        call    print_nl
        mov     eax, menu_die
        call    print_string
        call    print_nl
        mov     eax, menu_quit
        call    print_string
        call    print_nl

        leave
        ret

; ============================================================
; read_choice()
;   Prompts until the player enters an integer 0..CHOICE_MAX.
;   Args: none
;   Returns: EAX = validated choice
;   Preserves: all registers except EAX
; ============================================================
read_choice:
        enter   0, 0
.retry:
        mov     eax, prompt_msg
        call    print_string
        call    read_int
        cmp     eax, 0
        jl      .invalid
        cmp     eax, CHOICE_MAX
        jg      .invalid
        leave
        ret
.invalid:
        mov     eax, invalid_msg
        call    print_string
        call    print_nl
        jmp     .retry

; ============================================================
; do_walk(steps)
;   Counts one Walk choice and adds `steps` to the step total.
;   Args: [ebp+8] = steps (dword)
;   Returns: nothing
;   Preserves: all registers except EAX
; ============================================================
do_walk:
        enter   0, 0
        push    ebx

        mov     ebx, [ebp+8]            ; steps

        inc     dword [gs_walk_count]
        add     [gs_steps], ebx

        mov     eax, walk_pre
        call    print_string
        mov     eax, ebx
        call    print_int
        mov     eax, walk_post
        call    print_string
        cmp     ebx, 1
        je      .no_plural
        mov     al, 's'
        call    print_char
.no_plural:
        mov     al, '.'
        call    print_char
        call    print_nl

        pop     ebx
        leave
        ret

; ============================================================
; do_die()
;   Increments the death counter, shows the death screen, and
;   restarts the game. The program keeps running.
;   Args: none   Returns: nothing
;   Preserves: all registers except EAX
; ============================================================
do_die:
        enter   0, 0

        inc     dword [death_count]

        mov     eax, die_msg
        call    print_string
        call    print_nl
        mov     eax, die_count_msg
        call    print_string
        mov     eax, [death_count]
        call    print_int
        call    print_nl

        call    reset_game

        leave
        ret
