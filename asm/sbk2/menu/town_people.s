# The person who walks about in the town: chosen, set on a path, taken away at
# its end and brought back with something else to do.

.set noreorder
.set noat
.set nomacro

# @routine 80028600 TownPersonInit
# WHAT IT DOES: Makes a person of the town: the task's first run.
# HOW: Draws something to do from the person's sixteen chances and makes the model for it. In some acts the person does not stop for the player.
# Entry: the task, with who it is. Exit: nothing.
.section .text.TownPersonInit, "ax", @progbits
.globl TownPersonInit
TownPersonInit:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x20($sp)
    jal SceneMemory
     sw $s1, 0x1C($sp)
    lbu $v1, 0x5C($s0)
    sll $v1, $v1, 1
    lui $at, %hi(town_person_radii)
    addu $at, $at, $v1
    lhu $v1, %lo(town_person_radii)($at)
    addu $s1, $v0, $zero
    jal RandomNextSecond
     sh $v1, 0x418($s1)
    lbu $v1, 0x5C($s0)
    lui $a0, %hi(town_act_chances)
    addiu $a0, $a0, %lo(town_act_chances)
    andi $v0, $v0, 0xF
    sll $v1, $v1, 4
    addu $v1, $v1, $a0
    addu $v1, $v1, $v0
    lbu $v0, 0x0($v1)
    sb $v0, 0x5D($s0)
    sb $v0, 0x42D($s1)
    lbu $t0, 0x5D($s0)
    xori $v1, $t0, 0x5
    sltiu $v1, $v1, 0x1
    xori $v0, $t0, 0xB
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 2f
     li $v0, 0x5
    bne $t0, $v0, 1f
     addu $a1, $s1, $zero
    lbu $a0, 0x5C($s0)
    addu $a2, $zero, $zero
    li $a3, -0x1
    sw $zero, 0x10($sp)
    sw $t0, 0x14($sp)
    jal ActorMake
     addiu $a0, $a0, 0x50
    j 3f
     sw $v0, 0x0($s0)
1:
    lbu $a0, 0x5C($s0)
    addu $a2, $zero, $zero
    j 5f
     addu $a3, $zero, $zero
2:
    sltiu $v1, $t0, 0xB
    xori $v0, $t0, 0x10
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 4f
     addu $a1, $s1, $zero
    lbu $a0, 0x5C($s0)
    jal ActorMakePlain
     addiu $a0, $a0, 0x50
    sw $v0, 0x0($s0)
3:
    j 6f
     sb $zero, 0x421($s1)
4:
    lbu $a0, 0x5C($s0)
    addu $a2, $zero, $zero
    addu $a3, $zero, $zero
    li $v0, -0x1
5:
    sw $zero, 0x10($sp)
    sw $v0, 0x14($sp)
    jal ActorMake
     addiu $a0, $a0, 0x50
    sw $v0, 0x0($s0)
    li $v0, 0x1
    sb $v0, 0x421($s1)
6:
    lui $a0, %hi(TownPersonEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(TownPersonEnd)
    lui $a0, %hi(TownPersonWaitTown)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownPersonWaitTown)
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80028744 TownPersonReturn
# WHAT IT DOES: Brings the person back with something else to do.
# HOW: Draws until the act is one with a path of the common kind, then makes the model as TownPersonInit does.
# Entry: the task. Exit: nothing.
.section .text.TownPersonReturn, "ax", @progbits
.globl TownPersonReturn
TownPersonReturn:
    addiu $sp, $sp, -0x30
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    jal SceneMemory
     sw $s1, 0x1C($sp)
    addu $s1, $v0, $zero
    lui $s4, %hi(town_act_chances)
    addiu $s4, $s4, %lo(town_act_chances)
    lui $s3, %hi(town_act_paths)
    addiu $s3, $s3, %lo(town_act_paths)
    li $s2, 0x4
1:
    jal RandomNextSecond
     nop
    lbu $v1, 0x5C($s0)
    andi $v0, $v0, 0xF
    sll $v1, $v1, 4
    addu $v1, $v1, $s4
    addu $v1, $v1, $v0
    lbu $v1, 0x0($v1)
    sll $v0, $v1, 1
    addu $v0, $v0, $s3
    sb $v1, 0x5D($s0)
    lh $v0, 0x0($v0)
    beq $v0, $s2, 1b
     nop
    sb $v1, 0x42D($s1)
    lbu $t0, 0x5D($s0)
    xori $v1, $t0, 0x5
    sltiu $v1, $v1, 0x1
    xori $v0, $t0, 0xB
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 3f
     li $v0, 0x5
    bne $t0, $v0, 2f
     addu $a1, $s1, $zero
    lbu $a0, 0x5C($s0)
    addu $a2, $zero, $zero
    li $a3, -0x1
    sw $zero, 0x10($sp)
    sw $t0, 0x14($sp)
    jal ActorMake
     addiu $a0, $a0, 0x50
    j 4f
     sw $v0, 0x0($s0)
