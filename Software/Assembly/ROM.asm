KeyboardPointer     = $0000
ShiftFlag           = $0001
StackStart          = $0100
StackEnd            = $0200
PrintStackPointer   = $02FF
PrintStackStart     = $0300
PrintStackEnd       = $0400
VariablesStart      = $0500
VariablesEnd        = $0600
CommandStackStart   = $0700
CommandStackEnd     = $0800
KeyboardInputStart  = $0800
KeyboardInputEnd    = $0900
CastingStackStart   = $0900
CastingStackEnd     = $0A00
ArraysStart         = $1000
ArraysEnd           = $2000
TermOut             = $6002
TermClock           = $6003
MemoryIn            = $6012
MemoryOut           = $6013
MemoryAddress       = $6014
MemoryClock         = $6015
KeyboardStart       = $7000
KeyboardEnd         = $7100
.org $8000
start:
    JSR keyboardStartup
    JSR commandStartup
    JSR castingStartup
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
commandEnd:
    LDM acc $0500
    SUB "\n"
    JEQ acc commandEndtrue
    JMP commandEndend
commandEndtrue:
startExecutingCommand:
    JSR commandExecute
    LDR acc "\n"
    PUSH acc
    JSR outChar
        JMP lineStart
commandEndend:
    LDM acc $0500
    PUSH acc
    JSR pushCommandStack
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
length:
    POP r0
    POP r2
    PUSH r0
    LDM r1 r2
    LDR r3 r2
lengthLoop:
    LDR acc r1
    SUB 0
    JNE acc lengthLooptrue
    JMP lengthLoopend
lengthLooptrue:
    LDR acc r3
    ADD 1
    LDR r3 acc
        LDM r1 r3
    JMP lengthLoop
lengthLoopend:
    POP r0
    LDR acc r3
    SUB r2
    PUSH acc
    PUSH r0
    RSR
compareStrings:
    POP r0
    POP r2
    POP r1
    PUSH r0
    LDR acc r1
    STM acc $0501
    LDR acc r2
    STM acc $0502
    LDM acc $0501
    PUSH acc
    JSR length
    LDM acc $0502
    PUSH acc
    JSR length
    POP r1
    POP r2
compareStringLength:
    LDR acc r1
    SUB r2
    JNE acc compareStringLengthtrue
    JMP compareStringLengthend
compareStringLengthtrue:
    POP r0
    LDR acc $0000
    PUSH acc
    PUSH r0
    RSR
compareStringLengthend:
    LDR acc r2
    PUSH acc
compareStringLoop:
    POP acc
    JEQ acc compareStringLoopend
    SUB 1
    PUSH acc
        POP r1 
        PUSH r1 
    LDR acc r1
    LDR r1 acc
    LDR acc r1
    PUSH r0
    LDM r0 $0501
    ADD r0
    POP r0
    LDR r2 acc
    LDR acc r1
    PUSH r0
    LDM r0 $0502
    ADD r0
    POP r0
    LDR r1 acc
        LDM r2 r2
        LDM r1 r1
compareStringCharacter:
    LDR acc r1
    SUB r2
    JNE acc compareStringCharactertrue
    JMP compareStringCharacterend
compareStringCharactertrue:
            POP r1 
    POP r0
    LDR acc $0000
    PUSH acc
    PUSH r0
    RSR
compareStringCharacterend:
    JMP compareStringLoop
compareStringLoopend:
    POP r0
    LDR acc $FFFF
    PUSH acc
    PUSH r0
    RSR
KeyboardInputStart  = $0800
KeyboardInputEnd    = $0900
KeyboardStart       = $7000
KeyboardEnd         = $7100
keyboardStartup:
    POP r0
    PUSH r0
    LDR acc KeyboardInputStart
    STM acc $0503
    LDR acc KeyboardStart
    STM acc $0504
    LDR acc $0000
    STM acc $0505
    POP r0
    PUSH r0
    RSR
keyboardInput:
    POP r0
    PUSH r0
    LDM acc $0504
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
    LDM acc $0505
    SUB 0
    JNE acc keyboardCheckShifttrue
    JMP keyboardCheckShiftend
keyboardCheckShifttrue:
    LDR acc r2
    RTS 8
    LDR r2 acc
keyboardCheckShiftend:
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
    LDM acc $0505
    NOT
    STM acc $0505
