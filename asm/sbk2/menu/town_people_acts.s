# What the persons of the town do on their way: each kind of act has a first run
# and a routine that walks the path, stops for something now and then, and hands
# over to the talk when the player speaks to the person.

.set noreorder
.set noat
.set nomacro

# @routine 80028BB0 TownActFaceStopInit
# WHAT IT DOES: Starts the act of a person who stops once, with another face.
# HOW: Clears its record, turns the model the way it goes and shows it. The wait before the stop is shortened by a random number.
# Entry: the task. Exit: nothing.
.section .text.TownActFaceStopInit, "ax", @progbits
.globl TownActFaceStopInit
TownActFaceStopInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    sb $zero, 0x5E($s0)
    sb $zero, 0x61($s0)
    jal RandomNextSecond
     sb $zero, 0x62($s0)
    lhu $a1, 0x2C($s0)
    addiu $a0, $s0, 0x4
    andi $v0, $v0, 0xF
    jal TurnY
     sh $v0, 0x5A($s0)
    jal TownPersonFirstFrame
     addu $a0, $s0, $zero
    lui $a0, %hi(TownActFaceStop)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownActFaceStop)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80028C08 TownActFaceStop
# WHAT IT DOES: Walks a person who stops once, with another face.
# HOW: After 120 frames it stops for one movement and three rounds of a second one, then goes on. When a talk begins it notes what it was doing and turns to it.
# Entry: the task. Exit: nothing.
.section .text.TownActFaceStop, "ax", @progbits
.globl TownActFaceStop
TownActFaceStop:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    jal SceneMemory
     sw $s1, 0x1C($sp)
    lbu $v1, 0x5E($s0)
    addu $s1, $v0, $zero
    li $v0, 0x5
    bne $v1, $v0, 3f
     addu $s2, $zero, $zero
    lh $v1, 0x50($s0)
    li $v0, 0x1B
    beq $v1, $v0, 1f
     li $v0, 0x1C
    beq $v1, $v0, 2f
     li $v0, 0x3
    j 7f
     nop
1:
    lb $v0, 0x62($s0)
    beq $v0, $zero, 7f
     li $v0, 0x1C
    j 7f
     sh $v0, 0x50($s0)
2:
    lb $v1, 0x62($s0)
    bne $v1, $v0, 7f
     li $a1, -0x1
    lw $a0, 0x0($s0)
    lbu $v1, 0x5E($s0)
    li $v0, 0x4
    sh $v0, 0x50($s0)
    sb $zero, 0x5E($s0)
    j 6f
     sb $zero, 0x62($s0)
3:
    jal TownPersonStep
     addu $a0, $s0, $zero
    beq $v0, $zero, 4f
     nop
    lui $a0, %hi(TownPersonLeave)
    addiu $a0, $a0, %lo(TownPersonLeave)
    jal TaskSetStep
     li $s2, 0x1
    j 7f
     nop
4:
    lbu $v0, 0x5E($s0)
    bne $v0, $zero, 7f
     nop
    lh $v0, 0x5A($s0)
    bltz $v0, 5f
     addu $v1, $v0, $zero
    addiu $v0, $v1, 0x1
    sh $v0, 0x5A($s0)
5:
    lh $v1, 0x5A($s0)
    li $v0, 0x78
    bne $v1, $v0, 7f
     li $a1, 0x2
    lw $a0, 0x0($s0)
    lbu $v1, 0x5E($s0)
    li $v0, -0x1
    sh $v0, 0x5A($s0)
    li $v0, 0x5
    sb $v0, 0x5E($s0)
    li $v0, 0x1B
    sh $v0, 0x50($s0)
6:
    jal ActorSetFace
     sb $v1, 0x61($s0)
7:
    jal TownPersonShow
     addu $a0, $s0, $zero
    lw $v0, 0x18($s0)
    sw $v0, 0x408($s1)
    lbu $v0, 0x42A($s1)
    lw $v1, 0x20($s0)
    xori $v0, $v0, 0x11
    sltiu $v0, $v0, 0x1
    sw $v1, 0x410($s1)
    xori $v1, $s2, 0x1
    and $v0, $v0, $v1
    beq $v0, $zero, 8f
     li $v0, 0x14
    lhu $v1, 0x50($s0)
    lbu $a1, 0x5E($s0)
    lui $a0, %hi(TownPersonTalk)
    addiu $a0, $a0, %lo(TownPersonTalk)
    sb $v0, 0x5E($s0)
    lui $v0, %hi(TownActFaceStop)
    addiu $v0, $v0, %lo(TownActFaceStop)
    sh $zero, 0x50($s0)
    sw $v0, 0x3C($s0)
    sh $v1, 0x56($s0)
    jal TaskSetStep
     sb $a1, 0x5F($s0)
8:
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80028D90 TownActLongStopInit
# WHAT IT DOES: Starts the act of a person who stops once for a while.
# HOW: Clears its record, turns the model the way it goes and shows it. The wait before the stop is shortened by a random number.
# Entry: the task. Exit: nothing.
.section .text.TownActLongStopInit, "ax", @progbits
.globl TownActLongStopInit
TownActLongStopInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    sb $zero, 0x5E($s0)
    sb $zero, 0x61($s0)
    jal RandomNextSecond
     sb $zero, 0x62($s0)
    addiu $a0, $s0, 0x4
    lhu $v1, 0x5A($s0)
    lhu $a1, 0x2C($s0)
    andi $v0, $v0, 0xF
    addu $v1, $v1, $v0
    jal TurnY
     sh $v1, 0x5A($s0)
    jal TownPersonFirstFrame
     addu $a0, $s0, $zero
    lui $a0, %hi(TownActLongStop)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownActLongStop)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80028DF0 TownActLongStop
# WHAT IT DOES: Walks a person who stops once for a while.
# HOW: After 85 frames it stops for three movements, the second held for 60 frames, and goes on. When a talk begins it notes what it was doing and turns to it.
# Entry: the task. Exit: nothing.
.section .text.TownActLongStop, "ax", @progbits
.globl TownActLongStop
TownActLongStop:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    jal SceneMemory
     sw $s1, 0x1C($sp)
    lbu $v1, 0x5E($s0)
    addu $s1, $v0, $zero
    li $v0, 0x6
    bne $v1, $v0, 5f
     addu $s2, $zero, $zero
    lh $v1, 0x50($s0)
    li $v0, 0x19
    beq $v1, $v0, 3f
     slti $v0, $v1, 0x1A
    beq $v0, $zero, 1f
     li $v0, 0x18
    beq $v1, $v0, 2f
     nop
    j 8f
     nop
1:
    li $v0, 0x1A
    beq $v1, $v0, 4f
     nop
    j 8f
     nop
2:
    lb $v0, 0x62($s0)
    beq $v0, $zero, 8f
     li $v0, 0x19
    j 8f
     sh $v0, 0x50($s0)