2:
    lbu $a0, 0x5C($s0)
    addu $a2, $zero, $zero
    j 6f
     addu $a3, $zero, $zero
3:
    sltiu $v1, $t0, 0xB
    xori $v0, $t0, 0x10
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 5f
     addu $a1, $s1, $zero
    lbu $a0, 0x5C($s0)
    jal ActorMakePlain
     addiu $a0, $a0, 0x50
    sw $v0, 0x0($s0)
4:
    j 7f
     sb $zero, 0x421($s1)
5:
    lbu $a0, 0x5C($s0)
    addu $a2, $zero, $zero
    addu $a3, $zero, $zero
    li $v0, -0x1
6:
    sw $zero, 0x10($sp)
    sw $v0, 0x14($sp)
    jal ActorMake
     addiu $a0, $a0, 0x50
    sw $v0, 0x0($s0)
    li $v0, 0x1
    sb $v0, 0x421($s1)
7:
    lui $a0, %hi(TownPersonWaitTown)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownPersonWaitTown)
    lw $ra, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 800288A0 TownPersonWaitTown
# WHAT IT DOES: Waits until the town is ready for the person.
# HOW: Watches the scene's flag.
# Entry: nothing. Exit: nothing.
.section .text.TownPersonWaitTown, "ax", @progbits
.globl TownPersonWaitTown
TownPersonWaitTown:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    lbu $v0, 0x429($v0)
    bne $v0, $zero, 1f
     nop
    lui $a0, %hi(TownPersonStart)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownPersonStart)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800288D4 TownPersonStart
# WHAT IT DOES: Sets the person at one end of the act's path.
# HOW: Finds the path by going over the ones before it, draws the end it starts from, looks at the next point, and takes speed, movement and routine from the act's tables.
# Entry: the task. Exit: nothing.
.section .text.TownPersonStart, "ax", @progbits
.globl TownPersonStart
TownPersonStart:
    addiu $sp, $sp, -0x30
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x28($sp)
    jal SceneMemory
     sw $s1, 0x24($sp)
    addiu $a0, $s0, 0x4
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    jal memcpy
     addu $s1, $v0, $zero
    sb $zero, 0x42E($s1)
    lbu $v0, 0x5D($s0)
    xori $v1, $v0, 0x5
    sltiu $v1, $v1, 0x1
    xori $v0, $v0, 0xB
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 1f
     li $a1, 0x1
    lw $a0, 0x0($s0)
    j 2f
     nop
1:
    lw $a0, 0x0($s0)
    addu $a1, $zero, $zero
2:
    jal ActorShowHeld
     nop
    lbu $v1, 0x5D($s0)
    li $v0, 0xD
    bne $v1, $v0, 3f
     li $v0, 0x5A
    sw $v0, 0x10($sp)
    lw $a0, 0x0($s0)
    li $a1, 0x7FFF
    li $a2, 0x2
    jal GrowingMarkShowAs
     addu $a3, $zero, $zero
3:
    lbu $v0, 0x5D($s0)
    sll $v0, $v0, 1
    lui $a2, %hi(town_act_paths)
    addu $a2, $a2, $v0
    lh $a2, %lo(town_act_paths)($a2)
    lw $v0, 0x3E4($s1)
    addu $a0, $zero, $zero
    blez $a2, 5f
     sw $v0, 0x28($s0)
    lui $a1, %hi(town_path_lengths)
    addiu $a1, $a1, %lo(town_path_lengths)
4:
    lhu $v0, 0x0($a1)
    addiu $a1, $a1, 0x2
    addiu $a0, $a0, 0x1
    lw $v1, 0x28($s0)
    sll $v0, $v0, 2
    addiu $v0, $v0, 0x2
    addu $v1, $v1, $v0
    slt $v0, $a0, $a2
    bne $v0, $zero, 4b
     sw $v1, 0x28($s0)
