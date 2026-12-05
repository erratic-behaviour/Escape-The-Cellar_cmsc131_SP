; ============================================================
; objects.inc - Escape the Cellar: object table and its text
; Group AssMB | CMSC 131
;
; One 16-byte record per object, indexed by OBJ_* (game.inc):
;   address = obj_table + (index shl REC_SHIFT)
;
;   +0  dd name      +4  dd success      +8  dd fail/hint
;   +12 db requires  +13 db grants       +14 db special   +15 db danger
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
%defstr clue_a_text CLUE_A_VALUE
%defstr clue_b_text CLUE_B_VALUE
%defstr combo_shift_text COMBO_SHIFT
ok_bed          db "[OK] You lift the straw mattress and find an oil lamp. Its flame lights the cellar.", 0
ok_markings     db "[OK] By lamplight, you read the cuts in the stone: A = ", clue_a_text, ".", 0
ok_stone        db "[OK] By lamplight, you avoid the trap and take a rusty key from behind the stone.", 0
ok_door         db "[OK] The rusty key turns. The cell door swings open onto a narrow corridor.", 0
ok_plaque       db "[OK] The plaque reads: B = ", clue_b_text, ". Shift A left by ", combo_shift_text
                db " bits, then XOR with B. Enter the result in decimal.", 0
ok_lever        db "[OK] You pull the lever. The chain rattles and the vault grate rises.", 0
ok_vault        db "[OK] The lock clicks open. You take a brass exit token from the vault.", 0
ok_gate         db "[OK] The brass token fits. The gate swings open and you step into the dawn.", 0

; ---- failure / hint text -----------------------------------
; die uses fail_stone and fail_gate as its death causes.
fail_bed        db "[HINT] The straw is cold and damp. Try lifting the mattress.", 0
fail_markings   db "[HINT] It is too dark to read the scratches. Find a lamp first.", 0
fail_stone      db "You reach behind the stone in the dark. A hidden trap snaps shut.", 0
fail_door       db "[HINT] The cell door is locked. Look for a key inside the cellar.", 0
fail_plaque     db "[HINT] You can see the plaque beyond the bars. Unlock the cell door to read it.", 0
fail_lever      db "[HINT] The lever is in the corridor. Unlock the cell door to reach it.", 0
fail_vault      db "[HINT] To use the panel, raise the vault grate and read both the wall markings and the plaque.", 0
fail_gate       db "Without the token, the gate sounds an alarm. Guards rush down the corridor.", 0

; ---- the table ---------------------------------------------
;                 name         success      fail
;                 requires                                   grants           special          danger
        align   4                       ; keep the dword pointers aligned
obj_table:
        dd      nm_bed,      ok_bed,      fail_bed          ; OBJ_BED
        db      0,                                           LAMP_FLAG,       TYPE_NORMAL,  0
        dd      nm_markings, ok_markings, fail_markings     ; OBJ_WALL_MARKINGS
        db      LAMP_FLAG,                                   CLUE_A_FLAG,     TYPE_NORMAL,  0
        dd      nm_stone,    ok_stone,    fail_stone        ; OBJ_LOOSE_STONE
        db      LAMP_FLAG,                                   KEY_FLAG,        TYPE_NORMAL,  1
        dd      nm_door,     ok_door,     fail_door         ; OBJ_CELL_DOOR
        db      KEY_FLAG,                                    DOOR_OPEN_FLAG,  TYPE_NORMAL,  0
        dd      nm_plaque,   ok_plaque,   fail_plaque       ; OBJ_WALL_PLAQUE
        db      DOOR_OPEN_FLAG,                              CLUE_B_FLAG,     TYPE_NORMAL,  0
        dd      nm_lever,    ok_lever,    fail_lever        ; OBJ_LEVER
        db      DOOR_OPEN_FLAG,                              GRATE_OPEN_FLAG, TYPE_NORMAL,  0
        dd      nm_vault,    ok_vault,    fail_vault        ; OBJ_VAULT_PANEL
        db      GRATE_OPEN_FLAG | CLUE_A_FLAG | CLUE_B_FLAG, TOKEN_FLAG,      TYPE_LOCK,    0
        dd      nm_gate,     ok_gate,     fail_gate         ; OBJ_EXIT_GATE
        db      TOKEN_FLAG,                                  0,               TYPE_EXIT,    1
OBJ_TABLE_SIZE  equ $ - obj_table

; Build fails if a record is added, dropped, or the wrong size.
%if OBJ_TABLE_SIZE != OBJ_COUNT * REC_SIZE
  %error "obj_table must be OBJ_COUNT records of REC_SIZE bytes"
%endif
