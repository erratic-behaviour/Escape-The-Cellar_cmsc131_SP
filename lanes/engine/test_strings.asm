; ============================================================
; test_strings.asm - lane test for ENGINE 3 (str_len, copy_text)
; Engine lane (Aparicio). Never linked into the real game.
;
; On a failed check the program exits with that check's number
; (see expect), so make stops and names it. Before every call DF is
; set with std, so a routine that skips cld scans or copies
; backwards and fails. After every call EBX/ESI/EDI/EBP must still
; hold their sentinels.
; ============================================================

%include "asm_io.inc"

        extern  str_len, copy_text
        global  _asm_main

; Stub for CONTRACT A's 32-byte input_buf. 0xAA marks bytes that
; copy_text must not touch.
INPUT_BUF_SIZE  equ 32

; expect a, b - exit with this check's number if a != b. Checks
; count from 1 in source order. (__LINE__ would give the line of
; this macro, not of the check.)
%assign CHECK 0
%macro expect 2
  %assign CHECK CHECK + 1
        cmp     %1, %2
        je      %%pass
        mov     eax, CHECK
        jmp     .failed
%%pass:
%endmacro

%macro expect_regs_kept 0
        expect  ebx, 11
        expect  esi, 22
        expect  edi, 33
        expect  ebp, 44
%endmacro

; check_len string, length
%macro check_len 2
        std
        push    dword %1
        call    str_len
        add     esp, 4
        expect  eax, %2
        expect_regs_kept
%endmacro

segment .data
empty           db 0
lamp            db "lamp", 0
long31          times 31 db "x"
                db 0
input_buf       times INPUT_BUF_SIZE db 0xAA

segment .text
_asm_main:
        push    ebx
        push    esi
        push    edi
        push    ebp
        mov     ebx, 11
        mov     esi, 22
        mov     edi, 33
        mov     ebp, 44

        check_len empty, 0
        check_len lamp, 4
        check_len long31, 31

        std
        push    dword 4
        push    dword lamp
        push    dword input_buf
        call    copy_text
        add     esp, 12
        expect  eax, 4
        expect_regs_kept
        expect  dword [input_buf], "lamp"
        expect  byte [input_buf + 4], 0xAA      ; copied exactly 4 bytes

        xor     eax, eax
.failed:
        cld                                     ; C expects DF clear
        pop     ebp
        pop     edi
        pop     esi
        pop     ebx
        ret