5:
    lw $v0, 0x28($s0)
    lhu $v0, 0x0($v0)
    jal RandomNextSecond
     sb $v0, 0x39($s0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 6f
     sb $v0, 0x38($s0)
    sb $zero, 0x3A($s0)
    j 7f
     li $a1, 0x1
6:
    lbu $v0, 0x39($s0)
    addiu $a1, $v0, -0x2
    addiu $v0, $v0, -0x1
    sb $v0, 0x3A($s0)
7:
    lbu $v0, 0x3A($s0)
    lw $v1, 0x28($s0)
    sll $v0, $v0, 2
    addu $v0, $v0, $v1
    lh $v0, 0x2($v0)
    lbu $v1, 0x3A($s0)
    lw $a0, 0x28($s0)
    sll $v0, $v0, 16
    sll $v1, $v1, 2
    addu $v1, $v1, $a0
    sw $v0, 0x18($s0)
    lh $a3, 0x4($v1)
    lw $v1, 0x28($s0)
    andi $v0, $a1, 0xFF
    sll $v0, $v0, 2
    sll $a3, $a3, 16
    addu $v0, $v0, $v1
    sw $a3, 0x20($s0)
    lh $a0, 0x2($v0)
    lh $a1, 0x4($v0)
    lw $a2, 0x18($s0)
    sll $a0, $a0, 16
    jal DirectionBetween
     sll $a1, $a1, 16
    sh $v0, 0x2C($s0)
    lhu $a0, 0x2C($s0)
    lbu $v1, 0x5D($s0)
    sh $v0, 0x2E($s0)
    lbu $v0, 0x5D($s0)
    sll $v1, $v1, 2
    sh $a0, 0x34($s0)
    lui $at, %hi(town_act_speeds)
    addu $at, $at, $v1
    lw $v1, %lo(town_act_speeds)($at)
    lw $a0, 0x18($s0)
    sll $v0, $v0, 1
    sw $v1, 0x24($s0)
    lui $at, %hi(town_act_movements)
    addu $at, $at, $v0
    lhu $v0, %lo(town_act_movements)($at)
    sh $v0, 0x50($s0)
    lhu $v1, 0x50($s0)
    sh $zero, 0x5A($s0)
    sb $zero, 0x62($s0)
    sh $v0, 0x52($s0)
    sh $v1, 0x58($s0)
    sw $a0, 0x408($s1)
    lw $v0, 0x20($s0)
    sb $zero, 0x422($s1)
    sw $v0, 0x410($s1)
    lbu $v0, 0x5D($s0)
    sll $v0, $v0, 2
    lui $a0, %hi(town_act_starts)
    addu $a0, $a0, $v0
    jal TaskSetStep
     lw $a0, %lo(town_act_starts)($a0)
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80028AEC TownPersonLeave
# WHAT IT DOES: Takes the person away at the end of the path.
# HOW: Gives the model back and draws a wait of 15 to 46 frames.
# Entry: the task. Exit: nothing.
.section .text.TownPersonLeave, "ax", @progbits
.globl TownPersonLeave
TownPersonLeave:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    li $v1, 0x1
    sb $v1, 0x422($v0)
    sb $v1, 0x42E($v0)
    jal ActorFree
     lw $a0, 0x0($s0)
    jal RandomNextSecond
     sw $v0, 0x0($s0)
    lui $a0, %hi(TownPersonPause)
    addiu $a0, $a0, %lo(TownPersonPause)
    andi $v0, $v0, 0x1F
    addiu $v0, $v0, 0xF
    jal TaskSetStep
     sh $v0, 0x5A($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80028B44 TownPersonPause
# WHAT IT DOES: Waits before the person comes back.
# HOW: Counts down.
# Entry: the task. Exit: nothing.
.section .text.TownPersonPause, "ax", @progbits
.globl TownPersonPause
TownPersonPause:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lhu $v0, 0x5A($a0)
    addiu $v0, $v0, -0x1
    sh $v0, 0x5A($a0)
    sll $v0, $v0, 16
    bne $v0, $zero, 1f
     nop
    sh $zero, 0x5A($a0)
    lui $a0, %hi(TownPersonReturn)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownPersonReturn)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80028B80 TownPersonEnd
# WHAT IT DOES: Gives the person's model back when the task ends.
# HOW: Hands it on.
# Entry: the task. Exit: nothing.
.section .text.TownPersonEnd, "ax", @progbits
.globl TownPersonEnd
TownPersonEnd:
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
