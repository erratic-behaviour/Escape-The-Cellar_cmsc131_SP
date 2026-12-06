; ============================================================
; engine.asm - Escape the Cellar: string helpers (ENGINE 3, L12)
; Group AssMB | CMSC 131 | Engine lane (Aparicio)
;
; Kept apart from escape.asm so lanes/engine can test them
; without the game's _asm_main. Both are cdecl: arguments on the
; stack, caller removes them, only EAX, ECX, EDX and EFLAGS may
; change. Both clear DF first, because the caller may have left
; it set, and return with it clear.
; ============================================================

%include "asm_io.inc"

        global  str_len, copy_text

segment .text

; ============================================================
; str_len(s)
;   Counts the bytes before the terminating 0 with repne scasb.
;   Args: [ebp+8] = address of a 0-terminated string
;   Returns: EAX = length, not counting the 0
;   Preserves: EBX, ESI, EDI, EBP (ECX, EDX and EFLAGS may change)
; ============================================================
str_len:
        enter   0, 0
        push    edi

        cld
        mov     edi, [ebp+8]
        xor     eax, eax                ; AL = 0, the byte to find
        mov     ecx, -1                 ; no limit: stop only at the 0
        repne   scasb                   ; ECX drops once per byte, the 0 included
        not     ecx                     ; ECX = bytes scanned = length + 1
        dec     ecx
        mov     eax, ecx

        pop     edi
        leave
        ret

; ============================================================
; copy_text(dest, src, len)
;   Copies len bytes from src to dest with rep movsb. It does not
;   add a 0: copy len + 1 bytes to take the terminator along, or
;   write it yourself. dest must have room for len bytes, and the
;   two areas must not overlap.
;   Args: [ebp+8] = dest, [ebp+12] = src, [ebp+16] = len
;   Returns: EAX = len
;   Preserves: EBX, ESI, EDI, EBP (ECX, EDX and EFLAGS may change)
; ============================================================
copy_text:
        enter   0, 0
        push    esi
        push    edi

        cld
        mov     edi, [ebp+8]
        mov     esi, [ebp+12]
        mov     ecx, [ebp+16]
        mov     eax, ecx
        rep     movsb

        pop     edi
        pop     esi
        leave
        ret