3:
    lhu $v0, 0x5A($s0)
    li $v1, 0x3C
    addiu $v0, $v0, 0x1
    sh $v0, 0x5A($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    bne $v0, $v1, 8f
     li $v0, 0x1A
    sh $zero, 0x5A($s0)
    j 8f
     sh $v0, 0x50($s0)
4:
    lb $v0, 0x62($s0)
    beq $v0, $zero, 8f
     nop
    lhu $v0, 0x58($s0)
    sb $zero, 0x62($s0)
    sb $zero, 0x5E($s0)
    j 8f
     sh $v0, 0x50($s0)
5:
    jal TownPersonStep
     addu $a0, $s0, $zero
    beq $v0, $zero, 6f
     nop
    lui $a0, %hi(TownPersonLeave)
    addiu $a0, $a0, %lo(TownPersonLeave)
    jal TaskSetStep
     li $s2, 0x1
    j 8f
     nop
6:
    lbu $v0, 0x5E($s0)
    bne $v0, $zero, 8f
     nop
    lh $v0, 0x5A($s0)
    bltz $v0, 7f
     addu $v1, $v0, $zero
    addiu $v0, $v1, 0x1
    sh $v0, 0x5A($s0)
7:
    lh $v1, 0x5A($s0)
    li $v0, 0x55
    bne $v1, $v0, 8f
     li $v0, -0x1
    lbu $v1, 0x5E($s0)
    sh $v0, 0x5A($s0)
    li $v0, 0x6
    sb $v0, 0x5E($s0)
    li $v0, 0x18
    sh $v0, 0x50($s0)
    sb $v1, 0x61($s0)
8:
    jal TownPersonShow
     addu $a0, $s0, $zero
    lw $v0, 0x18($s0)
    sw $v0, 0x408($s1)
    lbu $v0, 0x42A($s1)
    lw $v1, 0x20($s0)
    xori $v0, $v0, 0x11
    sltiu $v0, $v0, 0x1
    sw $v1, 0x410($s1)
    xori $v1, $s2, 0x1
    and $v0, $v0, $v1
    beq $v0, $zero, 9f
     li $v0, 0x14
    lhu $v1, 0x50($s0)
    lbu $a1, 0x5E($s0)
    lui $a0, %hi(TownPersonTalk)
    addiu $a0, $a0, %lo(TownPersonTalk)
    sb $v0, 0x5E($s0)
    lui $v0, %hi(TownActLongStop)
    addiu $v0, $v0, %lo(TownActLongStop)
    sh $zero, 0x50($s0)
    sw $v0, 0x3C($s0)
    sh $v1, 0x56($s0)
    jal TaskSetStep
     sb $a1, 0x5F($s0)
9:
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80028FAC TownActHurryInit
# WHAT IT DOES: Starts the act of a person who halts with a mark overhead and hurries on.
# HOW: Clears its record, turns the model the way it goes and shows it. Sets where the mark stands.
# Entry: the task. Exit: nothing.
.section .text.TownActHurryInit, "ax", @progbits
.globl TownActHurryInit
TownActHurryInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lhu $a1, 0x2C($s0)
    addiu $a0, $s0, 0x4
    sb $zero, 0x5E($s0)
    sb $zero, 0x61($s0)
    sb $zero, 0x62($s0)
    jal TurnY
     sh $zero, 0x5A($s0)
    jal TownPersonFirstFrame
     addu $a0, $s0, $zero
    lui $a0, %hi(TownActHurry)
    addiu $a0, $a0, %lo(TownActHurry)
    lui $v0, 0x28                        # 0x00280000
    sw $zero, 0x48($s0)
    sw $zero, 0x40($s0)
    jal TaskSetStep
     sw $v0, 0x44($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8002900C TownActHurry
# WHAT IT DOES: Walks a person who halts on the way to the path's seventeenth point.
# HOW: A mark is put overhead there; after 16 frames the person goes on with another speed and movement. When a talk begins it notes what it was doing and turns to it.
# Entry: the task. Exit: nothing.
.section .text.TownActHurry, "ax", @progbits
.globl TownActHurry
TownActHurry:
    addiu $sp, $sp, -0x38
    sw $s0, 0x28($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x34($sp)
    sw $s2, 0x30($sp)
    jal SceneMemory
     sw $s1, 0x2C($sp)
    lbu $v1, 0x5E($s0)
    addu $s1, $v0, $zero
    li $v0, 0x9
    bne $v1, $v0, 1f
     addu $s2, $zero, $zero
    lhu $v0, 0x5A($s0)
    li $v1, 0x10
    addiu $v0, $v0, 0x1
    sh $v0, 0x5A($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    bne $v0, $v1, 3f
     lui $v0, 0x1                         # 0x0001D000
    ori $v0, $v0, 0xD000
    li $v1, -0x1
    sh $v1, 0x5A($s0)
    li $v1, 0x4
    sb $zero, 0x5E($s0)
    sh $v1, 0x50($s0)
    sh $v1, 0x58($s0)
    j 3f
     sw $v0, 0x24($s0)
1:
    jal TownPersonStep
     addu $a0, $s0, $zero
    beq $v0, $zero, 2f
     li $v0, 0x10
    lui $a0, %hi(TownPersonLeave)
    addiu $a0, $a0, %lo(TownPersonLeave)
    jal TaskSetStep
     li $s2, 0x1
    j 3f
     nop
2:
    lbu $v1, 0x3A($s0)
    bne $v1, $v0, 3f
     nop
    lh $v0, 0x5A($s0)
    bltz $v0, 3f
     li $v0, 0x9
    sb $v0, 0x5E($s0)
    addiu $v0, $s0, 0x40
    sh $zero, 0x50($s0)
    sw $v0, 0x10($sp)
    lui $v0, 0x1                         # 0x00010000
    sw $v0, 0x14($sp)
    li $v0, 0x2
    sw $zero, 0x18($sp)
    sw $v0, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x24($sp)
    lw $a0, 0x0($s0)
    addu $a1, $zero, $zero
    li $a2, 0x6
    jal PuffMake
     li $a3, 0xA
3:
    jal TownPersonShow
     addu $a0, $s0, $zero
    lw $v0, 0x18($s0)
    sw $v0, 0x408($s1)
    lbu $v0, 0x42A($s1)
    lw $v1, 0x20($s0)
    xori $v0, $v0, 0x11
    sltiu $v0, $v0, 0x1
    sw $v1, 0x410($s1)
    xori $v1, $s2, 0x1
    and $v0, $v0, $v1
    beq $v0, $zero, 4f
     li $v0, 0x14
    lhu $v1, 0x50($s0)
    lbu $a1, 0x5E($s0)
    lui $a0, %hi(TownPersonTalk)
    addiu $a0, $a0, %lo(TownPersonTalk)
    sb $v0, 0x5E($s0)
    lui $v0, %hi(TownActHurry)
    addiu $v0, $v0, %lo(TownActHurry)
    sh $zero, 0x50($s0)
    sw $v0, 0x3C($s0)
    sh $v1, 0x56($s0)
    jal TaskSetStep
     sb $a1, 0x5F($s0)
4:
    lw $ra, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8002917C TownActPausesInit
# WHAT IT DOES: Starts the act of a person who stops for one movement again and again.
# HOW: Clears its record, turns the model the way it goes and shows it.
# Entry: the task. Exit: nothing.
.section .text.TownActPausesInit, "ax", @progbits
.globl TownActPausesInit
TownActPausesInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lhu $a1, 0x2C($s0)
    addiu $a0, $s0, 0x4
    sb $zero, 0x5E($s0)
    sb $zero, 0x61($s0)
    sb $zero, 0x62($s0)
    jal TurnY
     sh $zero, 0x5A($s0)
    jal TownPersonFirstFrame
     addu $a0, $s0, $zero
    lui $a0, %hi(TownActPauses)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownActPauses)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800291CC TownActPauses
# WHAT IT DOES: Walks a person who stops for one movement every 120 frames.
# HOW: Counts, stops until the movement has come to its end, and goes on. When a talk begins it notes what it was doing and turns to it.
# Entry: the task. Exit: nothing.
.section .text.TownActPauses, "ax", @progbits
.globl TownActPauses
TownActPauses:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lbu $v1, 0x5E($s0)
    addu $s1, $v0, $zero
    li $v0, 0x7
    bne $v1, $v0, 1f
     addu $s2, $zero, $zero
    lb $v0, 0x62($s0)
    beq $v0, $zero, 3f
     nop
    lhu $v0, 0x58($s0)
    sb $zero, 0x5E($s0)
    sb $zero, 0x62($s0)
    j 3f
     sh $v0, 0x50($s0)
1:
    jal TownPersonStep
     addu $a0, $s0, $zero
    beq $v0, $zero, 2f
     nop
    lui $a0, %hi(TownPersonLeave)
    addiu $a0, $a0, %lo(TownPersonLeave)
    jal TaskSetStep
     li $s2, 0x1
    j 3f
     nop
2:
    lbu $v0, 0x5E($s0)
    bne $v0, $zero, 3f
     li $v1, 0x78
    lhu $v0, 0x5A($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0x5A($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    bne $v0, $v1, 3f
     li $v1, 0x7
    lbu $v0, 0x5E($s0)
    sb $v1, 0x5E($s0)
    li $v1, 0x16
    sh $zero, 0x5A($s0)
    sh $v1, 0x50($s0)
    sb $v0, 0x61($s0)
3:
    jal TownPersonShow
     addu $a0, $s0, $zero
    lw $v0, 0x18($s0)
    sw $v0, 0x408($s1)
    lbu $v0, 0x42A($s1)
    lw $v1, 0x20($s0)
    xori $v0, $v0, 0x11
    sltiu $v0, $v0, 0x1
    sw $v1, 0x410($s1)
    xori $v1, $s2, 0x1
    and $v0, $v0, $v1
    beq $v0, $zero, 4f
     li $v0, 0x14
    lhu $v1, 0x50($s0)
    lbu $a1, 0x5E($s0)
    lui $a0, %hi(TownPersonTalk)
    addiu $a0, $a0, %lo(TownPersonTalk)
    sb $v0, 0x5E($s0)
    lui $v0, %hi(TownActPauses)
    addiu $v0, $v0, %lo(TownActPauses)
    sh $zero, 0x50($s0)
    sw $v0, 0x3C($s0)
    sh $v1, 0x56($s0)
    jal TaskSetStep
     sb $a1, 0x5F($s0)
4:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80029300 TownActMarkedInit
# WHAT IT DOES: Starts the act of a person who stops with a mark overhead and goes on at another speed.
# HOW: Clears its record, turns the model the way it goes and shows it. Sets where the mark stands.
# Entry: the task. Exit: nothing.
.section .text.TownActMarkedInit, "ax", @progbits
.globl TownActMarkedInit
TownActMarkedInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lhu $a1, 0x2C($s0)
    addiu $a0, $s0, 0x4
    lui $v0, 0x26                        # 0x00260000
    sb $zero, 0x5E($s0)
    sb $zero, 0x61($s0)
    sb $zero, 0x62($s0)
    sh $zero, 0x5A($s0)
    sw $zero, 0x48($s0)
    sw $zero, 0x40($s0)
    jal TurnY
     sw $v0, 0x44($s0)
    jal TownPersonFirstFrame
     addu $a0, $s0, $zero
    lui $a0, %hi(TownActMarked)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownActMarked)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80029360 TownActMarked
# WHAT IT DOES: Walks a person who stops with a mark overhead and goes on at another speed.
# HOW: After 150 frames four movements follow, the second held for 60 frames. A talk ends the mark. When a talk begins it notes what it was doing and turns to it.
# Entry: the task. Exit: nothing.
.section .text.TownActMarked, "ax", @progbits
.globl TownActMarked
TownActMarked:
    addiu $sp, $sp, -0x40
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x3C($sp)
    sw $s2, 0x38($sp)
    jal SceneMemory
     sw $s1, 0x34($sp)
    lbu $v1, 0x5E($s0)
    addu $s1, $v0, $zero
    li $v0, 0x8
    bne $v1, $v0, 6f
     addu $s2, $zero, $zero
    lh $v1, 0x50($s0)
    li $v0, 0xB
    beq $v1, $v0, 3f
     slti $v0, $v1, 0xC
    beq $v0, $zero, 1f
     li $v0, 0xA
    beq $v1, $v0, 2f
     nop
    j 9f
     nop
1:
    li $v0, 0xC
    beq $v1, $v0, 4f
     li $v0, 0x10
    beq $v1, $v0, 5f
     nop
    j 9f
     nop
2:
    lb $v0, 0x62($s0)
    beq $v0, $zero, 9f
     li $v0, 0xB
    j 9f
     sh $v0, 0x50($s0)
3:
    lhu $v0, 0x5A($s0)
    li $v1, 0x3C
    addiu $v0, $v0, 0x1
    sh $v0, 0x5A($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    bne $v0, $v1, 9f
     li $v0, -0x1
    sh $v0, 0x5A($s0)
    li $v0, 0xC
    j 9f
     sh $v0, 0x50($s0)
4:
    lb $v0, 0x62($s0)
    beq $v0, $zero, 9f
     li $v0, 0x10
    j 9f
     sh $v0, 0x50($s0)
5:
    lb $v0, 0x62($s0)
    beq $v0, $zero, 9f
     lui $v1, 0x1                         # 0x00018000
    ori $v1, $v1, 0x8000
    li $v0, 0x4
    sb $zero, 0x62($s0)
    sh $v0, 0x50($s0)
    sh $v0, 0x58($s0)
    sw $v1, 0x24($s0)
    j 9f
     sb $zero, 0x5E($s0)
6:
    jal TownPersonStep
     addu $a0, $s0, $zero
    beq $v0, $zero, 7f
     nop
    lui $a0, %hi(TownPersonLeave)
    addiu $a0, $a0, %lo(TownPersonLeave)
    jal TaskSetStep
     li $s2, 0x1
    j 9f
     nop
7:
    lbu $v0, 0x5E($s0)
    bne $v0, $zero, 9f
     nop
    lh $v0, 0x5A($s0)
    bltz $v0, 8f
     addu $v1, $v0, $zero
    addiu $v0, $v1, 0x1
    sh $v0, 0x5A($s0)
8:
    lh $v1, 0x5A($s0)
    li $v0, 0x96
    bne $v1, $v0, 9f
     li $v0, 0x8
    lbu $v1, 0x5E($s0)
    sb $v0, 0x5E($s0)
    li $v0, 0xA
    sh $v0, 0x50($s0)
    addiu $v0, $s0, 0x40
    addu $a1, $zero, $zero
    sh $zero, 0x5A($s0)
    sb $v1, 0x61($s0)
    sw $v0, 0x10($sp)
    lui $v0, 0x1                         # 0x00010000
    sw $v0, 0x14($sp)
    li $v0, 0x2
    sw $zero, 0x18($sp)
    sw $v0, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x24($sp)
    lw $a0, 0x0($s0)
    li $a2, 0x7
    jal PuffMake
     li $a3, 0x2D
9:
    jal TownPersonShow
     addu $a0, $s0, $zero
    lw $v0, 0x18($s0)
    sw $v0, 0x408($s1)
    lbu $v0, 0x42A($s1)
    lw $v1, 0x20($s0)
    xori $v0, $v0, 0x11
    sltiu $v0, $v0, 0x1
    sw $v1, 0x410($s1)
    xori $v1, $s2, 0x1
    and $v0, $v0, $v1
    beq $v0, $zero, 10f
     li $v0, 0x1
    sb $v0, 0x42E($s1)
    lhu $v1, 0x50($s0)
    lbu $a1, 0x5E($s0)
    lui $a0, %hi(TownPersonTalk)
    addiu $a0, $a0, %lo(TownPersonTalk)
    li $v0, 0x14
    sb $v0, 0x5E($s0)
    lui $v0, %hi(TownActMarked)
    addiu $v0, $v0, %lo(TownActMarked)
    sh $zero, 0x50($s0)
    sw $v0, 0x3C($s0)
    sh $v1, 0x56($s0)
    jal TaskSetStep
     sb $a1, 0x5F($s0)
10:
    lw $ra, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80029584 TownActWalkFaceInit
# WHAT IT DOES: Starts the act of a person who only walks, with another face.
# HOW: Clears its record, turns the model the way it goes and shows it.
# Entry: the task. Exit: nothing.
.section .text.TownActWalkFaceInit, "ax", @progbits
.globl TownActWalkFaceInit
TownActWalkFaceInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lhu $a1, 0x2C($s0)
    addiu $a0, $s0, 0x4
    sb $zero, 0x5E($s0)
    sb $zero, 0x61($s0)
    sb $zero, 0x62($s0)
    jal TurnY
     sh $zero, 0x5A($s0)
    lw $a0, 0x0($s0)
    jal ActorSetFace
     li $a1, 0x4
    jal TownPersonFirstFrame
     addu $a0, $s0, $zero
    lui $a0, %hi(TownActWalk)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownActWalk)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800295E0 TownActWalkInit
# WHAT IT DOES: Starts the act of a person who only walks.
# HOW: Clears its record, turns the model the way it goes and shows it.
# Entry: the task. Exit: nothing.
.section .text.TownActWalkInit, "ax", @progbits
.globl TownActWalkInit
TownActWalkInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lhu $a1, 0x2C($s0)
    addiu $a0, $s0, 0x4
    sb $zero, 0x5E($s0)
    sb $zero, 0x61($s0)
    sb $zero, 0x62($s0)
    jal TurnY
     sh $zero, 0x5A($s0)
    jal TownPersonFirstFrame
     addu $a0, $s0, $zero
    lui $a0, %hi(TownActWalk)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownActWalk)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80029630 TownActWalkInitAgain
# WHAT IT DOES: Starts the act of a person who only walks: a second one like TownActWalkInit.
# HOW: Clears its record, turns the model the way it goes and shows it.
# Entry: the task. Exit: nothing.
.section .text.TownActWalkInitAgain, "ax", @progbits
.globl TownActWalkInitAgain
TownActWalkInitAgain:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lhu $a1, 0x2C($s0)
    addiu $a0, $s0, 0x4
    sb $zero, 0x5E($s0)
    sb $zero, 0x61($s0)
    sb $zero, 0x62($s0)
    jal TurnY
     sh $zero, 0x5A($s0)
    jal TownPersonFirstFrame
     addu $a0, $s0, $zero
    lui $a0, %hi(TownActWalk)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownActWalk)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80029680 TownActWalkMarkedInit
# WHAT IT DOES: Starts the act of a person who only walks, with a mark overhead all the way and another face.
# HOW: Clears its record, turns the model the way it goes and shows it. The mark has no end of its own.
# Entry: the task. Exit: nothing.
.section .text.TownActWalkMarkedInit, "ax", @progbits
.globl TownActWalkMarkedInit
TownActWalkMarkedInit:
    addiu $sp, $sp, -0x30
    sw $s0, 0x28($sp)
    addu $s0, $a0, $zero
    lui $v0, 0x26                        # 0x00260000
    sw $ra, 0x2C($sp)
    sw $v0, 0x44($s0)
    addiu $v0, $s0, 0x40
    sb $zero, 0x5E($s0)
    sb $zero, 0x61($s0)
    sb $zero, 0x62($s0)
    sw $zero, 0x48($s0)
    sw $zero, 0x40($s0)
    sw $v0, 0x10($sp)
    lui $v0, 0x1                         # 0x00010000
    sw $v0, 0x14($sp)
    li $v0, 0x2
    sw $zero, 0x18($sp)
    sw $v0, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x24($sp)
    lw $a0, 0x0($s0)
    addu $a1, $zero, $zero
    li $a2, 0x29
    jal PuffMake
     li $a3, -0x1
    lhu $a1, 0x2C($s0)
    addiu $a0, $s0, 0x4
    jal TurnY
     sh $zero, 0x5A($s0)
    lw $a0, 0x0($s0)
    jal ActorSetFace
     li $a1, 0x1
    jal TownPersonFirstFrame
     addu $a0, $s0, $zero
    lui $a0, %hi(TownActWalk)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownActWalk)
    lw $ra, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80029724 TownActWalkOtherMarkInit
# WHAT IT DOES: Starts the act of a person who only walks, with another mark overhead all the way.
# HOW: Clears its record, turns the model the way it goes and shows it. The mark has no end of its own; the second person changes face as well.
# Entry: the task. Exit: nothing.
.section .text.TownActWalkOtherMarkInit, "ax", @progbits
.globl TownActWalkOtherMarkInit
TownActWalkOtherMarkInit:
    addiu $sp, $sp, -0x30
    sw $s0, 0x28($sp)
    addu $s0, $a0, $zero
    lui $v0, 0x26                        # 0x00260000
    sw $ra, 0x2C($sp)
    sw $v0, 0x44($s0)
    addiu $v0, $s0, 0x40
    sb $zero, 0x5E($s0)
    sb $zero, 0x61($s0)
    sb $zero, 0x62($s0)
    sw $zero, 0x48($s0)
    sw $zero, 0x40($s0)
    sw $v0, 0x10($sp)
    lui $v0, 0x1                         # 0x00010000
    sw $v0, 0x14($sp)
    li $v0, 0x2
    sw $zero, 0x18($sp)
    sw $v0, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x24($sp)
    lw $a0, 0x0($s0)
    addu $a1, $zero, $zero
    li $a2, 0x9
    jal PuffMake
     li $a3, -0x1
    lhu $a1, 0x2C($s0)
    addiu $a0, $s0, 0x4
    jal TurnY
     sh $zero, 0x5A($s0)
    lbu $v1, 0x5C($s0)
    li $v0, 0x1
    bne $v1, $v0, 1f
     nop
    lw $a0, 0x0($s0)
    jal ActorSetFace
     addu $a1, $zero, $zero
1:
    jal TownPersonFirstFrame
     addu $a0, $s0, $zero
    lui $a0, %hi(TownActWalk)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownActWalk)
    lw $ra, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 800297D8 TownActCallFaceInit
