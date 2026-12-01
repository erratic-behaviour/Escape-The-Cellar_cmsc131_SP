; ============================================================
; objects.inc - Escape the Cellar: object table and its text
; Group AssMB | CMSC 131
;
; One 16-byte record per object, indexed by OBJ_* (game.inc):
;   address = obj_table + (index shl REC_SHIFT)
;
;   +0  dd name      +4  dd success      +8  dd fail/hint
;   +12 db requires  +13 db grants       +14 db special   +15 db danger
;
; Lines are kept under 72 columns; 10 is a newline inside a string.
; The clue numbers come from game.inc so the text and the lock
; can't drift apart.
; ============================================================

%defstr CLUE_A_TEXT CLUE_A_VALUE
%defstr CLUE_B_TEXT CLUE_B_VALUE

segment .data

; ---- names (shown in the menu) -----------------------------
nm_bed          db "Search the bed", 0
nm_markings     db "Read the wall markings", 0
nm_stone        db "Pry at the loose stone", 0
nm_door         db "Try the cell door", 0
nm_plaque       db "Read the wall plaque", 0
nm_lever        db "Pull the lever", 0
nm_vault        db "Use the vault panel", 0
nm_gate         db "Open the exit gate", 0

; ---- success text ------------------------------------------
ok_bed          db "You dig through the rotten straw and find an oil lamp and a", 10
                db "flint. The lamp sputters to life, and the cellar comes into view.", 0
ok_markings     db "By lamplight the scratches turn into words, left by an old", 10
                db "prisoner: 'A = ", CLUE_A_TEXT, ". Remember it.'", 0
ok_stone        db "The lamp shows iron jaws set behind the stone. You reach around", 10
                db "them, and your fingers close on a rusty key.", 0
ok_door         db "The rusty key grinds in the lock, then turns. The cell door", 10
                db "creaks open onto a narrow corridor.", 0
ok_plaque       db "A brass plaque in the corridor reads:", 10
                db "  'B = ", CLUE_B_TEXT, ". The vault obeys the keeper's rule:", 10
                db "   shift A left by two, then XOR it with B.'", 0
ok_lever        db "You haul the lever down. Chains rattle somewhere ahead, and the", 10
                db "iron grate over the vault rises.", 0
ok_vault        db "The panel clicks and swings open. Inside lies a bronze exit token.", 0
ok_gate         db "The token drops into the slot. Gears turn, the gate lifts, and", 10
                db "you step out into the cold night air. You are free!", 0

; ---- failure / hint text -----------------------------------
; Records with danger = 1 kill the player with this text.
fail_bed        db "There is nothing else in the bed but straw.", 0
fail_markings   db "You feel scratches in the wall, but it is too dark to read", 10
                db "them. If only you had some light.", 0
fail_stone      db "You reach blindly into the gap behind the stone. Iron jaws", 10
                db "snap shut on your arm. The trap was waiting in the dark.", 0
fail_door       db "The cell door is locked tight. Its keyhole is crusted with rust.", 0
fail_plaque     db "Through the bars you glimpse a brass plaque down the corridor,", 10
                db "too far away to read.", 0
fail_lever      db "A lever sits in the corridor, just beyond your reach through", 10
                db "the bars.", 0
fail_vault      db "The vault panel will not budge. You need the grate open and", 10
                db "both clues before you can work out its code.", 0
fail_gate       db "You heave at the gate with no token. An alarm bell clangs, and", 10
                db "boots thunder down the corridor. The guards have found you.", 0

; ---- the table ---------------------------------------------
;                 name         success      fail
;                 requires                                   grants           special          danger
        align   4                       ; keep the dword pointers aligned
obj_table:
        dd      nm_bed,      ok_bed,      fail_bed          ; OBJ_BED
        db      0,                                           LAMP_FLAG,       SPECIAL_NORMAL,  0
        dd      nm_markings, ok_markings, fail_markings     ; OBJ_WALL_MARKINGS
        db      LAMP_FLAG,                                   CLUE_A_FLAG,     SPECIAL_NORMAL,  0
        dd      nm_stone,    ok_stone,    fail_stone        ; OBJ_LOOSE_STONE
        db      LAMP_FLAG,                                   KEY_FLAG,        SPECIAL_NORMAL,  1
        dd      nm_door,     ok_door,     fail_door         ; OBJ_CELL_DOOR
        db      KEY_FLAG,                                    DOOR_OPEN_FLAG,  SPECIAL_NORMAL,  0
        dd      nm_plaque,   ok_plaque,   fail_plaque       ; OBJ_WALL_PLAQUE
        db      DOOR_OPEN_FLAG,                              CLUE_B_FLAG,     SPECIAL_NORMAL,  0
        dd      nm_lever,    ok_lever,    fail_lever        ; OBJ_LEVER
        db      DOOR_OPEN_FLAG,                              GRATE_OPEN_FLAG, SPECIAL_NORMAL,  0
        dd      nm_vault,    ok_vault,    fail_vault        ; OBJ_VAULT_PANEL
        db      GRATE_OPEN_FLAG | CLUE_A_FLAG | CLUE_B_FLAG, TOKEN_FLAG,      SPECIAL_COMBO,   0
        dd      nm_gate,     ok_gate,     fail_gate         ; OBJ_EXIT_GATE
        db      TOKEN_FLAG,                                  0,               SPECIAL_EXIT,    1
OBJ_TABLE_SIZE  equ $ - obj_table

; Build fails if a record is added, dropped, or the wrong size.
%if OBJ_TABLE_SIZE != OBJ_COUNT * REC_SIZE
  %error "obj_table must be OBJ_COUNT records of REC_SIZE bytes"
%endif
