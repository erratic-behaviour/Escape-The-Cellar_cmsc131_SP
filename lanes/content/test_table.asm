; ============================================================
; test_table.asm - lane test driver for data.asm (CONTENT 1/2)
; Content lane (Escabarte). Never linked into the real game.
;
; Walks object_table the way the engine will, with
; object_table + (index shl 4), and prints one line per row:
;
;   row N req=R grant=G type=T danger=D ok=yes hint=yes | name
;
; ok=yes means the success text starts with "[OK]", hint=yes
; means the hint text starts with "[HINT]". Then it prints the
; table size and both clue texts. table.expected holds the
; CONTRACT A values this output must match.
; ============================================================

%include "asm_io.inc"

        extern  object_table, object_table_end

OBJ_NAME        equ 0
OBJ_OK          equ 4
OBJ_HINT        equ 8
OBJ_REQ         equ 12
OBJ_GRANT       equ 13
OBJ_TYPE        equ 14
OBJ_DANGER      equ 15
OBJ_COUNT       equ 8

ROW_MARKINGS    equ 1           ; index of the clue A row
ROW_PLAQUE      equ 4           ; index of the clue B row

; print_label text - print a fixed string
%macro print_label 1
        mov     eax, %1
        call    print_string
%endmacro

; print_field label, offset - print label then a record byte
%macro print_field 2
        print_label %1
        movzx   eax, byte [esi + %2]
        call    print_int
%endmacro

segment .data
lbl_row         db "row ", 0
lbl_req         db " req=", 0
lbl_grant       db " grant=", 0
lbl_type        db " type=", 0
lbl_danger      db " danger=", 0
lbl_ok          db " ok=", 0
lbl_hint        db " hint=", 0
lbl_bar         db " | ", 0
lbl_size        db "size=", 0
lbl_clue_a      db "clue A text:", 0
lbl_clue_b      db "clue B text:", 0
yes             db "yes", 0
no              db "no", 0
prefix_ok       db "[OK]"
PREFIX_OK_LEN   equ $ - prefix_ok
prefix_hint     db "[HINT]"
PREFIX_HINT_LEN equ $ - prefix_hint

segment .text
        global  _asm_main

_asm_main:
        enter   0, 0
        pusha

        xor     ebx, ebx                ; ebx = row index
.row:
        mov     esi, ebx
        shl     esi, 4                  ; index * 16
        add     esi, object_table       ; esi = this row's record

        print_label lbl_row
        lea     eax, [ebx + 1]          ; menu number
        call    print_int
        print_field lbl_req,    OBJ_REQ
        print_field lbl_grant,  OBJ_GRANT
        print_field lbl_type,   OBJ_TYPE
        print_field lbl_danger, OBJ_DANGER

        print_label lbl_ok
        push    dword PREFIX_OK_LEN
        push    dword prefix_ok
        push    dword [esi + OBJ_OK]
        call    starts_with
        add     esp, 12
        call    print_yes_no

        print_label lbl_hint
        push    dword PREFIX_HINT_LEN
        push    dword prefix_hint
        push    dword [esi + OBJ_HINT]
        call    starts_with
        add     esp, 12
        call    print_yes_no

        print_label lbl_bar
        mov     eax, [esi + OBJ_NAME]
        call    print_string
        call    print_nl

        inc     ebx
        cmp     ebx, OBJ_COUNT
        jb      .row

        ; size from the two exported labels, resolved by the linker
        print_label lbl_size
        mov     eax, object_table_end
        sub     eax, object_table
        call    print_int
        call    print_nl

        print_label lbl_clue_a
        call    print_nl
        mov     eax, [object_table + ROW_MARKINGS * 16 + OBJ_OK]
        call    print_string
        call    print_nl

        print_label lbl_clue_b
        call    print_nl
        mov     eax, [object_table + ROW_PLAQUE * 16 + OBJ_OK]
        call    print_string
        call    print_nl

        popa
        mov     eax, 0
        leave
        ret

; ------------------------------------------------------------
; starts_with(text, prefix, len) -> eax = 1 if text begins
; with the len bytes at prefix, else 0. cdecl, keeps ESI/EDI.
; ------------------------------------------------------------
starts_with:
        enter   0, 0
        push    esi
        push    edi
        mov     esi, [ebp + 8]          ; text
        mov     edi, [ebp + 12]         ; prefix
        mov     ecx, [ebp + 16]         ; len
        cld
        repe    cmpsb                   ; stops at the first byte that differs
        mov     eax, 0
        jne     .done
        mov     eax, 1
.done:
        pop     edi
        pop     esi
        leave
        ret

; print_yes_no: prints "yes" if eax is nonzero, else "no"
print_yes_no:
        test    eax, eax
        mov     eax, yes
        jnz     .print
        mov     eax, no
.print:
        call    print_string
        ret