# WHAT IT DOES: Starts the act of a person who walks and calls out once, with another face.
# HOW: Clears its record, turns the model the way it goes and shows it. The call comes after 19 to 50 frames.
# Entry: the task. Exit: nothing.
.section .text.TownActCallFaceInit, "ax", @progbits
.globl TownActCallFaceInit
TownActCallFaceInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    sb $zero, 0x5E($s0)
    sb $zero, 0x61($s0)
    jal RandomNextSecond
     sb $zero, 0x62($s0)
    addiu $a0, $s0, 0x4
    lhu $a1, 0x2C($s0)
    andi $v0, $v0, 0x1F
    addiu $v0, $v0, 0x14
    jal TurnY
     sh $v0, 0x5A($s0)
    lw $a0, 0x0($s0)
    jal ActorSetFace
     li $a1, 0x4
    jal TownPersonFirstFrame
     addu $a0, $s0, $zero
    lui $a0, %hi(TownActWalk)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownActWalk)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80029840 TownActCallInit
# WHAT IT DOES: Starts the act of a person who walks and calls out once.
# HOW: Clears its record, turns the model the way it goes and shows it. The call comes after 19 to 50 frames.
# Entry: the task. Exit: nothing.
.section .text.TownActCallInit, "ax", @progbits
.globl TownActCallInit
TownActCallInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    sb $zero, 0x5E($s0)
    sb $zero, 0x61($s0)
    jal RandomNextSecond
     sb $zero, 0x62($s0)
    addiu $a0, $s0, 0x4
    lhu $a1, 0x2C($s0)
    andi $v0, $v0, 0x1F
    addiu $v0, $v0, 0x14
    jal TurnY
     sh $v0, 0x5A($s0)
    jal TownPersonFirstFrame
     addu $a0, $s0, $zero
    lui $a0, %hi(TownActWalk)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownActWalk)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8002989C TownActCallInitSecond
