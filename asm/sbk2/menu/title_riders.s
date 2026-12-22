# The riders who stand and move on the title screen, and what two of them do
# when a button code is right.

.set noreorder
.set noat
.set nomacro

# @routine 800168F4 TitleRiderStart
# WHAT IT DOES: Makes a rider of the title.
# HOW: Models 50 and on, one for each; begins with the first row of motions.
# Entry: the task's work, with who it is. Exit: nothing.
.section .text.TitleRiderStart, "ax", @progbits
.globl TitleRiderStart
TitleRiderStart:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $a0, 0x2F($s0)
    addiu $a1, $v0, 0x1D8
    jal ActorMakePlain
     addiu $a0, $a0, 0x32
    lui $a0, %hi(TitleRiderEnd)
    addiu $a0, $a0, %lo(TitleRiderEnd)
    jal TaskSetEnd
     sw $v0, 0x0($s0)
    ori $v0, $zero, 0x8000
    sb $zero, 0x32($s0)
    sw $v0, 0x24($s0)
    sb $zero, 0x2E($s0)
    lui $v0, %hi(title_rider_motions)
    lw $v0, %lo(title_rider_motions)($v0)
    lui $a0, %hi(TitleRiderReady)
    addiu $a0, $a0, %lo(TitleRiderReady)
    sb $zero, 0x31($s0)
    jal TaskSetStep
     sw $v0, 0x28($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80016964 TitleRiderReady
# WHAT IT DOES: Puts a rider in his place when his model is loaded.
# HOW: Takes the place from a table and starts the first motion.
# Entry: the task's work. Exit: nothing.
.section .text.TitleRiderReady, "ax", @progbits
.globl TitleRiderReady
TitleRiderReady:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lbu $a1, 0x2F($s0)
    lw $a0, 0x0($s0)
    lui $s1, %hi(title_rider_places)
    addiu $s1, $s1, %lo(title_rider_places)
    sll $a1, $a1, 5
    jal ActorSetPlace
     addu $a1, $a1, $s1
    lbu $a1, 0x2F($s0)
    addiu $a0, $s0, 0x4
    li $a2, 0x20
    sll $a1, $a1, 5
    jal memcpy
     addu $a1, $a1, $s1
    lw $v0, 0x28($s0)
    lw $a0, 0x0($s0)
    lhu $v0, 0x0($v0)
    sh $v0, 0x2C($s0)
    lw $v0, 0x28($s0)
    lh $a1, 0x2C($s0)
    addiu $v0, $v0, 0x2
    jal ActorPlay
     sw $v0, 0x28($s0)
    lw $a0, 0x0($s0)
    jal ActorDraw
     nop
    lui $a0, %hi(TitleRiderUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TitleRiderUpdate)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80016A00 TitleRiderUpdate
# WHAT IT DOES: Moves a rider of the title.
# HOW: Goes through his row of motions and then takes the other row, with another face. The second row starts the music that waits.
#      Riders 6 and 5 do something of their own when the first or the second code is right.
# Entry: the task's work. Exit: nothing.
.section .text.TitleRiderUpdate, "ax", @progbits
.globl TitleRiderUpdate
TitleRiderUpdate:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lw $a0, 0x0($s1)
    jal ActorStep
     addu $s2, $v0, $zero
    lw $a0, 0x0($s1)
    jal ActorDraw
     addu $s0, $v0, $zero
    beq $s0, $zero, 6f
     nop
    lw $v0, 0x28($s1)
    lhu $s0, 0x0($v0)
    addiu $v0, $v0, 0x2
    sw $v0, 0x28($s1)
    ori $v0, $zero, 0xFFFF
    andi $v1, $s0, 0xFFFF
    bne $v1, $v0, 5f
     nop
    lbu $v0, 0x2E($s1)
    addiu $v0, $v0, 0x1
    andi $v0, $v0, 0x1
    sb $v0, 0x2E($s1)
    sll $v0, $v0, 2
    lui $at, %hi(title_rider_motions)
    addu $at, $at, $v0
    lw $v0, %lo(title_rider_motions)($at)
    lbu $v1, 0x2E($s1)
    sw $v0, 0x28($s1)
    lhu $s0, 0x0($v0)
    addiu $v0, $v0, 0x2
    sw $v0, 0x28($s1)
    li $v0, 0x1
    bne $v1, $v0, 3f
     li $a1, -0x1
    lbu $v0, 0x3C1($s2)
    beq $v0, $zero, 1f
     li $v0, 0x1
    sb $v0, 0x3C1($s2)
1:
    lbu $v1, 0x2F($s1)
    li $v0, 0x5
    beq $v1, $v0, 5f
     li $v0, 0x4
    beq $v1, $v0, 2f
     addu $a1, $zero, $zero
    lw $a0, 0x0($s1)
    j 4f
     nop
2:
    lw $a0, 0x0($s1)
    j 4f
     li $a1, 0x4
3:
    lw $a0, 0x0($s1)
4:
    jal ActorSetFace
     nop
5:
    lw $a0, 0x0($s1)
    sll $a1, $s0, 16
    sra $a1, $a1, 16
    jal ActorPlay
     sh $s0, 0x2C($s1)
6:
    lbu $v1, 0x2F($s1)
    li $v0, 0x6
    bne $v1, $v0, 8f
     li $v0, 0x5
    lbu $v1, 0x3C0($s2)
    li $v0, 0xF0
    bne $v1, $v0, 7f
     li $v0, 0x5
    lui $a0, %hi(TitleRiderBeforeFlight)
    j 9f
     addiu $a0, $a0, %lo(TitleRiderBeforeFlight)
7:
    lbu $v1, 0x2F($s1)
8:
    bne $v1, $v0, 10f
     li $v0, 0xF0
    lbu $v1, 0x3BF($s2)
    bne $v1, $v0, 10f
     nop
    lui $a0, %hi(TitleRiderBeforeAnswer)
    addiu $a0, $a0, %lo(TitleRiderBeforeAnswer)
9:
    jal TaskSetStep
     nop
10:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80016B68 TitleRiderBeforeFlight
# WHAT IT DOES: Leads the seventh rider to his leaving after the longer code.
# HOW: Lets the row of motions end, or stops it after motion 4, and starts motion 8.
# Entry: the task's work. Exit: nothing.
.section .text.TitleRiderBeforeFlight, "ax", @progbits
.globl TitleRiderBeforeFlight
TitleRiderBeforeFlight:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lw $a0, 0x0($s1)
    jal ActorStep
     nop
    lw $a0, 0x0($s1)
    jal ActorDraw
     addu $s0, $v0, $zero
    beq $s0, $zero, 4f
     li $v0, 0x4
    lhu $v1, 0x2C($s1)
    bne $v1, $v0, 1f
     nop
    lw $a0, 0x0($s1)
    jal ActorPlay
     li $a1, 0x8
    lui $a0, %hi(TitleRiderFlight)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TitleRiderFlight)
    j 4f
     nop
