# The flying lift of the second course: a body with two beating wings that
# takes a rider up at the end of a lap and sets him down at the start.

.set noreorder
.set noat
.set nomacro

# @routine 800447D4 LiftFlyerCarryLevel
# WHAT IT DOES: The flying lift comes in level and carries its rider along.
# HOW: Moves it forward by its turn, hands its place and pitch to the rider; after the wait it climbs for 180 frames.
# Entry: the task. Exit: nothing.
.section .text.LiftFlyerCarryLevel, "ax", @progbits
.globl LiftFlyerCarryLevel
LiftFlyerCarryLevel:
    addiu $sp, $sp, -0x30
    sw $s0, 0x28($sp)
    sw $ra, 0x2C($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 2f
     addu $a1, $s0, $zero
    lui $a0, %hi(lift_flyer_speed)
    addiu $a0, $a0, %lo(lift_flyer_speed)
    jal PointTurn
     addiu $a2, $sp, 0x10
    lw $v0, 0x14($s0)
    lw $v1, 0x10($sp)
    lw $a0, 0xB4($s0)
    addiu $a1, $s0, 0x14
    addu $v0, $v0, $v1
    sw $v0, 0x14($s0)
    lw $v0, 0x1C($s0)
    lw $v1, 0x18($sp)
    li $a2, 0xC
    addiu $a0, $a0, 0xB44
    addu $v0, $v0, $v1
    jal memcpy
     sw $v0, 0x1C($s0)
    lw $v1, 0xB4($s0)
    lhu $v0, 0xC6($s0)
    sh $v0, 0xB74($v1)
    lh $v0, 0xC4($s0)
    beq $v0, $zero, 1f
     addu $v1, $v0, $zero
    addiu $v0, $v1, -0x1
    j 2f
     sh $v0, 0xC4($s0)
1:
    li $v0, 0xB4
    lui $a0, %hi(LiftFlyerClimb)
    addiu $a0, $a0, %lo(LiftFlyerClimb)
    jal TaskSetStep
     sh $v0, 0xC4($s0)
2:
    jal FlappingWingsDraw
     addu $a0, $s0, $zero
    lw $ra, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80044888 LiftFlyerClimb
# WHAT IT DOES: The flying lift climbs away.
# HOW: Pitches up by 0x10 a frame as far as 0x400; 18 frames before the end it sets bit 8 of the rider's lift flags.
# Entry: the task. Exit: the rider's place, pitch and flags.
.section .text.LiftFlyerClimb, "ax", @progbits
.globl LiftFlyerClimb
LiftFlyerClimb:
    addiu $sp, $sp, -0x38
    sw $s0, 0x30($sp)
    sw $ra, 0x34($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 3f
     li $v0, -0x400
    lh $v1, 0xC6($s0)
    beq $v1, $v0, 1f
     addu $a0, $v1, $zero
    addiu $v0, $a0, -0x10
    sh $v0, 0xC6($s0)
1:
    lhu $a1, 0xC6($s0)
    lhu $a2, 0xC8($s0)
    jal TurnXY
     addu $a0, $s0, $zero
    lui $a0, %hi(lift_flyer_speed)
    addiu $a0, $a0, %lo(lift_flyer_speed)
    addu $a1, $s0, $zero
    jal PointTurn
     addiu $a2, $sp, 0x10
    lw $v0, 0x14($s0)
    lw $v1, 0x10($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x14($s0)
    lw $v0, 0x18($s0)
    lw $v1, 0x14($sp)
    lw $a0, 0xB4($s0)
    addiu $a1, $s0, 0x14
    addu $v0, $v0, $v1
    sw $v0, 0x18($s0)
    lw $v0, 0x1C($s0)
    lw $v1, 0x18($sp)
    li $a2, 0xC
    addiu $a0, $a0, 0xB44
    addu $v0, $v0, $v1
    jal memcpy
     sw $v0, 0x1C($s0)
    lw $v1, 0xB4($s0)
    lhu $v0, 0xC6($s0)
    sh $v0, 0xB74($v1)
    lh $v0, 0xC4($s0)
    beq $v0, $zero, 2f
     addu $v1, $v0, $zero
    addiu $v0, $v1, -0x1
    sh $v0, 0xC4($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    li $v1, 0x12
    bne $v0, $v1, 3f
     nop
    lw $v1, 0xB4($s0)
    lbu $v0, 0xBCE($v1)
    ori $v0, $v0, 0x8
    j 3f
     sb $v0, 0xBCE($v1)
2:
    lui $a0, %hi(LiftFlyerToTop)
    jal TaskSetStep
     addiu $a0, $a0, %lo(LiftFlyerToTop)
3:
    jal FlappingWingsDraw
     addu $a0, $s0, $zero
    lw $ra, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80044990 LiftFlyerToTop
# WHAT IT DOES: Moves the flying lift to the top of the course, ready to come in there.
# HOW: Adds up the way it will fly while its speed falls to 0, and starts that far back, so that it stops at the right place.
# Entry: the task. Exit: bit 2 of the rider's lift flags.
.section .text.LiftFlyerToTop, "ax", @progbits
.globl LiftFlyerToTop
LiftFlyerToTop:
    addiu $sp, $sp, -0x40
    sw $s1, 0x34($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x38($sp)
    jal SceneMemory
     sw $s0, 0x30($sp)
    lbu $a0, 0x5C($v0)
    jal CourseFactsFind
     nop
    lw $a1, 0xB4($s1)
    lbu $v1, 0xBCE($a1)
    addu $a0, $s1, $zero
    li $a2, 0x1000
    ori $v1, $v1, 0x2
    sb $v1, 0xBCE($a1)
    li $v1, -0x300
    sh $v1, 0xC6($s1)
    lhu $a1, 0xC6($s1)
    addu $s0, $v0, $zero
    li $v1, 0x5A
    sh $v1, 0xC4($s1)
    li $v1, 0x1000
    jal TurnXY
     sh $v1, 0xC8($s1)
    lw $v0, 0xC($s0)
    lui $v1, 0xFFD0                      # 0xFFD00000
    addu $v0, $v0, $v1
    sw $v0, 0x14($s1)
    lw $v0, 0x10($s0)
    sw $v0, 0x18($s1)
    lw $v1, 0x14($s0)
    addu $a0, $zero, $zero
    lui $v0, 0x20                        # 0x00200000
    sw $zero, 0xC0($s1)
    sw $zero, 0xBC($s1)
    sw $zero, 0xB8($s1)
    addu $v1, $v1, $v0
    sw $v1, 0x1C($s1)
    sw $zero, 0x20($sp)
    sw $zero, 0x24($sp)
    sw $zero, 0x28($sp)
1:
    lw $v0, 0xC0($s1)
    addiu $v0, $v0, 0x2000
    sw $v0, 0xC0($s1)
    lw $v1, 0x28($sp)
    addiu $a0, $a0, 0x1
    addu $v1, $v1, $v0
    slti $v0, $a0, 0x5A
    bne $v0, $zero, 1b
     sw $v1, 0x28($sp)
    addiu $a0, $sp, 0x20
    addu $a1, $s1, $zero
    jal PointTurn
     addiu $a2, $sp, 0x10
    lw $v0, 0x14($s1)
    lw $v1, 0x10($sp)
    subu $v0, $v0, $v1
    sw $v0, 0x14($s1)
    lw $v0, 0x18($s1)
    lw $v1, 0x14($sp)
    subu $v0, $v0, $v1
    sw $v0, 0x18($s1)
    lw $v0, 0x1C($s1)
    lw $v1, 0x18($sp)
    lui $a0, %hi(LiftFlyerArrive)
    addiu $a0, $a0, %lo(LiftFlyerArrive)
    subu $v0, $v0, $v1
    jal TaskRunStep
     sw $v0, 0x1C($s1)
    lw $ra, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80044AB8 LiftFlyerArrive
# WHAT IT DOES: The flying lift comes in at the top of the course.
# HOW: Its speed falls by 0x2000 a frame; when it is slow it levels out. At rest it sets bit 4 of the rider's lift flags.
# Entry: the task. Exit: the rider's place, pitch and flags.
.section .text.LiftFlyerArrive, "ax", @progbits
.globl LiftFlyerArrive
LiftFlyerArrive:
    addiu $sp, $sp, -0x30
    sw $s0, 0x28($sp)
    sw $ra, 0x2C($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 4f
     lui $v0, 0x2                         # 0x00020000
    lw $v1, 0xC0($s0)
    slt $v0, $v0, $v1
    bne $v0, $zero, 2f
     addiu $a0, $s0, 0xB8
    lh $v0, 0xC6($s0)
    beq $v0, $zero, 1f
     addu $v1, $v0, $zero
    addiu $v0, $v1, 0x40
    sh $v0, 0xC6($s0)
1:
    lhu $a1, 0xC6($s0)
    lhu $a2, 0xC8($s0)
    jal TurnXY
     addu $a0, $s0, $zero
    addiu $a0, $s0, 0xB8
2:
    addu $a1, $s0, $zero
    jal PointTurn
     addiu $a2, $sp, 0x10
    lw $v0, 0x14($s0)
    lw $v1, 0x10($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x14($s0)
    lw $v0, 0x18($s0)
    lw $v1, 0x14($sp)
    lw $a0, 0xB4($s0)
    addiu $a1, $s0, 0x14
    addu $v0, $v0, $v1
    sw $v0, 0x18($s0)
    lw $v0, 0x1C($s0)
    lw $v1, 0x18($sp)
    li $a2, 0xC
    addiu $a0, $a0, 0xB44
    addu $v0, $v0, $v1
    jal memcpy
     sw $v0, 0x1C($s0)
    lw $v1, 0xB4($s0)
    lhu $v0, 0xC6($s0)
    sh $v0, 0xB74($v1)
    lw $v0, 0xC0($s0)
    beq $v0, $zero, 3f
     addiu $v0, $v0, -0x2000
    j 4f
     sw $v0, 0xC0($s0)
3:
    lw $v1, 0xB4($s0)
    li $v0, 0x4
    sh $v0, 0xC4($s0)
    lbu $v0, 0xBCE($v1)
    lui $a0, %hi(LiftFlyerHover)
    addiu $a0, $a0, %lo(LiftFlyerHover)
    ori $v0, $v0, 0x4
    jal TaskSetStep
     sb $v0, 0xBCE($v1)
4:
    jal FlappingWingsDraw
     addu $a0, $s0, $zero
    lw $ra, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80044BBC LiftFlyerHover
# WHAT IT DOES: The flying lift hangs still for a moment while the rider lets go.
# HOW: Goes on giving him its place until the wait is over.
# Entry: the task. Exit: nothing.
.section .text.LiftFlyerHover, "ax", @progbits
.globl LiftFlyerHover
LiftFlyerHover:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    sw $ra, 0x24($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 2f
     nop
    lhu $v0, 0xC4($s0)
    addiu $v0, $v0, -0x1
    sh $v0, 0xC4($s0)
    sll $v0, $v0, 16
    bne $v0, $zero, 1f
     nop
    lui $a0, %hi(LiftFlyerDrop)
    jal TaskSetStep
     addiu $a0, $a0, %lo(LiftFlyerDrop)
1:
    lw $a0, 0xB4($s0)
    addiu $a1, $s0, 0x14
    li $a2, 0xC
    jal memcpy
     addiu $a0, $a0, 0xB44
    lw $v1, 0xB4($s0)
    lhu $v0, 0xC6($s0)
    sh $v0, 0xB74($v1)
2:
    jal FlappingWingsDraw
     addu $a0, $s0, $zero
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80044C38 LiftFlyerDrop
# WHAT IT DOES: The flying lift, empty now, drops out of sight.
# HOW: Falls faster and faster and ends when its speed is past -0x100000.
# Entry: the task. Exit: nothing.
.section .text.LiftFlyerDrop, "ax", @progbits
.globl LiftFlyerDrop
LiftFlyerDrop:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    sw $ra, 0x24($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 2f
     li $v1, -0x8000
    lw $v0, 0xBC($s0)
    addu $v0, $v0, $v1
    lui $v1, 0xFFF0                      # 0xFFF00000
    sw $v0, 0xBC($s0)
    slt $v0, $v0, $v1
    beq $v0, $zero, 1f
     nop
    jal TaskEnd
     nop
1:
    lw $v0, 0x18($s0)
    lw $v1, 0xBC($s0)
    addu $v0, $v0, $v1
    sw $v0, 0x18($s0)
2:
    jal FlappingWingsDraw
     addu $a0, $s0, $zero
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80044CA4 LiftFlyerFree
# WHAT IT DOES: Gives back what the flying lift had loaded.
# HOW: Frees the two files its pieces share.
# Entry: the task. Exit: nothing.
.section .text.LiftFlyerFree, "ax", @progbits
.globl LiftFlyerFree
LiftFlyerFree:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x24($s0)
    lw $a0, 0x28($s0)
    jal BlockFree
     sw $v0, 0x24($s0)
    sw $v0, 0x28($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80044CDC LiftFlyerMake
# WHAT IT DOES: Sends the flying lift for a rider.
# HOW: Makes its task.
# Entry: the rider. Exit: the task's work, or NULL when there is no room.
.section .text.LiftFlyerMake, "ax", @progbits
.globl LiftFlyerMake
LiftFlyerMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(FlappingWingsInit)
    addiu $a0, $a0, %lo(FlappingWingsInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0x32
    bnel $v0, $zero, 1f
     sw $s0, 0xB4($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
