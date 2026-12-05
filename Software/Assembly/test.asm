BBPLTreeTestMain:
    LDR acc $0010
    STM acc $1000
    LDR acc $1001
    STM acc $0500
    LDR acc "D"
    PUSH r0
    PUSH acc
    LDM acc $0500
    PUSH acc
    LDR acc 0
    POP r0
    ADD r0
    POP r0
    STM r0 acc
    POP r0
    PUSH r0
    LDR r0 0
    LDM acc $0500
    ADD r0
    LDM acc acc
    POP r0
    SUB 3
    LDR r0 acc
    PUSH r0
    LDR r0 0
    LDM acc $0500
    ADD r0
    LDM acc acc
    POP r0
    SUB 2
    PUSH acc
    JSR outChar