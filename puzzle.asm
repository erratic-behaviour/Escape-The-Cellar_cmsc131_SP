; Escape the Cellar puzzle routines. All arguments are cdecl dwords.

%include "asm_io.inc"
%include "game.inc"

extern  flags, die, object_table, repeat_texts
global  check_prereq, grant_flags, clear_flag, use_object, check_code

%defstr SLOTS_TEXT CODE_SLOTS

; Largest typed number that fits the panel: CODE_SLOTS ones (11111)
%assign MAX_TYPED 0
%rep CODE_SLOTS
  %assign MAX_TYPED MAX_TYPED * 10 + 1
%endrep

segment .data
combo_prompt    db "[CODE] The panel has only two buttons. One looks like a 1, the other like a 0.", 10
                db "It seems to have ", SLOTS_TEXT, " slots. (Type B to step back.)", 0
invalid_code    db "[HINT] Only the 1 and 0 buttons work, and there are only ", SLOTS_TEXT, " slots.", 0
vault_back      db "[HINT] You step back from the panel. It will still be here.", 0
missing_code    db "[HINT] No vault code was entered.", 0

dark_menu       db "[DARK] It's dark in here.", 10
                db "1. Use the oil lamp", 10
                db "2. Feel around the area", 10
                db "3. Go back to the cell", 0
dark_prompt     db "> ", 0
dark_bad        db "[BAD]", 10, "Invalid choice. Pick 1 to 3.", 0
dark_lit        db "[OK] You hold up the oil lamp. Its light finds a brass plaque,", 10
                db "a lever, a vault panel and, at the far end, the exit gate.", 0
dark_back       db "[HINT] You step back into the cell and pull the door shut.", 10
                db "Better not wander out there blind.", 0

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

; check_code(code): return EAX = 1 if the dword equals
; (CLUE_A_VALUE shl COMBO_SHIFT) xor CLUE_B_VALUE, or 0 otherwise. Preserves EBX/ESI/EDI/EBP.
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

; binary_code(typed): read the decimal digits of typed as the binary
; digits keyed on the panel. Returns EAX = their value, or -1 unless typed
; is 0..MAX_TYPED and every digit is 0 or 1 (at most CODE_SLOTS digits).
; shortcut: typed arrives as a decimal number, so leading zeros are gone
; and "110" counts as "0110"; read the raw token to make all 4 slots required.
; Preserves EBX/ESI/EDI/EBP.
binary_code:
        enter   0, 0
        push    ebx
        push    esi

        mov     eax, [ebp+8]
        cmp     eax, MAX_TYPED          ; unsigned: also rejects negatives
        ja      .bad
        xor     ebx, ebx                ; value so far
        mov     ecx, 1                  ; weight of the next binary digit
        mov     esi, 10
.next:
        test    eax, eax
        jz      .done
        xor     edx, edx
        div     esi                     ; EDX = lowest decimal digit
        cmp     edx, 1
        ja      .bad
        imul    edx, ecx                ; 0 or the digit's weight
        add     ebx, edx
        shl     ecx, 1
        jmp     .next
.done:
        mov     eax, ebx
        jmp     .out
.bad:
        mov     eax, -1
.out:
        pop     esi
        pop     ebx
        leave
        ret

; use_object(rec): [ebp+8] points to a 16-byte object record in object_table.
; Returns OUT_OK after granting flags, OUT_HINT after printing a hint or the
; object's repeat line (it already granted everything it grants),
; OUT_DEATH after calling die(reason), or OUT_WIN after printing gate success.
; The door (TYPE_DOOR) prints its success text, then asks what to do in the
; dark corridor; only the lamp choice grants its flag.
; A hint, a repeat and victory leave flags alone. Preserves EBX/ESI/EDI/EBP.
use_object:
        enter   0, 0
        push    ebx
        sub     esp, 4                  ; reuse one frame slot for cdecl arguments
        mov     ebx, [ebp+8]

        mov     al, [ebx + OBJ_GRANT]
        test    al, al
        jz      .not_repeat             ; the gate grants nothing
        mov     ah, [flags]
        and     ah, al
        cmp     ah, al
        jne     .not_repeat
        mov     eax, ebx                ; repeat_texts is indexed like object_table
        sub     eax, object_table
        shr     eax, REC_SHIFT - 2      ; record offset / 16 * 4
        mov     eax, [repeat_texts + eax]
        jmp     .hint

.not_repeat:
        movzx   eax, byte [ebx + OBJ_REQ]
        mov     [esp], eax
        call    check_prereq
        test    eax, eax
        jz      .missing

        cmp     byte [ebx + OBJ_TYPE], TYPE_DOOR
        je      .door
        cmp     byte [ebx + OBJ_TYPE], TYPE_LOCK
        jne     .success
.prompt_code:
        mov     eax, combo_prompt
        call    print_string
        call    print_nl
        call    read_int_checked
        test    edx, edx
        js      .no_code
%rep GAP_LINES                          ; space after the typed code
        call    print_nl
%endrep
        test    edx, edx
        jz      .letter
        mov     [esp], eax
        call    binary_code
        cmp     eax, -1
        je      .invalid_code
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

.door:
        mov     eax, [ebx + OBJ_OK]
        call    print_string
        call    print_nl
.dark_ask:
        mov     eax, dark_menu
        call    print_string
        call    print_nl
        mov     eax, dark_prompt
        call    print_string
        call    read_int_checked
        test    edx, edx
        js      .dark_eof
%rep GAP_LINES                          ; space after the typed choice
        call    print_nl
%endrep
        test    edx, edx
        jz      .dark_bad
        cmp     eax, 1
        je      .dark_lamp
        cmp     eax, 2
        je      .dark_feel
        cmp     eax, 3
        jne     .dark_bad
        mov     eax, dark_back
        jmp     .hint
.dark_bad:
        mov     eax, dark_bad
        call    print_string
        call    print_nl
        jmp     .dark_ask
.dark_lamp:
        mov     eax, dark_lit
        call    print_string
        call    print_nl
        movzx   eax, byte [ebx + OBJ_GRANT]
        mov     [esp], eax
        call    grant_flags
        mov     eax, OUT_OK
        jmp     .done
.dark_feel:
        mov     eax, DEATH_FEEL
        jmp     .die
.dark_eof:
        call    print_nl
        mov     eax, OUT_HINT           ; the main loop sees the end of input next
        jmp     .done

.letter:
        or      eax, 0x20               ; B or b: back to the main menu
        cmp     eax, 'b'
        jne     .invalid_code
        mov     eax, vault_back
        jmp     .hint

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
