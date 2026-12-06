.org $8000
start:
    JSR keyboardStartup
    LDR acc BIOSStartup
    PUSH acc
    LDR acc "\n"
    PUSH acc
    JSR printWithEnd
lineStart:
    LDR acc LineCall
    PUSH acc
    JSR print
getChar:
    JSR keyboardInput
    POP r2
    LDR acc r2
    PUSH acc
    JSR keyboardSpecialCharFix
    POP r2
    JEQ r2 getChar
    LDR acc r2
    STM acc $0500
    LDM acc $0500
    PUSH acc
    JSR outChar
    JMP getChar
loop:
    JMP loop
TermOut             = $6002
TermClock           = $6003
outChar:
    POP r0
    POP r1
    PUSH r0
    STM r1 TermOut
    LDR r1 $FFFF
    STM r1 TermClock
    POP r0
    PUSH r0
    RSR
print:
    POP r0
    POP r2
    PUSH r0
    LDM r3 r2
printLoop:
    LDR acc r3
    SUB 0
    JNE acc printLooptrue
    JMP printLoopend
printLooptrue:
        LDM r3 r2
    LDR acc r2
    ADD 1
    LDR r2 acc
    LDR acc r3
    PUSH acc
    JSR outChar
    JMP printLoop
printLoopend:
    POP r0
    PUSH r0
    RSR
printWithEnd:
    POP r0
    POP r4
    POP r2
    PUSH r0
    LDR acc r2
    PUSH acc
    JSR print
    LDR acc r4
    PUSH acc
    JSR outChar
    POP r0
    PUSH r0
    RSR
KeyboardStart       = $7000
KeyboardEnd         = $7100
keyboardStartup:
    POP r0
    PUSH r0
    LDR acc KeyboardStart
    STM acc $0501
    LDR acc $0000
    STM acc $0502
    POP r0
    PUSH r0
    RSR
keyboardInput:
    POP r0
    PUSH r0
    LDM acc $0501
    LDR r0 acc
    LDM r1 r0 
keyboardCheckZero:
    LDR acc r1
    SUB 0
    JEQ acc keyboardCheckZerotrue
    JMP keyboardCheckZeroend
keyboardCheckZerotrue:
    POP r0
    LDR acc 0
    PUSH acc
    PUSH r0
    RSR
keyboardCheckZeroend:
    LDR acc r1
    ADD KeyboardMap
    SUB 1
    LDR r1 acc
    LDM r2 r1 
keyboardCheckShift:
    LDM acc $0502
    SUB 0
    JNE acc keyboardCheckShifttrue
    JMP keyboardCheckShiftend
keyboardCheckShifttrue:
    LDR acc r2
    RTS 8
    LDR r2 acc
keyboardCheckShiftend:
.word $FF02
    LDR acc r2
    AND $FF
    LDR r2 acc
keyboardCheckShiftPressed:
    LDR acc r2
    SUB $DB
    JEQ acc keyboardCheckShiftPressedtrue
    LDR acc r2
    SUB $DF
    JEQ acc keyboardCheckShiftPressedtrue
    JMP keyboardCheckShiftPressedend
keyboardCheckShiftPressedtrue:
    LDM acc $0502
    NOT
    STM acc $0502
keyboardCheckShiftPressedend:
    LDM acc $0501
    ADD 1
    STM acc $0501
resetKeyboardPointer:
    LDM acc $0501
    SUB KeyboardEnd
    JEQ acc resetKeyboardPointertrue
    JMP resetKeyboardPointerend
resetKeyboardPointertrue:
    LDR acc KeyboardStart
    STM acc $0501
resetKeyboardPointerend:
    POP r0
    LDR acc r2
    PUSH acc
    PUSH r0
    RSR
keyboardSpecialCharFix:
    POP r0
    POP r2
    PUSH r0
keyboardSpecialCharCheck:
    LDR acc r2
    SUB $C0
    JGT acc keyboardSpecialCharChecktrue
    JMP keyboardSpecialCharCheckend
keyboardSpecialCharChecktrue:
    POP r0
    LDR acc 0
    PUSH acc
    PUSH r0
    RSR
keyboardSpecialCharCheckend:
    POP r0
    LDR acc r2
    PUSH acc
    PUSH r0
    RSR
KeyboardMap: 
.word $1B1B 
.word $C0C0 
.word $C1C1 
.word $C2C2 
.word $C3C3 
.word $C4C4 
.word $C5C5 
.word $C6C6 
.word $C7C7 
.word $C8C8 
.word $C9C9 
.word $CACA 
.word $CBCB 
.word $CCCC 
.word $CDCD 
.word $CECE 
.word $CFCF 
.word $D0D0 
.word $D1D1 
.word $7F7F 
.word $D3D3 
.word $D4D4 
.word $D5D5 
.word $D6D6 
.word $D7D7 
.word $D8D8 
.word $D9D9 
.word $AC60 
.word $2131 
.word $2232 
.word $A333 
.word $2434 
.word $2535 
.word $5E36 
.word $2637 
.word $2A38 
.word $2839 
.word $2930 
.word $5F2D 
.word $2B3D 
.word $0808 
.word $0909 
.word $4161 
.word $4262 
.word $4363 
.word $4464 
.word $4565 
.word $4666 
.word $4767 
.word $4868 
.word $4969 
.word $4A6A 
.word $4B6B 
.word $4C6C 
.word $4D6D 
.word $4E6E 
.word $4F6F 
.word $5070 
.word $5171 
.word $5272 
.word $5373 
.word $5474 
.word $5575 
.word $5676 
.word $5777 
.word $5878 
.word $5979 
.word $5A7A 
.word $7B5B 
.word $7D5D 
.word $DADA 
.word $DBDB 
.word $0A0A 
.word $DDDD 
.word $DEDE 
.word $DFDF 
.word $E0E0 
.word $2020 
.word $E1E1 
.word $E2E2 
.word $3A3B 
.word $4027 
.word $7E23 
.word $7C5C 
.word $3C2C 
.word $3E2E 
.word $3F2F 
.word $2A2A 
.word $2B2B 
.word $2E2E 
BIOSStartup:
.zstring "Bear-BIOS"
LineCall:
.zstring "> "