keyboardCheckShiftPressedend:
    LDM acc $0504
    ADD 1
    STM acc $0504
resetKeyboardPointer:
    LDM acc $0504
    SUB KeyboardEnd
    JEQ acc resetKeyboardPointertrue
    JMP resetKeyboardPointerend
resetKeyboardPointertrue:
    LDR acc KeyboardStart
    STM acc $0504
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
keyboardGetChar:
    POP r0
    PUSH r0
    LDR r0 0
keyboardGetCharLoop:
    LDR acc r0
    SUB 0
    JEQ acc keyboardGetCharLooptrue
    JMP keyboardGetCharLoopend
keyboardGetCharLooptrue:
    JSR keyboardInput
        POP r0
    LDR acc r0
    PUSH acc
    JSR keyboardSpecialCharFix
        POP r0
    JMP keyboardGetCharLoop
keyboardGetCharLoopend:
    PUSH r0
    LDR acc r0
    PUSH acc
    JSR outChar
    POP r1
    POP r0
    LDR acc r1
    PUSH acc
    PUSH r0
    RSR
keyboardGetString:
    POP r0
    POP r1
    PUSH r0
    LDR acc r1
    PUSH acc
keyboardGetStringLoop:
    POP acc
    JEQ acc keyboardGetStringLoopend
    SUB 1
    PUSH acc
    JSR keyboardGetChar
        POP r0
keyboardGetStringBackspace:
    LDR acc r0
    SUB "\b"
    JEQ acc keyboardGetStringBackspacetrue
    JMP keyboardGetStringBackspaceend
keyboardGetStringBackspacetrue:
            POP acc
            ADD 2
            PUSH acc
keyboardGetStringBackspaceend:
    LDR acc r0
    PUSH acc
    JSR pushKeyboardInputStack
    JMP keyboardGetStringLoop
keyboardGetStringLoopend:
    POP r0
    PUSH r0
    RSR
keyboardClearString:
    POP r0
    POP r1
    PUSH r0
    LDR acc r1
    PUSH acc
keyboardClearStringLoop:
    POP acc
    JEQ acc keyboardClearStringLoopend
    SUB 1
    PUSH acc
    JSR popKeyboardInputStack
        POP r0
    JMP keyboardClearStringLoop
keyboardClearStringLoopend:
    POP r0
    PUSH r0
    RSR
pushKeyboardInputStack:
    POP r0
    POP r1
    PUSH r0
    LDM acc $0503
    LDR r2 acc
keyboardInputCheckBackspace:
    LDR acc r1
    SUB "\b"
    JEQ acc keyboardInputCheckBackspacetrue
    JMP keyboardInputCheckBackspaceend
keyboardInputCheckBackspacetrue:
    JSR popKeyboardInputStack
        POP r1
    POP r0
    PUSH r0
    RSR
keyboardInputCheckBackspaceend:
    STM r1 r2
    LDM acc $0503
    ADD 1
    STM acc $0503
    POP r0
    PUSH r0
    RSR
popKeyboardInputStack:
    POP r0
    PUSH r0
    LDM acc $0503
    SUB 1
    STM acc $0503
    LDM acc $0503
    LDR r2 acc
    LDM r1 r2
    *STM r2 $0000
keyboardInputPointerPopReset:
    LDM acc $0503
    SUB KeyboardInputStart
    ADD 1
    JEQ acc keyboardInputPointerPopResettrue
    JMP keyboardInputPointerPopResetend
keyboardInputPointerPopResettrue:
    LDR acc KeyboardInputStart
    STM acc $0503
keyboardInputPointerPopResetend:
    POP r0
    LDR acc r1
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
CommandStackStart   = $0700
CommandStackEnd     = $0800
commandStartup:
    POP r0
    PUSH r0
    LDR acc CommandStackStart
    STM acc $0506
    POP r0
    PUSH r0
    RSR
commandExecute:
    POP r0
    PUSH r0
    LDR r0 1
    LDR r1 CommandAddresses
commandCountNumber:
    LDR acc r0
    SUB 0
    JNE acc commandCountNumbertrue
    JMP commandCountNumberend
commandCountNumbertrue:
        LDM r0 r1
    LDR acc r1
    ADD 1
    LDR r1 acc
    JMP commandCountNumber
commandCountNumberend:
    LDR acc r1
    SUB 1
    SUB CommandAddresses
    LDR r1 acc
    LDR acc r1
    PUSH acc
