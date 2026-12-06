; Escape the Cellar puzzle routines. All arguments are cdecl dwords.

%include "asm_io.inc"
%include "game.inc"

extern  flags, die
global  check_prereq, grant_flags, clear_flag, use_object, check_code

segment .data
combo_prompt    db "[CODE] Enter the vault code:", 0
invalid_code    db "[HINT] Enter the code as a whole number.", 0
missing_code    db "[HINT] No vault code was entered.", 0

segment .text

; check_prereq(required): return EAX = 1 if every bit of required is set,
; including the empty mask, else 0. Reads one byte at flags.
; The mask is the low byte of [ebp+8]. Preserves EBX/ESI/EDI/EBP.
check_prereq:
        enter   0, 0
        mov     al, [flags]
        not     al                      ; bits for flags the player lacks
        test    al, [ebp+8]
        setz    al
        movzx   eax, al
        leave
        ret

; grant_flags(mask): OR the low byte of [ebp+8] into flags. No return value.
; Preserves EBX/ESI/EDI/EBP.
grant_flags:
        enter   0, 0
        mov     al, [ebp+8]
        or      [flags], al
        leave
        ret

; clear_flag(mask): remove only the bits in the low byte of [ebp+8]
; from flags. No return value. Preserves EBX/ESI/EDI/EBP.
clear_flag:
        enter   0, 0
        mov     al, [ebp+8]
        not     al
        and     [flags], al
        leave
        ret

; check_code(typed): return EAX = 1 if the dword matches the vault code,
; or 0 otherwise. Preserves EBX/ESI/EDI/EBP.
check_code:
        enter   0, 0
        mov     eax, CLUE_A_VALUE
        shl     eax, COMBO_SHIFT
        xor     eax, CLUE_B_VALUE
        cmp     eax, [ebp+8]
        sete    al
        movzx   eax, al
        leave
        ret

; use_object(rec): [ebp+8] points to a 16-byte object record.
; Returns OUT_OK after granting flags, OUT_HINT after printing a hint,
; OUT_DEATH after calling die(reason), or OUT_WIN after printing gate success.
; A hint and victory leave flags alone. Preserves EBX/ESI/EDI/EBP.
use_object:
        enter   0, 0
        push    ebx
        sub     esp, 4                  ; reuse one frame slot for cdecl arguments
        mov     ebx, [ebp+8]

        movzx   eax, byte [ebx + OBJ_REQ]
        mov     [esp], eax
        call    check_prereq
        test    eax, eax
        jz      .missing

        cmp     byte [ebx + OBJ_TYPE], TYPE_LOCK
        jne     .success
        test    byte [flags], TOKEN_FLAG
        jnz     .success                ; the player already opened the vault
.prompt_code:
        mov     eax, combo_prompt
        call    print_string
        call    print_nl
        call    read_int_checked
        test    edx, edx
        js      .no_code
        jz      .invalid_code
        mov     [esp], eax
        call    check_code
        test    eax, eax
        jz      .wrong_code

.success:
        mov     eax, [ebx + OBJ_OK]
        call    print_string
        call    print_nl
        cmp     byte [ebx + OBJ_TYPE], TYPE_EXIT
        je      .win
        movzx   eax, byte [ebx + OBJ_GRANT]
        mov     [esp], eax
        call    grant_flags
        mov     eax, OUT_OK
        jmp     .done

.win:
        mov     eax, OUT_WIN
        jmp     .done

.invalid_code:
        mov     eax, invalid_code
        call    print_string
        call    print_nl
        jmp     .prompt_code

.no_code:
        mov     eax, missing_code
        jmp     .hint

.missing:
        cmp     byte [ebx + OBJ_DANGER], 1
        je      .danger
        mov     eax, [ebx + OBJ_HINT]
.hint:
        call    print_string
        call    print_nl
        mov     eax, OUT_HINT
        jmp     .done

.danger:
        mov     eax, DEATH_DARK
        cmp     byte [ebx + OBJ_TYPE], TYPE_EXIT
        jne     .die
        mov     eax, DEATH_GATE
        jmp     .die

.wrong_code:
        mov     eax, DEATH_CODE
.die:
        mov     [esp], eax
        call    die
        mov     eax, OUT_DEATH

.done:
        add     esp, 4
        pop     ebx
        leave
        ret