# WHAT IT DOES: Starts the act of a person who walks and calls out once: a second one like TownActCallInit.
# HOW: Clears its record, turns the model the way it goes and shows it. The call comes after 19 to 50 frames.
# Entry: the task. Exit: nothing.
.section .text.TownActCallInitSecond, "ax", @progbits
.globl TownActCallInitSecond
TownActCallInitSecond:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    sb $zero, 0x5E($s0)
    sb $zero, 0x61($s0)
    jal RandomNextSecond
     sb $zero, 0x62($s0)
    addiu $a0, $s0, 0x4
    lhu $a1, 0x2C($s0)
    andi $v0, $v0, 0x1F
    addiu $v0, $v0, 0x14
    jal TurnY
     sh $v0, 0x5A($s0)
    jal TownPersonFirstFrame
     addu $a0, $s0, $zero
    lui $a0, %hi(TownActWalk)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownActWalk)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800298F8 TownActCallInitThird
# WHAT IT DOES: Starts the act of a person who walks and calls out once: a third one like TownActCallInit.
# HOW: Clears its record, turns the model the way it goes and shows it. The call comes after 19 to 50 frames.
# Entry: the task. Exit: nothing.
.section .text.TownActCallInitThird, "ax", @progbits
.globl TownActCallInitThird
TownActCallInitThird:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    sb $zero, 0x5E($s0)
    sb $zero, 0x61($s0)
    jal RandomNextSecond
     sb $zero, 0x62($s0)
    addiu $a0, $s0, 0x4
    lhu $a1, 0x2C($s0)
    andi $v0, $v0, 0x1F
    addiu $v0, $v0, 0x14
    jal TurnY
     sh $v0, 0x5A($s0)
    jal TownPersonFirstFrame
     addu $a0, $s0, $zero
    lui $a0, %hi(TownActWalk)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownActWalk)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80029954 TownActWalk
