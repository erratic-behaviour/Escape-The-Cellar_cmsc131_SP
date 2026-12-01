; ============================================================
; game.inc - Escape the Cellar: shared names and constants
; Group AssMB | CMSC 131
; ============================================================

; ------------------------------------------------------------
; Puzzle flag bits (stored in the single gs_flags byte)
;   *_BIT  = bit number (use with shl / bt)
;   *_FLAG = mask       (use with test / or / and + complement)
; ------------------------------------------------------------
LAMP_BIT         equ 0     ; the lamp has been found, cellar is lit
CLUE_A_BIT       equ 1     ; wall markings have been read
KEY_BIT          equ 2     ; rusty key taken from the loose stone
DOOR_OPEN_BIT    equ 3     ; cell door is unlocked
CLUE_B_BIT       equ 4     ; plaque read: second clue and the rule
GRATE_OPEN_BIT   equ 5     ; lever pulled, vault grate open
TOKEN_BIT        equ 6     ; vault opened, exit token taken
SPARE_BIT        equ 7     ; reserved for an extra puzzle

LAMP_FLAG        equ (1 << LAMP_BIT)
CLUE_A_FLAG      equ (1 << CLUE_A_BIT)
KEY_FLAG         equ (1 << KEY_BIT)
DOOR_OPEN_FLAG   equ (1 << DOOR_OPEN_BIT)
CLUE_B_FLAG      equ (1 << CLUE_B_BIT)
GRATE_OPEN_FLAG  equ (1 << GRATE_OPEN_BIT)
TOKEN_FLAG       equ (1 << TOKEN_BIT)
SPARE_FLAG       equ (1 << SPARE_BIT)

; ------------------------------------------------------------
; Combination-lock clues. The wall markings show A and the
; plaque shows B and the rule, so the text is built from these.
;   vault code = (CLUE_A_VALUE shl 2) xor CLUE_B_VALUE = 21
; ------------------------------------------------------------
%define CLUE_A_VALUE 7
%define CLUE_B_VALUE 9

; ------------------------------------------------------------
; Places (index into place_names table)
; ------------------------------------------------------------
PLACE_CELLAR     equ 0     ; where the player wakes up
PLACE_CORRIDOR   equ 1     ; beyond the cell door
PLACE_VAULT      equ 2     ; behind the vault grate
PLACE_COUNT      equ 3
START_PLACE      equ PLACE_CELLAR

; ------------------------------------------------------------
; Interactive objects (index into the object table, 0-based)
; Menu choices are one-based.
; ------------------------------------------------------------
OBJ_BED            equ 0   ; finds the lamp
OBJ_WALL_MARKINGS  equ 1   ; clue A (needs LAMP)
OBJ_LOOSE_STONE    equ 2   ; rusty key (needs LAMP, DANGER)
OBJ_CELL_DOOR      equ 3   ; needs KEY
OBJ_WALL_PLAQUE    equ 4   ; clue B (needs DOOR_OPEN)
OBJ_LEVER          equ 5   ; opens vault grate (needs DOOR_OPEN)
OBJ_VAULT_PANEL    equ 6   ; combination lock (special type 1)
OBJ_EXIT_GATE      equ 7   ; victory (special type 2, DANGER)
OBJ_COUNT          equ 8

; ------------------------------------------------------------
; 16-byte object record layout (base + index * 16)
; ------------------------------------------------------------
REC_NAME         equ 0     ; dd  pointer to name shown in menu
REC_SUCCESS      equ 4     ; dd  pointer to success text
REC_FAIL         equ 8     ; dd  pointer to failure / hint text
REC_REQUIRES     equ 12    ; db  flags required before it works
REC_GRANTS       equ 13    ; db  flags granted when it works
REC_SPECIAL      equ 14    ; db  0 normal, 1 combo lock, 2 exit
REC_DANGER       equ 15    ; db  1 = fatal if used too early
REC_SIZE         equ 16
REC_SHIFT        equ 4     ; shl by 4 = * 16

SPECIAL_NORMAL   equ 0
SPECIAL_COMBO    equ 1
SPECIAL_EXIT     equ 2

; ------------------------------------------------------------
; Menu choices
; ------------------------------------------------------------
CHOICE_QUIT      equ 0
ACTIVE_OBJ_COUNT equ OBJ_LEVER + 1
