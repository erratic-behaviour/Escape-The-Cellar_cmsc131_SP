; ============================================================
; screens.asm - Escape the Cellar: intro, death and victory screens
; Group AssMB | CMSC 131 | Content lane (Escabarte)
;
; Implements the CONTRACT B screen routines. All three are cdecl:
; arguments on the stack, caller removes them, EBX/ESI/EDI/EBP
; preserved. They only call Carter's print routines, which save
; every register, so EAX is preserved too.
;
; Output markers (CONTRACT B): the death screen starts with a
; [DEAD] line and the victory screen with "[WIN] deaths=N". No
; other line printed here starts with '['.
; ============================================================

%include "asm_io.inc"
%include "game.inc"

segment .data

intro_text      db "You wake on a pile of damp straw. The air smells of mould and", 10
                db "old iron, and the dark is total. Somewhere above, a door slams", 10
                db "and footsteps fade away. You are locked in the cellar.", 10, 10
                db "From what you can make out, you're inside a jail cell like", 10
                db "those you've seen in cartoons. There's light coming out of a", 10
                db "gate on the other side of the bars. That could be the exit.", 10, 10
                db "Feel your way around. Use things in the right order, and think", 10
                db "before you reach into the dark: one wrong move here is fatal.", 0

dead_marker     db "[DEAD]", 0
dead_title      db "*** YOU DIED ***", 0

death_dark      db "You reached into the dark behind the loose stone. Iron jaws", 10
                db "snapped shut on your arm. Without a light you never saw the trap.", 0
death_gate      db "You pulled at the exit gate with no token. An alarm bell rang,", 10
                db "and the guards arrived before you could run.", 0
death_code      db "You entered the wrong code. The vault panel hissed, and the", 10
                db "trap inside was released.", 0
death_feel      db "You felt your way along the corridor wall. Your foot came down", 10
                db "on nothing, and you fell into a pit nobody had told you about.", 0
death_unknown   db "Something in the cellar killed you.", 0

; Indexed by reason - 1, so reason r is at death_texts + (r - 1) * 4
death_texts     dd death_dark, death_gate, death_code, death_feel
DEATH_TEXT_COUNT equ ($ - death_texts) / 4

dead_footer     db "Everything you found is lost. You wake up in the cellar again.", 0

win_marker      db "[WIN] deaths=", 0
win_text        db "The token drops into the slot and the gate grinds open. Cold", 10
                db "night air hits your face. You climb out of the cellar and run.", 10
                db "*** YOU ESCAPED ***", 0

segment .text
        global  show_intro, show_death, show_victory

; ============================================================
; show_intro()
;   Prints the opening story, once, at the start of the game.
;   Args: none   Returns: nothing
;   Preserves: all registers (EFLAGS may change)
; ============================================================
show_intro:
        enter   0, 0
        push    eax
        mov     eax, intro_text
        call    print_string
        call    print_nl
        pop     eax
        leave
        ret

; ============================================================
; show_death(reason)
;   Prints the death screen: [DEAD], a title with a blank line
;   above and below it, what killed the player, and a line
;   saying progress is lost.
;   Args: [ebp+8] = reason, DEATH_DARK..DEATH_FEEL (dword).
;         Any other value prints a generic death text.
;   Returns: nothing
;   Preserves: all registers (EFLAGS may change)
; ============================================================
show_death:
        enter   0, 0
        push    eax

        mov     eax, dead_marker
        call    print_string
        call    print_nl
        call    print_nl                ; one blank line above and below the title
        mov     eax, dead_title
        call    print_string
        call    print_nl
        call    print_nl

        mov     eax, [ebp+8]            ; reason
        dec     eax                     ; 1-based reason -> table index
        cmp     eax, DEATH_TEXT_COUNT
        jae     .unknown                ; unsigned: also rejects reason 0
        mov     eax, [death_texts + eax*4]
        jmp     .print
.unknown:
        mov     eax, death_unknown
.print:
        call    print_string
        call    print_nl

        mov     eax, dead_footer
        call    print_string
        call    print_nl

        pop     eax
        leave
        ret

; ============================================================
; show_victory(deaths)
;   Prints "[WIN] deaths=N", then the victory text.
;   Args: [ebp+8] = number of deaths this game (dword)
;   Returns: nothing
;   Preserves: all registers (EFLAGS may change)
; ============================================================
show_victory:
        enter   0, 0
        push    eax

        mov     eax, win_marker
        call    print_string
        mov     eax, [ebp+8]            ; deaths
        call    print_int
        call    print_nl

        mov     eax, win_text
        call    print_string
        call    print_nl

        pop     eax
        leave
        ret
