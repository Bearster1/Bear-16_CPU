BBPLTreeTestMain:
    PUSH r0
    PUSH 5
    PUSH 10
    PUSH 5
    POP r0
    POP acc
    SUB r0
    PUSH acc
    PUSH 3
    POP r0
    POP acc
    AND r0
    PUSH acc
    POP r0
    POP acc
    ADD r0
    PUSH acc
    PUSH 10
    PUSH 2
    PUSH 3
    POP r0
    POP acc
    SUB r0
    PUSH acc
    POP r0
    POP acc
    ADD r0
    PUSH acc
    POP r0
    POP acc
    AND r0
    PUSH acc
    POP r0
    LDR r1 acc
    LDR acc 10
    SUB 5
    AND 3
    LDR r2 acc