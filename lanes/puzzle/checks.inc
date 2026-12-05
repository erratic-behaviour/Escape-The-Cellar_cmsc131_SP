%include "asm_io.inc"
%include "game.inc"

extern flags, die_reason, object_table
extern check_prereq, grant_flags, clear_flag, use_object, check_code
global _asm_main

; Return the failing test's source line to the C driver.
%macro expect 2
        cmp     %1, %2
        je      %%pass
        mov     eax, __LINE__
        jmp     .failed
%%pass:
%endmacro

%macro call_one 2
        push    dword %2
        call    %1
        add     esp, 4
%endmacro

%macro expect_object 2
        call_one use_object, object_table + %1 * REC_SIZE
        expect  eax, %2
%endmacro
