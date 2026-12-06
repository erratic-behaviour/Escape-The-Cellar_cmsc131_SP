; ============================================================
; escape.asm - Escape the Cellar: main loop and menu
; Group AssMB | CMSC 131
;
; Build (Linux / elf32), using the course Makefile pattern:
;   nasm -f elf32 -d ELF_TYPE escape.asm -o escape.o
; ============================================================

%include "asm_io.inc"
%include "game.inc"
        extern  object_table, use_object, str_len, copy_text
        extern  flags, input_buf, death_count, restart_game, get_deaths
        extern  show_intro, show_victory
        global  print_menu, read_choice, lookup_object

; ------------------------------------------------------------
segment .data
; ------------------------------------------------------------
title_msg       db "=== ESCAPE THE CELLAR ===", 0
menu_head       db "[MENU]", 0
menu_separator  db ". ", 0
prompt_msg      db "> ", 0
invalid_msg     db "[BAD]", 10, "Invalid choice. Pick 1 to 8.", 0
st_place        db "Place: ", 0
st_deaths       db " | Deaths: ", 0

place_cellar    db "Cellar", 0
place_corridor  db "Corridor", 0
place_vault     db "Vault", 0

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
        call    restart_game

        mov     eax, title_msg
        call    print_string
        call    print_nl
        call    show_intro

.main_loop:
        call    print_status
        call    print_menu
        call    read_choice

        test    eax, eax
        jz      .finish                 ; end of input

        push    eax
        call    lookup_object
        add     esp, 4
        push    eax                     ; the record, for both calls below
        call    remember_choice
        call    use_object
        add     esp, 4
        cmp     eax, OUT_WIN
        jne     .main_loop

        call    get_deaths
        push    eax
        call    show_victory
        add     esp, 4

.finish:
        popa
        mov     eax, 0                  ; return 0 to the C driver
        leave
        ret

; ============================================================
; lookup_object(choice): return the selected record address in EAX,
; or zero for an invalid one-based choice. Preserves EBX/ESI/EDI/EBP.
; ============================================================
lookup_object:
        enter   0, 0
        mov     eax, [ebp+8]
        dec     eax
        cmp     eax, OBJ_COUNT
        jae     .invalid
        shl     eax, REC_SHIFT
        add     eax, object_table
        leave
        ret
.invalid:
        xor     eax, eax
        leave
        ret

; ============================================================
; print_status()
;   Prints the furthest accessible place and the cumulative death count.
;   Args: none   Returns: nothing
;   Preserves: all registers except EAX
; ============================================================
print_status:
        enter   0, 0

        call    print_nl
        mov     eax, st_place
        call    print_string
        mov     eax, place_vault
        test    byte [flags], GRATE_OPEN_FLAG
        jnz     .place
        mov     eax, place_corridor
        test    byte [flags], DOOR_OPEN_FLAG
        jnz     .place
        mov     eax, place_cellar
.place:
        call    print_string

        mov     eax, st_deaths
        call    print_string
        call    get_deaths
        call    print_int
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
        lea     eax, [ebx + 1]
        call    print_int
        mov     eax, menu_separator
        call    print_string
        mov     eax, ebx
        shl     eax, REC_SHIFT
        mov     eax, [object_table + eax + OBJ_NAME]
        call    print_string
        call    print_nl
        inc     ebx
        cmp     ebx, OBJ_COUNT
        jb      .next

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
;   Prompts until the player enters an integer 1..OBJ_COUNT or reaches EOF.
;   Args: none
;   Returns: EAX = validated choice, or 0 at EOF
;   Preserves: EBX, ESI, EDI, EBP
; ============================================================
read_choice:
        enter   0, 0
.retry:
        mov     eax, prompt_msg
        call    print_string
        call    read_int_checked
        test    edx, edx
        js      .eof
        jz      .invalid
        cmp     eax, 1
        jl      .invalid
        cmp     eax, OBJ_COUNT
        jg      .invalid
        leave
        ret
.invalid:
        mov     eax, invalid_msg
        call    print_string
        call    print_nl
        jmp     .retry

.eof:
        call    print_nl
        xor     eax, eax
        leave
        ret