commandExecuteLoop:
    POP acc
    JEQ acc commandExecuteLoopend
    SUB 1
    PUSH acc
        POP r0
        PUSH r0
    LDR acc CommandWords
    ADD r0
    LDR r0 acc
        LDM r0 r0
    LDR acc r0
    PUSH acc
    LDR acc CommandStackStart
    PUSH acc
    JSR compareStrings
        POP r0
checkCommandCompare:
    LDR acc r0
    SUB 0
    JNE acc checkCommandComparetrue
    JMP checkCommandCompareend
checkCommandComparetrue:
            POP r0 
    LDR acc CommandAddresses
    ADD r0
    LDR r0 acc
            LDM r0 r0
            JSR r0
            JMP commandExecuteLoopend
checkCommandCompareend:
    JMP commandExecuteLoop
commandExecuteLoopend:
commandEcho:
    LDM acc $0506
    SUB CommandStackStart
    JNE acc commandEchotrue
    JMP commandEchoend
commandEchotrue:
    JSR popCommandStack
        POP r1
    JMP commandEcho
commandEchoend:
    POP r0
    PUSH r0
    RSR
pushCommandStack:
    POP r0
    POP r1
    PUSH r0
    LDM acc $0506
    LDR r2 acc
commandCheckBackspace:
    LDR acc r1
    SUB "\b"
    JEQ acc commandCheckBackspacetrue
    JMP commandCheckBackspaceend
commandCheckBackspacetrue:
    JSR popCommandStack
        POP r1
    POP r0
    PUSH r0
    RSR
commandCheckBackspaceend:
    STM r1 r2
    LDM acc $0506
    ADD 1
    STM acc $0506
commandPointerPushReset:
    LDM acc $0506
    SUB CommandStackEnd
    JEQ acc commandPointerPushResettrue
    JMP commandPointerPushResetend
commandPointerPushResettrue:
        *STM r2 "\n"
        JMP startExecutingCommand
commandPointerPushResetend:
    POP r0
    PUSH r0
    RSR
popCommandStack:
    POP r0
    PUSH r0
    LDM acc $0506
    SUB 1
    STM acc $0506
    LDM acc $0506
    LDR r2 acc
    LDM r1 r2
    *STM r2 $0000
commandPointerPopReset:
    LDM acc $0506
    SUB CommandStackStart
    ADD 1
    JEQ acc commandPointerPopResettrue
    JMP commandPointerPopResetend
commandPointerPopResettrue:
    LDR acc CommandStackStart
    STM acc $0506
commandPointerPopResetend:
    POP r0
    LDR acc r1
    PUSH acc
    PUSH r0
    RSR
commandREAD:
    LDR acc 4
    PUSH acc
    JSR keyboardGetString
    LDR acc KeyboardInputStart
    PUSH acc
    JSR stringToInt
    LDR acc 4
    PUSH acc
    JSR keyboardClearString
    LDR acc ":"
    PUSH acc
    JSR outChar
    LDR acc 4
    PUSH acc
    JSR keyboardGetString
    LDR acc KeyboardInputStart
    PUSH acc
    JSR stringToInt
    LDR acc 4
    PUSH acc
    JSR keyboardClearString
    LDR acc "\n"
    PUSH acc
    JSR outChar
    POP r1
    LDR acc r1
    STM acc $0507
    POP r2
    LDR acc r2
    STM acc $0508
commandREADBoundSafety:
    LDM acc $0507
    PUSH r0
    LDM r0 $0508
    SUB r0
    POP r0
    JLE acc commandREADBoundSafetytrue
    JMP commandREADBoundSafetyend
commandREADBoundSafetytrue:
        RSR
commandREADBoundSafetyend:
    LDR acc r1
    PUSH r0
    LDM r0 $0508
    SUB r0
    POP r0
    PUSH acc
commandREADLoop:
    POP acc
    JEQ acc commandREADLoopend
    SUB 1
    PUSH acc
        POP r1
        PUSH r1
    LDM acc $0507
    SUB r1
    SUB 1
    LDR r1 acc
        LDM r1 r1
    LDR acc r1
    PUSH acc
    JSR intToString
    LDR acc CastingStackStart
    PUSH acc
    JSR print
    LDR acc " "
    PUSH acc
    JSR outChar
    LDR acc 4
    PUSH acc
    JSR clearCastingStack
    JMP commandREADLoop
