; ============================================================
; data.asm - Escape the Cellar: object table and object text
; Group AssMB | CMSC 131 | Content lane (Escabarte)
;
; CONTENT 1 and CONTENT 2. Exports object_table and
; object_table_end. Every value comes from CONTRACT A.
;
; Record layout, 16 bytes per object (CONTRACT A):
;   address = object_table + (index shl 4), index = menu number - 1
;
;   offset  size  field       meaning
;   +0      dd    OBJ_NAME    pointer to the name shown in the menu
;   +4      dd    OBJ_OK      pointer to the success text ([OK] ...)
;   +8      dd    OBJ_HINT    pointer to the hint text ([HINT] ...)
;   +12     db    OBJ_REQ     flags needed before the object works
;   +13     db    OBJ_GRANT   flags granted when it works
;   +14     db    OBJ_TYPE    0 normal, 1 combination lock, 2 exit
;   +15     db    OBJ_DANGER  1 = using it too early asks (hint text), then can kill
; ============================================================

%include "asm_io.inc"
%include "game.inc"

%macro OBJ 7                    ; name, ok, hint, req, grant, type, danger
        dd      %1, %2, %3
        db      %4, %5, %6, %7
%endmacro

; ---- CONTRACT A: combination lock clues --------------------
%defstr CLUE_A_TEXT CLUE_A_VALUE
%defstr CLUE_B_TEXT CLUE_B_VALUE
%defstr SHIFT_TEXT  COMBO_SHIFT

segment .data
        global  object_table, object_table_end

; ---- 1. Bed ------------------------------------------------
nm_bed          db "Search the straw bed", 0
ok_bed          db "[OK] Under the damp straw your hand closes on an old oil lamp.", 10
                db "You light it, and a weak yellow glow fills the cellar.", 0
hint_bed        db "[HINT] Only damp straw is left. Look around the cellar.", 0

; ---- 2. Wall markings (shows clue A) -----------------------
nm_markings     db "Read the wall markings", 0
ok_markings     db "[OK] In the lamplight you read deep scratches in the wall:", 10
                db "a ", CLUE_A_TEXT, " with what seems to be ", SHIFT_TEXT, " arrows above it, pointing left.", 10
                db "Each arrow is half as long as the ", CLUE_A_TEXT, ". So, move it by ", SHIFT_TEXT, " to the left?", 0
hint_markings   db "[HINT] Your fingers find scratches in the stone, but it is", 10
                db "too dark to read them. You need some light.", 0

; ---- 3. Loose stone (danger: fatal in the dark) ------------
nm_stone        db "Pry at the loose stone", 0
ok_stone        db "[OK] You work the stone free. The lamp shows an iron trap", 10
                db "in the gap, and behind it a rusty key. You lift the key out.", 0
hint_stone      db "[HINT] Am I really going to put my hand inside a dark hole??!", 10
                db "What if there's a flesh-eating thingamajig in there??", 0

; ---- 4. Cell door ------------------------------------------
nm_door         db "Try the cell door", 0
ok_door         db "[OK] The rusty key turns with a screech. The cell door", 10
                db "swings open onto a narrow corridor.", 0
hint_door       db "[HINT] The cell door is locked. Its keyhole is as rusty", 10
                db "as everything else down here.", 0

; ---- 5. Wall plaque (shows clue B and the rule) ------------
nm_plaque       db "Read the wall plaque", 0
ok_plaque       db "[OK] A brass plaque in the corridor reads: THE SECOND NUMBER", 10
                db "IS ", CLUE_B_TEXT, ". XOR IT WITH THE FIRST, ONCE IT HAS MOVED.", 0
hint_plaque     db "[HINT] Through the bars you can see a plaque on the corridor", 10
                db "wall. If only you could get past this cell door to take a", 10
                db "better look at the plaque.", 0

; ---- 6. Lever ----------------------------------------------
nm_lever        db "Pull the lever", 0
ok_lever        db "[OK] You haul the heavy lever down. Chains rattle inside the", 10
                db "walls, and the iron grate in front of the vault rises.", 0