# WHAT IT DOES: Walks a person who only walks, and calls out once if a timer is set.
# HOW: Counts the timer down; at 1 the call sounds. In act 9 the movement never counts as ended. When a talk begins it notes what it was doing and turns to it.
# Entry: the task. Exit: nothing.
.section .text.TownActWalk, "ax", @progbits
.globl TownActWalk
TownActWalk:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    jal SceneMemory
     sw $s1, 0x1C($sp)
    addu $s2, $zero, $zero
    addu $a0, $s0, $zero
    jal TownPersonStep
     addu $s1, $v0, $zero
    beq $v0, $zero, 1f
     nop
    lui $a0, %hi(TownPersonLeave)
    addiu $a0, $a0, %lo(TownPersonLeave)
    jal TaskSetStep
     li $s2, 0x1
1:
    jal TownPersonShow
     addu $a0, $s0, $zero
    lw $v0, 0x18($s0)
    sw $v0, 0x408($s1)
    lw $v0, 0x20($s0)
    sw $v0, 0x410($s1)
    lh $v0, 0x5A($s0)
    beq $v0, $zero, 2f
     addu $v1, $v0, $zero
    addiu $v0, $v1, -0x1
    sh $v0, 0x5A($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    li $v1, 0x1
    bne $v0, $v1, 2f
     nop
    jal TownPersonCall
     addu $a0, $s0, $zero
2:
    lbu $v0, 0x42A($s1)
    xori $v1, $s2, 0x1
    xori $v0, $v0, 0x11
    sltiu $v0, $v0, 0x1
    and $v0, $v0, $v1
    beq $v0, $zero, 3f
     li $v0, 0x14
    lhu $v1, 0x50($s0)
    lbu $a1, 0x5E($s0)
    lui $a0, %hi(TownPersonTalk)
    addiu $a0, $a0, %lo(TownPersonTalk)
    sb $v0, 0x5E($s0)
    lui $v0, %hi(TownActWalk)
    addiu $v0, $v0, %lo(TownActWalk)
    sh $zero, 0x50($s0)
    sw $v0, 0x3C($s0)
    sh $v1, 0x56($s0)
    jal TaskSetStep
     sb $a1, 0x5F($s0)
3:
    lbu $v1, 0x5D($s0)
    li $v0, 0x9
    beql $v1, $v0, 4f
     sb $zero, 0x62($s0)
4:
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80029A54 TownActThreeMovesInit
# WHAT IT DOES: Starts the act of a person who stops for three movements again and again.
# HOW: Clears its record, turns the model the way it goes and shows it.
# Entry: the task. Exit: nothing.
.section .text.TownActThreeMovesInit, "ax", @progbits
.globl TownActThreeMovesInit
TownActThreeMovesInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lhu $a1, 0x2C($s0)
    addiu $a0, $s0, 0x4
    sb $zero, 0x5E($s0)
    sb $zero, 0x61($s0)
    sb $zero, 0x62($s0)
    jal TurnY
     sh $zero, 0x5A($s0)
    jal TownPersonFirstFrame
     addu $a0, $s0, $zero
    lui $a0, %hi(TownActThreeMoves)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownActThreeMoves)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80029AA4 TownActThreeMoves