commandREADLoopend:
    RSR
commandEDIT:
    LDR acc 4
    PUSH acc
    JSR keyboardGetString
    LDR acc KeyboardInputStart
    PUSH acc
    JSR stringToInt
    LDR acc 4
    PUSH acc
    JSR keyboardClearString
    LDR acc " "
    PUSH acc
    JSR outChar
    LDR acc 4
    PUSH acc
    JSR keyboardGetString
    LDR acc KeyboardInputStart
    PUSH acc
    JSR stringToInt
    LDR acc 4
    PUSH acc
    JSR keyboardClearString
    POP r0
    POP r1
    STM r0 r1
    RSR
commandJUMP:
    LDR acc 4
    PUSH acc
    JSR keyboardGetString
    LDR acc KeyboardInputStart
    PUSH acc
    JSR stringToInt
    LDR acc 4
    PUSH acc
    JSR keyboardClearString
    LDR acc "\n"
    PUSH acc
    JSR outChar
    POP r0
    JSR r0
    RSR
CommandWords: 
.word CommandWordREAD
.word CommandWordEDIT
.word CommandWordJUMP
.word CommandWordCALC
CommandWordREAD:
.zstring "READ" 
CommandWordEDIT:
.zstring "EDIT" 
CommandWordJUMP:
.zstring "JUMP" 
CommandWordCALC:
.zstring "CALC" 
CommandAddresses:
.word commandREAD
.word commandEDIT
.word commandJUMP
.word calculator
.word 0
CastingStackStart   = $0900
CastingStackEnd     = $0A00
castingStartup:
    POP r0
    PUSH r0
    LDR acc CastingStackStart
    STM acc $0509
    POP r0
    PUSH r0
    RSR
stringToInt:
    POP r0
    POP r1
    PUSH r0
    LDR acc $0000
    STM acc $050a
    LDR acc $0000
    STM acc $0501
    LDR acc 4
    PUSH acc
stringToIntLoop:
    POP acc
    JEQ acc stringToIntLoopend
    SUB 1
    PUSH acc
        LDM r0 r1
stringToIntCheckDigit:
    LDR acc r0
    SUB $30
    JLT acc stringToIntCheckDigitend
    LDR acc r0
    SUB $39
    JGT acc stringToIntCheckDigitend
    JMP stringToIntCheckDigittrue
stringToIntCheckDigittrue:
    LDR acc r0
    SUB $30
    LDR r0 acc
    LDM acc $0501
    LTS 4
    ADD r0
    STM acc $0501
stringToIntCheckDigitend:
stringToIntCheckHexit:
    LDR acc r0
    SUB $41
    JLT acc stringToIntCheckHexitend
    LDR acc r0
    SUB $46
    JGT acc stringToIntCheckHexitend
    JMP stringToIntCheckHexittrue
stringToIntCheckHexittrue:
    LDR acc r0
    SUB $37
    LDR r0 acc
    LDM acc $0501
    LTS 4
    ADD r0
    STM acc $0501
stringToIntCheckHexitend:
    LDR acc r1
    ADD 1
    LDR r1 acc
    JMP stringToIntLoop
stringToIntLoopend:
    POP r0
    LDM acc $0501
    PUSH acc
    PUSH r0
    RSR
intToString:
    POP r0
    POP r1
    PUSH r0
    LDR acc $0000
    STM acc $050b
    LDR acc r1
    STM acc $0501
    LDR acc 4
    PUSH acc
intToStringLoop:
    POP acc
    JEQ acc intToStringLoopend
    SUB 1
    PUSH acc
    LDM acc $0501
    AND $F
    LDR r1 acc
intToStringCheckDigit:
    LDR acc r1
    SUB 0
    JLT acc intToStringCheckDigitend
    LDR acc r1
    SUB 9
    JGT acc intToStringCheckDigitend
    JMP intToStringCheckDigittrue
intToStringCheckDigittrue:
    LDR acc r1
    ADD $30
    LDR r1 acc
    LDR acc r1
    PUSH acc
    JSR pushCastingStack
intToStringCheckDigitend:
intToStringCheckHexit:
    LDR acc r1
    SUB $A
    JLT acc intToStringCheckHexitend
    LDR acc r1
    SUB $F
    JGT acc intToStringCheckHexitend
    JMP intToStringCheckHexittrue
