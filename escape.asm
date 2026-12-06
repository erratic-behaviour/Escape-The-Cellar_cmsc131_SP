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

        extern  use_object, restart_game, get_deaths, gs_place
        extern  str_len, copy_text, input_buf

INPUT_BUF_SIZE  equ 32          ; CONTRACT A: input_buf is 32 bytes

; ------------------------------------------------------------
segment .data
; ------------------------------------------------------------
title_msg       db "=== ESCAPE THE CELLAR ===", 0
menu_head       db "What do you do?", 0
menu_indent     db "  ", 0
menu_separator  db ") ", 0
menu_quit       db "  0) Quit", 0
prompt_msg      db "> ", 0
invalid_msg     db "Invalid choice. Pick 0 to 8.", 0

victory_msg     db "*** YOU ESCAPED THE CELLAR ***", 0
death_total_msg db "Total deaths: ", 0
bye_msg         db "You give up. Goodbye.", 0

st_place        db "[Place: ", 0
st_deaths       db " | Deaths: ", 0
st_end          db "]", 0

place_cellar    db "Cellar", 0
place_corridor  db "Corridor", 0
place_vault     db "Vault", 0

; Indexed by PLACE_* (base + index * 4)
place_names     dd place_cellar, place_corridor, place_vault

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

        call    restart_game

        mov     eax, title_msg
        call    print_string
        call    print_nl

.main_loop:
        call    print_status
        call    print_menu
        call    read_choice

        cmp     eax, CHOICE_QUIT
        je      .quit

        dec     eax                     ; convert menu choice to object index
        shl     eax, REC_SHIFT
        add     eax, obj_table
        push    eax                     ; the record, for both calls below
        call    remember_choice
        call    use_object
        add     esp, 4
        cmp     eax, OUT_WIN
        jne     .main_loop

        mov     eax, victory_msg
        call    print_string
        call    print_nl
        call    print_death_total
        jmp     .finish

.quit:
        mov     eax, bye_msg
        call    print_string
        call    print_nl

.finish:
        popa
        mov     eax, 0                  ; return 0 to the C driver
        leave
        ret

; ============================================================
; print_status()
;   Prints: [Place: X | Deaths: n]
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

        mov     eax, st_deaths
        call    print_string
        call    get_deaths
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
        push    ebx

        mov     eax, menu_head
        call    print_string
        call    print_nl
        xor     ebx, ebx
.next:
        mov     eax, menu_indent
        call    print_string
        lea     eax, [ebx + 1]
        call    print_int
        mov     eax, menu_separator
        call    print_string
        mov     eax, ebx
        shl     eax, REC_SHIFT
        mov     eax, [obj_table + eax + OBJ_NAME]
        call    print_string
        call    print_nl
        inc     ebx
        cmp     ebx, ACTIVE_OBJ_COUNT
        jb      .next

        mov     eax, menu_quit
        call    print_string
        call    print_nl

        pop     ebx
        leave
        ret

; ============================================================
; remember_choice(record)
;   Copies the chosen object's menu name into input_buf, using
;   str_len for its length and copy_text for the bytes. A name
;   longer than INPUT_BUF_SIZE - 1 is cut; input_buf always ends
;   with a 0.
;   Args: [ebp+8] = address of the object's record
;   Returns: nothing
;   Preserves: EBX, ESI, EDI, EBP (EAX, ECX, EDX may change)
; ============================================================
remember_choice:
        enter   0, 0

        mov     eax, [ebp+8]
        push    dword [eax + OBJ_NAME]
        call    str_len                 ; EAX = length of the name
        add     esp, 4

        cmp     eax, INPUT_BUF_SIZE - 1
        jbe     .fits
        mov     eax, INPUT_BUF_SIZE - 1 ; leave room for the 0
.fits:
        mov     byte [input_buf + eax], 0

        mov     edx, [ebp+8]
        push    eax                     ; len
        push    dword [edx + OBJ_NAME]  ; src
        push    dword input_buf         ; dest
        call    copy_text
        add     esp, 12

        leave
        ret

; ============================================================
; read_choice()
;   Prompts until the player enters an integer 0..ACTIVE_OBJ_COUNT.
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
        cmp     eax, ACTIVE_OBJ_COUNT
        ja      .invalid                ; unsigned comparison rejects negatives
        leave
        ret
.invalid:
        mov     eax, invalid_msg
        call    print_string
        call    print_nl
        jmp     .retry

; ============================================================
; print_death_total()
;   Prints the cumulative total on the victory screen.
;   Args: none   Returns: nothing
;   Preserves: all registers except EAX
; ============================================================
print_death_total:
        enter   0, 0

        mov     eax, death_total_msg
        call    print_string
        call    get_deaths
        call    print_int
        call    print_nl

        leave
        ret