hint_lever      db "[HINT] A lever sticks out of the corridor wall, beyond the", 10
                db "bars and out of reach.", 0

; ---- 7. Vault panel (combination lock) ---------------------
nm_vault        db "Use the vault panel", 0
ok_vault        db "[OK] The lock clicks and the vault door swings open. Inside", 10
                db "lies a bronze token stamped with the shape of a gate.", 0
hint_vault      db "[HINT] You cannot work the vault yet. The grate must be up,", 10
                db "and you need both numbers before you try a code.", 0

; ---- 8. Exit gate (danger: alarm without the token) --------
nm_gate         db "Open the exit gate", 0
ok_gate         db "[OK] The token drops into the slot by the gate, and a bolt", 10
                db "slides back somewhere in the stone.", 0
hint_gate       db "[HINT] The exit gate has an empty slot the size of a coin. Am I", 10
                db "really going to rattle a locked gate right under the guards' noses??", 0

; ---- the table (row order = menu numbers 1..8) -------------
;               name         ok           hint           req                         grant       type         danger
        align   4                       ; keep the dword pointers aligned
object_table:
        OBJ     nm_bed,      ok_bed,      hint_bed,      0,                                       LAMP_FLAG,       TYPE_NORMAL, 0
        OBJ     nm_markings, ok_markings, hint_markings, LAMP_FLAG,                               CLUE_A_FLAG,     TYPE_NORMAL, 0
        OBJ     nm_stone,    ok_stone,    hint_stone,    LAMP_FLAG,                               KEY_FLAG,        TYPE_NORMAL, 1
        OBJ     nm_door,     ok_door,     hint_door,     KEY_FLAG,                                DOOR_OPEN_FLAG,  TYPE_DOOR,   0
        OBJ     nm_plaque,   ok_plaque,   hint_plaque,   DOOR_OPEN_FLAG,                          CLUE_B_FLAG,     TYPE_NORMAL, 0
        OBJ     nm_lever,    ok_lever,    hint_lever,    DOOR_OPEN_FLAG,                          GRATE_OPEN_FLAG, TYPE_NORMAL, 0
        OBJ     nm_vault,    ok_vault,    hint_vault,    GRATE_OPEN_FLAG | CLUE_A_FLAG | CLUE_B_FLAG, TOKEN_FLAG, TYPE_LOCK,   0
        OBJ     nm_gate,     ok_gate,     hint_gate,     TOKEN_FLAG,                              0,               TYPE_EXIT,   1
object_table_end:

; The build fails if a row is added, dropped or the wrong size.
%if (object_table_end - object_table) != OBJ_COUNT * REC_SIZE
  %error "object_table must be OBJ_COUNT records of REC_SIZE bytes"
%endif

; ---- repeat lines ------------------------------------------
; use_object prints one of these instead of doing an object
; again once it has granted everything it grants. One line each,
; so the [HINT] marker line is the whole text.
again_bed       db "[HINT] You've already searched the straw bed. Are you okay?", 0
again_markings  db "[HINT] Still ", CLUE_A_TEXT, ". The scratches haven't changed since you last looked.", 0
again_stone     db "[HINT] The gap behind the stone is empty now. Keep your hand out of it.", 0
again_door      db "[HINT] The cell door is already open. You walk through it twice for fun.", 0
again_plaque    db "[HINT] The plaque says what it said before. Brass rarely changes its mind.", 0
again_lever     db "[HINT] The lever is already down. You tug it anyway. It is very down.", 0
again_vault     db "[HINT] The vault is empty. You already took the token. Check your pockets.", 0

; Same row order as object_table. The gate grants nothing and
; ends the game, so it can never repeat.
        global  repeat_texts
        align   4
repeat_texts:
        dd      again_bed, again_markings, again_stone, again_door
        dd      again_plaque, again_lever, again_vault, 0
%if ($ - repeat_texts) != OBJ_COUNT * 4
  %error "repeat_texts must have OBJ_COUNT entries"
%endif