intToStringCheckHexittrue:
    LDR acc r1
    ADD $37
    LDR r1 acc
    LDR acc r1
    PUSH acc
    JSR pushCastingStack
intToStringCheckHexitend:
    LDM acc $0501
    RTS 4
    STM acc $0501
    LDM acc $0501
    LDR r0 acc
    JMP intToStringLoop
intToStringLoopend:
    JSR popCastingStack
    JSR popCastingStack
    JSR popCastingStack
    JSR popCastingStack
    POP r3
    POP r4
    POP r5
    POP r6
    LDR acc r6
    PUSH acc
    JSR pushCastingStack
    LDR acc r5
    PUSH acc
    JSR pushCastingStack
    LDR acc r4
    PUSH acc
    JSR pushCastingStack
    LDR acc r3
    PUSH acc
    JSR pushCastingStack
    POP r0
    PUSH r0
    RSR
clearCastingStack:
    POP r0
    POP r1
    PUSH r0
    LDR acc r1
    PUSH acc
clearCastingStackLoop:
    POP acc
    JEQ acc clearCastingStackLoopend
    SUB 1
    PUSH acc
    JSR popCastingStack
        POP r0
    JMP clearCastingStackLoop
clearCastingStackLoopend:
    POP r0
    PUSH r0
    RSR
pushCastingStack:
    POP r0
    POP r1
    PUSH r0
    LDM acc $0509
    LDR r2 acc
castingCheckBackspace:
    LDR acc r1
    SUB "\b"
    JEQ acc castingCheckBackspacetrue
    JMP castingCheckBackspaceend
castingCheckBackspacetrue:
    JSR popCastingStack
        POP r1
    POP r0
    PUSH r0
    RSR
castingCheckBackspaceend:
    STM r1 r2
    LDM acc $0509
    ADD 1
    STM acc $0509
castingPointerPushReset:
    LDM acc $0509
    SUB CastingStackEnd
    JEQ acc castingPointerPushResettrue
    JMP castingPointerPushResetend
castingPointerPushResettrue:
    LDR acc CastingStackStart
    STM acc $0509
castingPointerPushResetend:
    POP r0
    PUSH r0
    RSR
popCastingStack:
    POP r0
    PUSH r0
    LDM acc $0509
    SUB 1
    STM acc $0509
    LDM acc $0509
    LDR r2 acc
    LDM r1 r2
    *STM r2 $0000
castingPointerPopReset:
    LDM acc $0509
    SUB CastingStackStart
    ADD 1
    JEQ acc castingPointerPopResettrue
    JMP castingPointerPopResetend
castingPointerPopResettrue:
    LDR acc CastingStackStart
    STM acc $0509
castingPointerPopResetend:
    POP r0
    LDR acc r1
    PUSH acc
    PUSH r0
    RSR
BIOSStartup:
.zstring "Bear-BIOS"
LineCall:
.zstring "> "
tictactoe:
    LDR acc $0000
    STM acc $050c
    LDR acc $0009
    STM acc $1000
    LDR acc $1001
    STM acc $050d
    LDR acc 9
    PUSH acc
tictactoeLoopGridClear:
    POP acc
    JEQ acc tictactoeLoopGridClearend
    SUB 1
    PUSH acc
        POP r0
        PUSH r0
    LDR acc r0
    ADD $30
    PUSH r0
    PUSH acc
    LDM acc $050d
    PUSH acc
    LDR acc r0
    POP r0
    ADD r0
    POP r0
    STM r0 acc
    POP r0
    JMP tictactoeLoopGridClear
tictactoeLoopGridClearend:
    PUSH r0
    LDR r0 0
    LDM acc $050d
    ADD r0
    LDM acc acc
    POP r0
    PUSH acc
    JSR outChar
    PUSH r0
    LDR r0 1
    LDM acc $050d
    ADD r0
    LDM acc acc
    POP r0
    PUSH acc
    JSR outChar
    PUSH r0
    LDR r0 2
    LDM acc $050d
    ADD r0
    LDM acc acc
    POP r0
    PUSH acc
    JSR outChar
    LDR acc "\n"
    PUSH acc
    JSR outChar
    PUSH r0
    LDR r0 3
    LDM acc $050d
    ADD r0
    LDM acc acc
    POP r0
    PUSH acc
    JSR outChar
    PUSH r0
    LDR r0 4
    LDM acc $050d
    ADD r0
    LDM acc acc
    POP r0
    PUSH acc
    JSR outChar
    PUSH r0
    LDR r0 5
    LDM acc $050d
    ADD r0
    LDM acc acc
    POP r0
    PUSH acc
    JSR outChar
    LDR acc "\n"
    PUSH acc
    JSR outChar
    PUSH r0
    LDR r0 6
    LDM acc $050d
    ADD r0
    LDM acc acc
    POP r0
    PUSH acc
    JSR outChar
    PUSH r0
    LDR r0 7
    LDM acc $050d
    ADD r0
    LDM acc acc
    POP r0
    PUSH acc
    JSR outChar
    PUSH r0
    LDR r0 8
    LDM acc $050d
    ADD r0
    LDM acc acc
    POP r0
    PUSH acc
    JSR outChar
    LDR acc "\n"
    PUSH acc
    JSR outChar
    LDR acc 9
    PUSH acc
