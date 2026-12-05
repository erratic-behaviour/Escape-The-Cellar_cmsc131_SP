%include "lanes/puzzle/checks.inc"

%macro flag_call 2
        call_one %1, %2
        expect  ebx, 11
        expect  esi, 22
        expect  edi, 33
        expect  ebp, 44
        expect  dword [flags+1], 0x3CC35AA5
%endmacro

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

        flag_call check_prereq, 0
        expect  eax, 1
        flag_call check_prereq, LAMP_FLAG
        expect  eax, 0
        expect  byte [flags], 0

        flag_call grant_flags, LAMP_FLAG
        expect  byte [flags], 0x01
        flag_call check_prereq, LAMP_FLAG
        expect  eax, 1
        flag_call grant_flags, LAMP_FLAG | KEY_FLAG
        expect  byte [flags], 0x05
        flag_call check_prereq, LAMP_FLAG | KEY_FLAG
        expect  eax, 1
        flag_call check_prereq, LAMP_FLAG | DOOR_OPEN_FLAG
        expect  eax, 0

        flag_call clear_flag, LAMP_FLAG
        expect  byte [flags], 0x04
        dump_mem 1, flags, 0

        xor     eax, eax
.failed:
        pop     ebp
        pop     edi
        pop     esi
        pop     ebx
        ret