1:
    lw $v0, 0x28($s1)
    lhu $a0, 0x0($v0)
    ori $v0, $zero, 0xFFFF
    andi $v1, $a0, 0xFFFF
    beq $v1, $v0, 2f
     li $v0, 0x8
    lw $v0, 0x28($s1)
    sh $a0, 0x2C($s1)
    addiu $v0, $v0, 0x2
    j 3f
     sw $v0, 0x28($s1)
2:
    lui $a0, %hi(TitleRiderFlight)
    addiu $a0, $a0, %lo(TitleRiderFlight)
    jal TaskSetStep
     sh $v0, 0x2C($s1)
3:
    lw $a0, 0x0($s1)
    jal ActorPlay
     lh $a1, 0x2C($s1)
4:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80016C28 TitleRiderFlight
# WHAT IT DOES: Lets the seventh rider fly off the top of the title.
# HOW: Motion 9 after motion 8, then up, nine hundredths faster each frame, until he is far enough up.
# Entry: the task's work. Exit: nothing.
.section .text.TitleRiderFlight, "ax", @progbits
.globl TitleRiderFlight
TitleRiderFlight:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lw $a0, 0x0($s0)
    jal ActorStep
     nop
    lw $a0, 0x0($s0)
    jal ActorDraw
     addu $s1, $v0, $zero
    lbu $v1, 0x32($s0)
    beq $v1, $zero, 1f
     li $v0, 0x1
    beq $v1, $v0, 2f
     lui $v0, 0x51EB                      # 0x51EB0000
    j 3f
     nop
1:
    beq $s1, $zero, 3f
     nop
    lw $a0, 0x0($s0)
    jal ActorPlay
     li $a1, 0x9
    li $v0, 0x1
    j 3f
     sb $v0, 0x32($s0)