tictactoeLoop:
    POP acc
    JEQ acc tictactoeLoopend
    SUB 1
    PUSH acc
    JSR keyboardGetChar
    LDR acc "\n"
    PUSH acc
    JSR outChar
        POP acc
        SUB $30
        LDR r1 acc
playerTurnX:
    LDM acc $050c
    SUB 0
    JEQ acc playerTurnXtrue
    JMP playerTurnXend
playerTurnXtrue:
    LDR acc "X"
    PUSH r0
    PUSH acc
    LDM acc $050d
    PUSH acc
    LDR acc r1
    POP r0
    ADD r0
    POP r0
    STM r0 acc
    POP r0
playerTurnXend:
playerTurnO:
    LDM acc $050c
    SUB 0
    JNE acc playerTurnOtrue
    JMP playerTurnOend
playerTurnOtrue:
    LDR acc "O"
    PUSH r0
    PUSH acc
    LDM acc $050d
    PUSH acc
    LDR acc r1
    POP r0
    ADD r0
    POP r0
    STM r0 acc
    POP r0
playerTurnOend:
    LDM acc $050c
    NOT
    STM acc $050c
    PUSH r0
    LDR r0 0
    LDM acc $050d
    ADD r0
    LDM acc acc
    POP r0
    PUSH acc
    JSR outChar
    PUSH r0
    LDR r0 1
    LDM acc $050d
    ADD r0
    LDM acc acc
    POP r0
    PUSH acc
    JSR outChar
    PUSH r0
    LDR r0 2
    LDM acc $050d
    ADD r0
    LDM acc acc
    POP r0
    PUSH acc
    JSR outChar
    LDR acc "\n"
    PUSH acc
    JSR outChar
    PUSH r0
    LDR r0 3
    LDM acc $050d
    ADD r0
    LDM acc acc
    POP r0
    PUSH acc
    JSR outChar
    PUSH r0
    LDR r0 4
    LDM acc $050d
    ADD r0
    LDM acc acc
    POP r0
    PUSH acc
    JSR outChar
    PUSH r0
    LDR r0 5
    LDM acc $050d
    ADD r0
    LDM acc acc
    POP r0
    PUSH acc
    JSR outChar
    LDR acc "\n"
    PUSH acc
    JSR outChar
    PUSH r0
    LDR r0 6
    LDM acc $050d
    ADD r0
    LDM acc acc
    POP r0
    PUSH acc
    JSR outChar
    PUSH r0
    LDR r0 7
    LDM acc $050d
    ADD r0
    LDM acc acc
    POP r0
    PUSH acc
    JSR outChar
    PUSH r0
    LDR r0 8
    LDM acc $050d
    ADD r0
    LDM acc acc
    POP r0
    PUSH acc
    JSR outChar
    LDR acc "\n"
    PUSH acc
    JSR outChar
    JMP tictactoeLoop
tictactoeLoopend:
    RSR
MemoryIn            = $6012
MemoryOut           = $6013
MemoryAddress       = $6014
MemoryClock         = $6015
notepad:
    LDR acc $0000
    PUSH acc
    JSR memoryRead
    POP r0
notepadFixPointer:
    LDR acc r0
    SUB 0
    JEQ acc notepadFixPointertrue
    JMP notepadFixPointerend
notepadFixPointertrue:
    LDR acc $0000
    PUSH acc
    LDR acc 1
    PUSH acc
    JSR memoryStore
notepadFixPointerend:
    LDR r1 1
    LDR r2 1