# WHAT IT DOES: Walks a person who stops for three movements every 120 frames.
# HOW: The second movement is held for 30 frames. When a talk begins it notes what it was doing and turns to it.
# Entry: the task. Exit: nothing.
.section .text.TownActThreeMoves, "ax", @progbits
.globl TownActThreeMoves
TownActThreeMoves:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lbu $v1, 0x5E($s0)
    addu $s1, $v0, $zero
    li $v0, 0xA
    bne $v1, $v0, 5f
     addu $s2, $zero, $zero
    lh $v1, 0x50($s0)
    li $v0, 0x11
    beq $v1, $v0, 3f
     slti $v0, $v1, 0x12
    beq $v0, $zero, 1f
     li $v0, 0x10
    beq $v1, $v0, 2f
     nop
    j 8f
     nop
1:
    li $v0, 0x12
    beq $v1, $v0, 4f
     nop
    j 8f
     nop
2:
    lb $v0, 0x62($s0)
    beq $v0, $zero, 8f
     li $v0, 0x11
    j 8f
     sh $v0, 0x50($s0)
3:
    lhu $v0, 0x5A($s0)
    li $v1, 0x1E
    addiu $v0, $v0, 0x1
    sh $v0, 0x5A($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    bne $v0, $v1, 8f
     li $v0, 0x12
    j 7f
     sh $zero, 0x5A($s0)
4:
    lb $v0, 0x62($s0)
    beq $v0, $zero, 8f
     nop
    lhu $v0, 0x58($s0)
    j 7f
     sb $zero, 0x5E($s0)
5:
    jal TownPersonStep
     addu $a0, $s0, $zero
    beq $v0, $zero, 6f
     nop
    lui $a0, %hi(TownPersonLeave)
    addiu $a0, $a0, %lo(TownPersonLeave)
    jal TaskSetStep
     li $s2, 0x1
    j 8f
     nop
6:
    lbu $v0, 0x5E($s0)
    bne $v0, $zero, 8f
     li $v1, 0x78
    lhu $v0, 0x5A($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0x5A($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    bne $v0, $v1, 8f
     li $v0, 0xA
    sb $v0, 0x5E($s0)
    li $v0, 0x10
    sh $zero, 0x5A($s0)
7:
    sh $v0, 0x50($s0)
8:
    jal TownPersonShow
     addu $a0, $s0, $zero
    lw $v0, 0x18($s0)
    sw $v0, 0x408($s1)
    lbu $v0, 0x42A($s1)
    lw $v1, 0x20($s0)
    xori $v0, $v0, 0x11
    sltiu $v0, $v0, 0x1
    sw $v1, 0x410($s1)
    xori $v1, $s2, 0x1
    and $v0, $v0, $v1
    beq $v0, $zero, 9f
     li $v0, 0x14
    lhu $v1, 0x50($s0)
    lbu $a1, 0x5E($s0)
    lui $a0, %hi(TownPersonTalk)
    addiu $a0, $a0, %lo(TownPersonTalk)
    sb $v0, 0x5E($s0)
    lui $v0, %hi(TownActThreeMoves)
    addiu $v0, $v0, %lo(TownActThreeMoves)
    sh $zero, 0x50($s0)
    sw $v0, 0x3C($s0)
    sh $v1, 0x56($s0)
    jal TaskSetStep
     sb $a1, 0x5F($s0)
9:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80029C40 TownActThreeMovesSoundInit
# WHAT IT DOES: Starts the act of a person who stops for three movements with a sound.
# HOW: Clears its record, turns the model the way it goes and shows it.
# Entry: the task. Exit: nothing.
.section .text.TownActThreeMovesSoundInit, "ax", @progbits
.globl TownActThreeMovesSoundInit
TownActThreeMovesSoundInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lhu $a1, 0x2C($s0)
    addiu $a0, $s0, 0x4
    sb $zero, 0x5E($s0)
    sb $zero, 0x61($s0)
    sb $zero, 0x62($s0)
    jal TurnY
     sh $zero, 0x5A($s0)
    jal TownPersonFirstFrame
     addu $a0, $s0, $zero
    lui $a0, %hi(TownActThreeMovesSound)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownActThreeMovesSound)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80029C90 TownActThreeMovesSound
# WHAT IT DOES: Walks a person who stops for three movements every 75 frames, with a sound shortly before.
# HOW: The first and the last movement run to their end, the middle one is held for 90 frames. The sixth person has a face and a sound more, the seventh and up have other movements. This act takes no talk.
# Entry: the task. Exit: nothing.
.section .text.TownActThreeMovesSound, "ax", @progbits
.globl TownActThreeMovesSound
TownActThreeMovesSound:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lbu $v1, 0x5E($s0)
    addu $s1, $v0, $zero
    li $v0, 0x2
    beq $v1, $v0, 3f
     slti $v0, $v1, 0x3
    beq $v0, $zero, 1f
     li $v0, 0x1
    beq $v1, $v0, 2f
     nop
    j 5f
     nop
1:
    li $v0, 0x3
    beq $v1, $v0, 4f
     nop
    j 5f
     nop
2:
    lb $v0, 0x62($s0)
    beq $v0, $zero, 9f
     li $v0, 0x2
    lhu $v1, 0x50($s0)
    lbu $a0, 0x5C($s0)
    sb $v0, 0x5E($s0)
    li $v0, 0x5
    addiu $v1, $v1, 0x1
    bne $a0, $v0, 9f
     sh $v1, 0x50($s0)
    jal SoundOnceFullLowEcho
     li $a0, 0xD6
    j 9f
     nop
3:
    lhu $v0, 0x5A($s0)
    li $v1, 0x5A
    addiu $v0, $v0, 0x1
    sh $v0, 0x5A($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    bne $v0, $v1, 9f
     li $v0, 0x3
    lhu $v1, 0x50($s0)
    sh $zero, 0x5A($s0)
    sb $v0, 0x5E($s0)
    addiu $v1, $v1, 0x1
    j 9f
     sh $v1, 0x50($s0)
4:
    lb $v0, 0x62($s0)
    beq $v0, $zero, 9f
     li $a1, -0x1
    lw $a0, 0x0($s0)
    lhu $v0, 0x58($s0)
    sb $zero, 0x5E($s0)
    jal ActorSetFace
     sh $v0, 0x50($s0)
    j 9f
     nop
5:
    jal TownPersonStep
     addu $a0, $s0, $zero
    beq $v0, $zero, 6f
     nop
    lui $a0, %hi(TownPersonLeave)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownPersonLeave)
    j 9f
     nop
6:
    lbu $v0, 0x5E($s0)
    bne $v0, $zero, 9f
     nop
    lhu $v0, 0x5A($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0x5A($s0)
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    li $v0, 0x4B
    bne $v1, $v0, 8f
     li $v0, 0x37
    lbu $v0, 0x5C($s0)
    li $v1, 0x1
    sb $v1, 0x5E($s0)
    li $v1, 0x16
    sh $zero, 0x5A($s0)
    sltiu $v0, $v0, 0x6
    bne $v0, $zero, 7f
     sh $v1, 0x50($s0)
    li $v0, 0xA
    sh $v0, 0x50($s0)
7:
    lbu $v1, 0x5C($s0)
    li $v0, 0x5
    bne $v1, $v0, 9f
     nop
    lw $a0, 0x0($s0)
    jal ActorSetFace
     addu $a1, $zero, $zero
    j 9f
     nop
8:
    bne $v1, $v0, 9f
     nop
    jal TownPersonMoveSound
     addu $a0, $s0, $zero
9:
    jal TownPersonShow
     addu $a0, $s0, $zero
    lw $v0, 0x18($s0)
    sw $v0, 0x408($s1)
    lw $v0, 0x20($s0)
    sw $v0, 0x410($s1)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80029E58 TownActOtherMovesInit
# WHAT IT DOES: Starts the act of a person who stops for three other movements again and again.
# HOW: Clears its record, turns the model the way it goes and shows it.
# Entry: the task. Exit: nothing.
.section .text.TownActOtherMovesInit, "ax", @progbits
.globl TownActOtherMovesInit
TownActOtherMovesInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lhu $a1, 0x2C($s0)
    addiu $a0, $s0, 0x4
    sb $zero, 0x5E($s0)
    sb $zero, 0x61($s0)
    sb $zero, 0x62($s0)
    jal TurnY
     sh $zero, 0x5A($s0)
    jal TownPersonFirstFrame
     addu $a0, $s0, $zero
    lui $a0, %hi(TownActOtherMoves)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownActOtherMoves)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80029EA8 TownActOtherMoves
# WHAT IT DOES: Walks a person who stops for three other movements every 120 frames.
# HOW: The second movement is held for 45 frames. When a talk begins it notes what it was doing and turns to it.
# Entry: the task. Exit: nothing.
.section .text.TownActOtherMoves, "ax", @progbits
.globl TownActOtherMoves
TownActOtherMoves:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lbu $v1, 0x5E($s0)
    addu $s1, $v0, $zero
    li $v0, 0x1
    bne $v1, $v0, 5f
     addu $s2, $zero, $zero
    lh $v1, 0x50($s0)
    li $v0, 0x14
    beq $v1, $v0, 3f
     slti $v0, $v1, 0x15
    beq $v0, $zero, 1f
     li $v0, 0x13
    beq $v1, $v0, 2f
     nop
    j 8f
     nop
1:
    li $v0, 0x15
    beq $v1, $v0, 4f
     nop
    j 8f
     nop
2:
    lb $v0, 0x62($s0)
    beq $v0, $zero, 8f
     li $v0, 0x14
    j 8f
     sh $v0, 0x50($s0)
3:
    lhu $v0, 0x5A($s0)
    li $v1, 0x2D
    addiu $v0, $v0, 0x1
    sh $v0, 0x5A($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    bne $v0, $v1, 8f
     li $v0, 0x15
    j 7f
     sh $zero, 0x5A($s0)
4:
    lb $v0, 0x62($s0)
    beq $v0, $zero, 8f
     nop
    lhu $v0, 0x58($s0)
    j 7f
     sb $zero, 0x5E($s0)
5:
    jal TownPersonStep
     addu $a0, $s0, $zero
    beq $v0, $zero, 6f
     nop
    lui $a0, %hi(TownPersonLeave)
    addiu $a0, $a0, %lo(TownPersonLeave)
    jal TaskSetStep
     li $s2, 0x1
    j 8f
     nop
6:
    lbu $v0, 0x5E($s0)
    bne $v0, $zero, 8f
     li $v1, 0x78
    lhu $v0, 0x5A($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0x5A($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    bne $v0, $v1, 8f
     li $v0, 0x1
    sb $v0, 0x5E($s0)
    li $v0, 0x13
    sh $zero, 0x5A($s0)
7:
    sh $v0, 0x50($s0)
8:
    jal TownPersonShow
     addu $a0, $s0, $zero
    lw $v0, 0x18($s0)
    sw $v0, 0x408($s1)
    lbu $v0, 0x42A($s1)
    lw $v1, 0x20($s0)
    xori $v0, $v0, 0x11
    sltiu $v0, $v0, 0x1
    sw $v1, 0x410($s1)
    xori $v1, $s2, 0x1
    and $v0, $v0, $v1
    beq $v0, $zero, 9f
     li $v0, 0x14
    lhu $v1, 0x50($s0)
    lbu $a1, 0x5E($s0)
    lui $a0, %hi(TownPersonTalk)
    addiu $a0, $a0, %lo(TownPersonTalk)
    sb $v0, 0x5E($s0)
    lui $v0, %hi(TownActOtherMoves)
    addiu $v0, $v0, %lo(TownActOtherMoves)
    sh $zero, 0x50($s0)
    sw $v0, 0x3C($s0)
    sh $v1, 0x56($s0)
    jal TaskSetStep
     sb $a1, 0x5F($s0)
9:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8002A044 TownPersonCall
# WHAT IT DOES: Lets the person call out.
# HOW: The sound goes by the act, and in acts 13 and 14 by the person.
# Entry: the task. Exit: nothing.
.section .text.TownPersonCall, "ax", @progbits
.globl TownPersonCall
TownPersonCall:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v1, 0x5D($a0)
    li $v0, 0xC
    beq $v1, $v0, 2f
     sh $zero, 0x5A($a0)
    slti $v0, $v1, 0xD
    beq $v0, $zero, 1f
     li $v0, 0xB
    beq $v1, $v0, 5f
     li $a0, 0xB2
    j 6f
     nop
1:
    li $v0, 0xD
    beq $v1, $v0, 3f
     li $v0, 0xE
    beq $v1, $v0, 4f
     nop
    j 6f
     nop
2:
    j 5f
     li $a0, 0x112
3:
    lbu $v0, 0x5C($a0)
    sll $v0, $v0, 1
    lui $a0, %hi(town_act_13_sounds)
    addu $a0, $a0, $v0
    j 5f
     lhu $a0, %lo(town_act_13_sounds)($a0)
4:
    lbu $v0, 0x5C($a0)
    sll $v0, $v0, 1
    lui $a0, %hi(town_act_14_sounds)
    addu $a0, $a0, $v0
    lhu $a0, %lo(town_act_14_sounds)($a0)
5:
    jal SoundOnceFullLowEcho
     nop
6:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8002A0DC TownPersonMoveSound
# WHAT IT DOES: Plays the person's sound of the act of three movements.
# HOW: Takes it from a table.
# Entry: the task. Exit: nothing.
.section .text.TownPersonMoveSound, "ax", @progbits
.globl TownPersonMoveSound
TownPersonMoveSound:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v0, 0x5C($a0)
    sll $v0, $v0, 1
    lui $a0, %hi(town_move_sounds)
    addu $a0, $a0, $v0
    jal SoundOnceFullLowEcho
     lhu $a0, %lo(town_move_sounds)($a0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8002A108 TownActSimpleInit
# WHAT IT DOES: Starts the act of a person who only walks, the simplest one. Nothing is known to reach it.
# HOW: Clears its record, turns the model the way it goes and shows it.
# Entry: the task. Exit: nothing.
.section .text.TownActSimpleInit, "ax", @progbits
.globl TownActSimpleInit
TownActSimpleInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lhu $a1, 0x2C($s0)
    addiu $a0, $s0, 0x4
    sb $zero, 0x5E($s0)
    sb $zero, 0x61($s0)
    jal TurnY
     sb $zero, 0x62($s0)
    jal TownPersonFirstFrame
     addu $a0, $s0, $zero
    lui $a0, %hi(TownActSimple)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownActSimple)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8002A154 TownActSimple
# WHAT IT DOES: Walks a person who only walks and can be talked to.
# HOW: As the other acts, with nothing on the way. A talk may begin even at the path's end.
# Entry: the task. Exit: nothing.
.section .text.TownActSimple, "ax", @progbits
.globl TownActSimple
TownActSimple:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addu $a0, $s0, $zero
    jal TownPersonStep
     addu $s1, $v0, $zero
    beq $v0, $zero, 1f
     nop
    lui $a0, %hi(TownPersonLeave)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownPersonLeave)
1:
    jal TownPersonShow
     addu $a0, $s0, $zero
    lw $v0, 0x18($s0)
    lbu $v1, 0x42A($s1)
    sw $v0, 0x408($s1)
    lw $v0, 0x20($s0)
    sw $v0, 0x410($s1)
    li $v0, 0x11
    bne $v1, $v0, 2f
     li $v0, 0x14
    lhu $v1, 0x50($s0)
    lbu $a1, 0x5E($s0)
    lui $a0, %hi(TownPersonTalk)
    addiu $a0, $a0, %lo(TownPersonTalk)
    sb $v0, 0x5E($s0)
    lui $v0, %hi(TownActSimple)
    addiu $v0, $v0, %lo(TownActSimple)
    sh $zero, 0x50($s0)
    sw $v0, 0x3C($s0)
    sh $v1, 0x56($s0)
    jal TaskSetStep
     sb $a1, 0x5F($s0)
2:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8002A1F8 TownActNothing
# WHAT IT DOES: Does nothing. Nothing is known to reach it.
# HOW: Its body is empty.
# Entry: nothing. Exit: nothing.
.section .text.TownActNothing, "ax", @progbits
.globl TownActNothing
TownActNothing:
    jr $ra
     nop

# @routine 8002A200 TownPersonTalk
# WHAT IT DOES: Runs a person who is talking with the player.
# HOW: Turns to the player and talks, then turns back; when the talk is over the act goes on where it was.
# Entry: the task. Exit: nothing.
.section .text.TownPersonTalk, "ax", @progbits
.globl TownPersonTalk
TownPersonTalk:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lbu $v1, 0x5E($s0)
    addu $s1, $v0, $zero
    li $v0, 0x14
    beq $v1, $v0, 1f
     li $v0, 0x15
    beq $v1, $v0, 2f
     nop
    j 4f
     nop
1:
    jal TownPersonTalkStep
     addu $a0, $s0, $zero
    j 3f
     nop
2:
    jal TownPersonTurnBack
     addu $a0, $s0, $zero
3:
    lhu $a1, 0x30($s0)
    jal TurnY
     addiu $a0, $s0, 0x4
4:
    jal TownPersonShow
     addu $a0, $s0, $zero
    lbu $v0, 0x42A($s1)
    bne $v0, $zero, 5f
     nop
    jal TaskSetStep
     lw $a0, 0x3C($s0)
5:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8002A290 TownPersonFirstFrame
# WHAT IT DOES: Shows a person for the first frame of an act.
# HOW: Places the model, starts its movement and draws it.
# Entry: the task. Exit: nothing.
.section .text.TownPersonFirstFrame, "ax", @progbits
.globl TownPersonFirstFrame
TownPersonFirstFrame:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $a0, 0x0($s0)
    jal ActorSetPlace
     addiu $a1, $s0, 0x4
    lw $a0, 0x0($s0)
    jal ActorPlay
     lh $a1, 0x50($s0)
    jal ActorDraw
     lw $a0, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8002A2D0 TownPersonShow
# WHAT IT DOES: Shows a person.
# HOW: Places the model, starts a movement that has changed, moves the model on and counts the movement's rounds. Movement 0x98 is followed by another at its end.
# Entry: the task. Exit: nothing.
.section .text.TownPersonShow, "ax", @progbits
.globl TownPersonShow
TownPersonShow:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lw $a0, 0x0($s0)
    jal ActorSetPlace
     addiu $a1, $s0, 0x4
    lh $v1, 0x50($s0)
    lh $v0, 0x52($s0)
    beq $v1, $v0, 1f
     addu $a2, $v1, $zero
    lw $a0, 0x0($s0)
    lh $a1, 0x50($s0)
    jal ActorPlay
     sh $a2, 0x52($s0)
    sb $zero, 0x62($s0)
1:
    lb $v1, 0x62($s0)
    li $v0, -0x1
    beq $v1, $v0, 2f
     addu $v0, $zero, $zero
    lw $a0, 0x0($s0)
    jal ActorStep
     nop
2:
    beq $v0, $zero, 4f
     li $v1, 0x1
    lbu $v0, 0x62($s0)
    sb $v1, 0x37($s0)
    lh $v1, 0x50($s0)
    andi $v0, $v0, 0x7F
    addiu $v0, $v0, 0x1
    sb $v0, 0x62($s0)
    li $v0, 0x98
    bne $v1, $v0, 4f
     li $v0, 0x2
    lbu $v1, 0x5E($s0)
    beq $v1, $v0, 3f
     li $v0, 0x90
    lhu $v0, 0x58($s0)
3:
    sh $v0, 0x50($s0)
4:
    jal ActorDraw
     lw $a0, 0x0($s0)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