2:
    lw $a3, 0x24($s0)
    ori $v0, $v0, 0x851F
    mult $a3, $v0
    lw $a0, 0x0($s0)
    addiu $a1, $s0, 0x4
    lw $a2, 0x1C($s0)
    sra $v0, $a3, 31
    mfhi $t0
    sra $v1, $t0, 5
    subu $v1, $v1, $v0
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    addu $a3, $a3, $v0
    addu $a2, $a2, $a3
    sw $a3, 0x24($s0)
    jal ActorSetPlace
     sw $a2, 0x1C($s0)
    lw $v1, 0x1C($s0)
    lui $v0, 0x57                        # 0x0057FFFF
    ori $v0, $v0, 0xFFFF
    slt $v0, $v0, $v1
    beq $v0, $zero, 3f
     nop
    jal TaskEnd
     nop
3:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80016D0C TitleRiderBeforeAnswer
# WHAT IT DOES: Leads the sixth rider to his own motion after the shorter code.
# HOW: As TitleRiderBeforeFlight, and has his face change 17 frames later.
# Entry: the task's work. Exit: nothing.
.section .text.TitleRiderBeforeAnswer, "ax", @progbits
.globl TitleRiderBeforeAnswer
TitleRiderBeforeAnswer:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lw $a0, 0x0($s1)
    jal ActorStep
     nop
    lw $a0, 0x0($s1)
    jal ActorDraw
     addu $s0, $v0, $zero
    beq $s0, $zero, 4f
     li $v0, 0x4
    lhu $v1, 0x2C($s1)
    bne $v1, $v0, 1f
     li $a1, 0x8
    lw $a0, 0x0($s1)
    li $v0, 0x8
    sh $v0, 0x2C($s1)
    li $v0, 0x11
    jal ActorPlay
     sb $v0, 0x31($s1)
    lui $a0, %hi(TitleRiderAnswer)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TitleRiderAnswer)
    j 4f
     nop
1:
    lw $v0, 0x28($s1)
    lhu $a0, 0x0($v0)
    ori $v0, $zero, 0xFFFF
    andi $v1, $a0, 0xFFFF
    beq $v1, $v0, 2f
     li $v0, 0x8
    lw $v0, 0x28($s1)
    sh $a0, 0x2C($s1)
    addiu $v0, $v0, 0x2
    j 3f
     sw $v0, 0x28($s1)
2:
    lui $a0, %hi(TitleRiderAnswer)
    addiu $a0, $a0, %lo(TitleRiderAnswer)
    sh $v0, 0x2C($s1)
    li $v0, 0x11
    jal TaskSetStep
     sb $v0, 0x31($s1)
3:
    lw $a0, 0x0($s1)
    jal ActorPlay
     lh $a1, 0x2C($s1)
4:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80016DE0 TitleRiderAnswer
# WHAT IT DOES: Shows the sixth rider's own motion.
# HOW: Motion 9 follows motion 8; the face changes when the wait is over.
# Entry: the task's work. Exit: nothing.
.section .text.TitleRiderAnswer, "ax", @progbits
.globl TitleRiderAnswer
TitleRiderAnswer:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s0, 0x10($sp)
    jal ActorStep
     lw $a0, 0x0($s1)
    lw $a0, 0x0($s1)
    jal ActorDraw
     addu $s0, $v0, $zero
    beq $s0, $zero, 1f
     li $v0, 0x8
    lhu $a1, 0x2C($s1)
    andi $v1, $a1, 0xFFFF
    bne $v1, $v0, 1f
     addiu $v0, $a1, 0x1
    lw $a0, 0x0($s1)
    sll $a1, $v0, 16
    sra $a1, $a1, 16
    jal ActorPlay
     sh $v0, 0x2C($s1)
1:
    lbu $v0, 0x31($s1)
    beq $v0, $zero, 2f
     addiu $v0, $v0, -0x1
    sb $v0, 0x31($s1)
    andi $v0, $v0, 0xFF
    bne $v0, $zero, 2f
     nop
    lw $a0, 0x0($s1)
    jal ActorSetFace
     li $a1, 0x2
2:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80016E70 TitleRiderEnd
# WHAT IT DOES: Gives a rider's model back.
# HOW: Frees it when the task ends.
# Entry: the task's work. Exit: nothing.
.section .text.TitleRiderEnd, "ax", @progbits
.globl TitleRiderEnd
TitleRiderEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal ActorFree
     lw $a0, 0x0($s0)
    sw $v0, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