notepadPrintLoop:
    LDR acc r1
    SUB 0
    JEQ acc notepadPrintLoopend
    LDR acc r2
    SUB 0
    JEQ acc notepadPrintLoopend
    JMP notepadPrintLooptrue
notepadPrintLooptrue:
    LDR acc r2
    PUSH acc
    JSR memoryRead
        POP r1
        PUSH r1
    LDR acc r1
    PUSH acc
    JSR outChar
        POP r1
    LDR acc r2
    ADD 1
    LDR r2 acc
    JMP notepadPrintLoop
notepadPrintLoopend:
    JSR keyboardGetChar
    POP r1
notepadLoop:
    LDR acc r1
    SUB 27
    JNE acc notepadLooptrue
    JMP notepadLoopend
notepadLooptrue:
    LDR acc r1
    PUSH acc
    JSR pushNotepad
    JSR keyboardGetChar
        POP r1
    JMP notepadLoop
notepadLoopend:
    RSR
memoryStore:
    POP r0
    POP r2
    POP r1
    PUSH r0
    STM r1 MemoryAddress
    STM r2 MemoryIn
    LDR r2 $FFFF
    STM r2 MemoryClock
    POP r0
    PUSH r0
    RSR
memoryRead:
    POP r0
    POP r1
    PUSH r0
    STM r1 MemoryAddress
    LDM r1 MemoryOut
    POP r0
    LDR acc r1
    PUSH acc
    PUSH r0
    RSR
pushNotepad:
    POP r0
    POP r1
    PUSH r0
    PUSH r1
    LDR acc $0000
    PUSH acc
    JSR memoryRead
    POP r2
notepadCheckBackspace:
    LDR acc r1
    SUB "\b"
    JEQ acc notepadCheckBackspacetrue
    JMP notepadCheckBackspaceend
notepadCheckBackspacetrue:
.word $FF03
    JSR popNotepad
        POP r1
    POP r0
    PUSH r0
    RSR
notepadCheckBackspaceend:
    LDR acc $0000
    PUSH acc
    JSR memoryRead
    POP r2
    POP r1
.word $FF02
.word $FF01
    LDR acc r2
    PUSH acc
    LDR acc r1
    PUSH acc
    JSR memoryStore
    LDR acc $0000
    PUSH acc
    JSR memoryRead
    POP r2
    LDR acc r2
    ADD 1
    LDR r2 acc
.word $FF02
    LDR acc $0000
    PUSH acc
    LDR acc r2
    PUSH acc
    JSR memoryStore
    POP r0
    PUSH r0
    RSR
popNotepad:
    POP r0
    PUSH r0
    LDR acc $0000
    PUSH acc
    JSR memoryRead
    POP acc
    SUB 1
    LDR r1 acc
    PUSH r1
    LDR acc $0000
    PUSH acc
    LDR acc r1
    PUSH acc
    JSR memoryStore
    POP r2
    LDR acc r2
    PUSH acc
    JSR memoryRead
    LDR acc r2
    PUSH acc
    LDR acc $0000
    PUSH acc
    JSR memoryStore
notepadPointerPopReset:
    LDR acc r2
    SUB 0
    JEQ acc notepadPointerPopResettrue
    JMP notepadPointerPopResetend
notepadPointerPopResettrue:
    LDR acc $0000
    PUSH acc
    LDR acc 1
    PUSH acc
    JSR memoryStore
notepadPointerPopResetend:
    POP r1
    POP r0
    LDR acc r1
    PUSH acc
    PUSH r0
    RSR
