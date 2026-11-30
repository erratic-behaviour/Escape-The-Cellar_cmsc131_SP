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
; Text is placeholder (Day 1). Content replaces the strings on
; Day 2; the record bytes below are the frozen puzzle chain.
; ============================================================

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
ok_bed          db "[TODO] Under the straw you find an old oil lamp. You light it.", 0
ok_markings     db "[TODO] Scratched into the wall: the first clue number (CLUE_A).", 0
ok_stone        db "[TODO] Behind the stone lies a rusty key. You take it.", 0
ok_door         db "[TODO] The key turns. The cell door swings open.", 0
ok_plaque       db "[TODO] The plaque gives the second clue (CLUE_B) and the rule.", 0
ok_lever        db "[TODO] Gears grind. The vault grate rises.", 0
ok_vault        db "[TODO] The panel clicks open. Inside is the exit token.", 0
ok_gate         db "[TODO] The token fits. The gate opens and you escape!", 0

; ---- failure / hint text -----------------------------------
; Records with danger = 1 kill the player with this text.
fail_bed        db "[TODO] Nothing else here.", 0
fail_markings   db "[TODO] It is too dark to read anything.", 0
fail_stone      db "[TODO] You reach into the dark. A trap snaps shut on your hand.", 0
fail_door       db "[TODO] The door is locked.", 0
fail_plaque     db "[TODO] It is beyond the bars, out of reach.", 0
fail_lever      db "[TODO] It is beyond the bars, out of reach.", 0
fail_vault      db "[TODO] A grate blocks the panel. You still need both clues.", 0
fail_gate       db "[TODO] No token. The alarm sounds and the guards arrive.", 0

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
