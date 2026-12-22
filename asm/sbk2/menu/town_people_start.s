# Who is about in the town when it is entered: a person who walks a path, two
# riders together, or nobody.

.set noreorder
.set noat
.set nomacro

# @routine 80028480 TownPeopleInit
# WHAT IT DOES: Chooses who is about in the town: the task's first run.
# HOW: One time in eight it is two riders together, else a person from a table for the player's rider, or nobody. After the two riders it looks at the person's number as well, which has not been set then: a bug of the original.
# Entry: the task. Exit: nothing.
.section .text.TownPeopleInit, "ax", @progbits
.globl TownPeopleInit
TownPeopleInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addu $s1, $v0, $zero
    li $v0, 0xFF
    sw $zero, 0x41C($s1)
    jal RandomNext
     sb $v0, 0x420($s1)
    andi $v0, $v0, 0x7
    li $v1, 0x7
    bne $v0, $v1, 1f
     nop
    jal RandomNextSecond
     nop
    lui $a1, %hi(session)
    lw $a1, %lo(session)($a1)
    andi $v0, $v0, 0xFF
    lui $v1, 0xCCCC                      # 0xCCCCCCCD
    ori $v1, $v1, 0xCCCD
    multu $v0, $v1
    lui $a0, %hi(DuoCreate)
    addiu $a0, $a0, %lo(DuoCreate)
    lbu $v1, 0x9($a1)
    lui $a3, %hi(town_duo_chances)
    addiu $a3, $a3, %lo(town_duo_chances)
    addu $a1, $zero, $zero
    sll $a2, $v1, 2
    addu $a2, $a2, $v1
    sll $a2, $a2, 1
    addu $a2, $a2, $a3
    mfhi $t0
    srl $a3, $t0, 3
    sll $v1, $a3, 2
    addu $v1, $v1, $a3
    sll $v1, $v1, 1
    subu $v0, $v0, $v1
    andi $v0, $v0, 0xFF
    addu $a2, $a2, $v0
    lbu $v0, 0x0($a2)
    addu $a2, $zero, $zero
    li $a3, 0x5B
    addiu $v0, $v0, -0x1
    jal TaskStart
     sb $v0, 0x0($s0)
    lbu $v1, 0x0($s0)
    sb $v1, 0xD4($v0)
    lbu $v0, 0x0($s0)
    j 2f
     sb $v0, 0x42C($s1)
1:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lui $v1, %hi(frame_counter)
    lhu $v1, %lo(frame_counter)($v1)
    lbu $v0, 0x9($v0)
    lui $a0, %hi(town_person_chances)
    addiu $a0, $a0, %lo(town_person_chances)
    andi $v1, $v1, 0x7
    sll $v0, $v0, 3
    addu $v0, $v0, $a0
    addu $v0, $v0, $v1
    lbu $s2, 0x0($v0)
    beq $s2, $zero, 3f
     addu $a1, $zero, $zero
    lui $a0, %hi(TownPersonInit)
    addiu $a0, $a0, %lo(TownPersonInit)
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5B
    addiu $v1, $s2, -0x1
    sb $v1, 0x5C($v0)
    sb $v1, 0x420($s1)
2:
    beq $s2, $zero, 3f
     li $v0, 0x1
    lui $a0, %hi(TownPeopleWait)
    addiu $a0, $a0, %lo(TownPeopleWait)
    jal TaskSetStep
     sw $v0, 0x41C($s1)
    j 4f
     nop
3:
    jal TaskEnd
     nop
4:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800285EC TownPeopleWait
# WHAT IT DOES: Keeps the task alive while somebody is about.
# HOW: Does nothing.
# Entry: nothing. Exit: nothing.
.section .text.TownPeopleWait, "ax", @progbits
.globl TownPeopleWait
TownPeopleWait:
    jr $ra
     nop