calculator:
    LDR acc 4
    PUSH acc
    JSR keyboardGetString
    LDR acc KeyboardInputStart
    PUSH acc
    JSR stringToInt
    LDR acc 4
    PUSH acc
    JSR keyboardClearString
    JSR keyboardGetChar
    LDR acc 4
    PUSH acc
    JSR keyboardGetString
    LDR acc KeyboardInputStart
    PUSH acc
    JSR stringToInt
    LDR acc 4
    PUSH acc
    JSR keyboardClearString
    LDR acc "="
    PUSH acc
    JSR outChar
    POP r4 
    POP r5 
    POP r6 
    LDR acc r4
    STM acc $050e
    LDR acc r5
    STM acc $050f
    LDR acc r6
    STM acc $0510
    LDM acc $0510
    PUSH r0
    LDM r0 $050e
    ADD r0
    POP r0
    PUSH acc
    LDR acc "+"
    PUSH acc
    LDM acc $050f
    PUSH acc
    JSR calculatorCheckSymbol
    LDM acc $0510
    PUSH r0
    LDM r0 $050e
    SUB r0
    POP r0
    PUSH acc
    LDR acc "-"
    PUSH acc
    LDM acc $050f
    PUSH acc
    JSR calculatorCheckSymbol
    LDM acc $0510
    PUSH r0
    LDM r0 $050e
    AND r0
    POP r0
    PUSH acc
    LDR acc "&"
    PUSH acc
    LDM acc $050f
    PUSH acc
    JSR calculatorCheckSymbol
    LDM acc $0510
    PUSH r0
    LDM r0 $050e
    OR r0
    POP r0
    PUSH acc
    LDR acc "|"
    PUSH acc
    LDM acc $050f
    PUSH acc
    JSR calculatorCheckSymbol
    LDM acc $0510
    PUSH r0
    LDM r0 $050e
    XOR r0
    POP r0
    PUSH acc
    LDR acc "^"
    PUSH acc
    LDM acc $050f
    PUSH acc
    JSR calculatorCheckSymbol
    LDM acc $0510
    PUSH r0
    LDM r0 $050e
    RTS r0
    POP r0
    PUSH acc
    LDR acc ">"
    PUSH acc
    LDM acc $050f
    PUSH acc
    JSR calculatorCheckSymbol
    LDM acc $0510
    PUSH r0
    LDM r0 $050e
    LTS r0
    POP r0
    PUSH acc
    LDR acc "<"
    PUSH acc
    LDM acc $050f
    PUSH acc
    JSR calculatorCheckSymbol
calculatorCheckSymbolMult:
    LDM acc $050f
    SUB "*"
    JEQ acc calculatorCheckSymbolMulttrue
    JMP calculatorCheckSymbolMultend
calculatorCheckSymbolMulttrue:
    LDR acc $0000
    STM acc $0511
    LDR acc $0000
    STM acc $0501
    LDM acc $050e
    PUSH acc
calculatorMult:
    POP acc
    JEQ acc calculatorMultend
    SUB 1
    PUSH acc
    LDM acc $0501
    PUSH r0
    LDM r0 $0510
    ADD r0
    POP r0
    STM acc $0501
    JMP calculatorMult
calculatorMultend:
    LDM acc $0501
    PUSH acc
    LDR acc "*"
    PUSH acc
    LDM acc $050f
    PUSH acc
    JSR calculatorCheckSymbol
calculatorCheckSymbolMultend:
calculatorCheckSymbolDiv:
    LDM acc $050f
    SUB "/"
    JEQ acc calculatorCheckSymbolDivtrue
    JMP calculatorCheckSymbolDivend
calculatorCheckSymbolDivtrue:
    LDM acc $0510
    STM acc $0501
    LDR acc $0000
    STM acc $0512
    LDR acc $0000
    STM acc $0502
calculatorDiv:
    LDM acc $0501
    SUB 0
    JGT acc calculatorDivtrue
    JMP calculatorDivend
calculatorDivtrue:
    LDM acc $0501
    PUSH r0
    LDM r0 $050e
    SUB r0
    POP r0
    STM acc $0501
    LDM acc $0502
    ADD 1
    STM acc $0502
    JMP calculatorDiv
calculatorDivend:
    LDM acc $0502
    PUSH acc
    LDR acc "/"
    PUSH acc
    LDM acc $050f
    PUSH acc
    JSR calculatorCheckSymbol
calculatorCheckSymbolDivend:
    POP r0
    PUSH r0
    RSR
calculatorCheckSymbol:
    POP r0
    POP r3
    POP r2
    POP r1
    PUSH r0
calculatorCheckSymbolStatement:
    LDR acc r2
    SUB r3
    JEQ acc calculatorCheckSymbolStatementtrue
    JMP calculatorCheckSymbolStatementend
calculatorCheckSymbolStatementtrue:
    LDR acc r1
    PUSH acc
    JSR intToString
    LDR acc CastingStackStart
    PUSH acc
    JSR print
    LDR acc "\n"
    PUSH acc
    JSR outChar
    LDR acc 4
    PUSH acc
    JSR clearCastingStack
        POP r0
        JMP calculator
calculatorCheckSymbolStatementend:
    POP r0
    PUSH r0
    RSR