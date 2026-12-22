# The seat that takes a rider up at the end of a lap: it leaves the goal,
# comes in at the top, swings round there and goes away.

.set noreorder
.set noat
.set nomacro

# @routine 80047024 LiftSeatLoad
# WHAT IT DOES: Sets up the lift's seat at the goal.
# HOW: Faces it as the lift stands and moves it by a fixed step from there.
# Entry: the task. Exit: nothing.
.section .text.LiftSeatLoad, "ax", @progbits
.globl LiftSeatLoad
LiftSeatLoad:
    addiu $sp, $sp, -0x38
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    addu $s0, $v0, $zero
    addiu $a0, $s0, 0x30
    jal GroundChainEnd
     addiu $a1, $sp, 0x10
    lbu $a0, 0x5C($s0)
    jal CourseFactsFind
     addiu $s2, $v0, 0x800
    lbu $a0, 0x5C($s0)
    jal CourseThirdRecord
     addu $s3, $v0, $zero
    addiu $v0, $v0, 0x10
    sw $v0, 0x20($s1)
    jal CourseLoadPlainFile
     lbu $a0, 0x5C($s0)
    sw $v0, 0x24($s1)
    jal CourseLoadThirdFile
     lbu $a0, 0x5C($s0)
    sw $v0, 0x28($s1)
    sw $zero, 0x2C($s1)
    lhu $v0, 0x8($s3)
    addu $a0, $s1, $zero
    addu $s2, $s2, $v0
    jal TurnY
     andi $a1, $s2, 0xFFFF
    lw $v0, 0x14($sp)
    lui $a0, %hi(lift_seat_offset)
    addiu $a0, $a0, %lo(lift_seat_offset)
    addu $a1, $s1, $zero
    addiu $a2, $sp, 0x10
    jal PointTurn
     sw $v0, 0x18($s1)
    lw $v0, 0x0($s3)
    lw $v1, 0x10($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x14($s1)
    lw $v1, 0x4($s3)
    lw $a1, 0x18($sp)
    lui $a0, %hi(LiftSeatFree)
    addiu $a0, $a0, %lo(LiftSeatFree)
    li $v0, 0x30
    sw $v0, 0x3C($s1)
    addu $v1, $v1, $a1
    jal TaskSetEnd
     sw $v1, 0x1C($s1)
    lui $a0, %hi(LiftSeatLeave)
    jal TaskRunStep
     addiu $a0, $a0, %lo(LiftSeatLeave)
    lw $ra, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8004711C LiftSeatLeave
# WHAT IT DOES: The seat leaves the goal along the ground.
# HOW: Moves it forward by its turn for as long as it waits.
# Entry: the task. Exit: nothing.
.section .text.LiftSeatLeave, "ax", @progbits
.globl LiftSeatLeave
LiftSeatLeave:
    addiu $sp, $sp, -0x30
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x28($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 3f
     addu $s0, $zero, $zero
    lui $a0, %hi(lift_seat_level_speed)
    addiu $a0, $a0, %lo(lift_seat_level_speed)
    addu $a1, $s1, $zero
    jal PointTurn
     addiu $a2, $sp, 0x10
    lw $v0, 0x14($s1)
    lw $v1, 0x10($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x14($s1)
    lw $v0, 0x1C($s1)
    lw $v1, 0x18($sp)
    lw $a0, 0x3C($s1)
    addu $v0, $v0, $v1
    beq $a0, $zero, 1f
     sw $v0, 0x1C($s1)
    addiu $v0, $a0, -0x1
    j 2f
     sw $v0, 0x3C($s1)
1:
    li $v0, 0xB4
    lui $a0, %hi(LiftSeatRise)
    addiu $a0, $a0, %lo(LiftSeatRise)
    jal TaskSetStep
     sw $v0, 0x3C($s1)
2:
    addu $s0, $zero, $zero
3:
    addu $a0, $s0, $zero
4:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 4b
     addu $a0, $s0, $zero
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 800471D0 LiftSeatRise
# WHAT IT DOES: The seat rises with its rider.
# HOW: Moves it for 180 frames, then has it put to the top.
# Entry: the task. Exit: nothing.
.section .text.LiftSeatRise, "ax", @progbits
.globl LiftSeatRise
LiftSeatRise:
    addiu $sp, $sp, -0x30
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x28($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 3f
     addu $s0, $zero, $zero
    lui $a0, %hi(lift_seat_rise_speed)
    addiu $a0, $a0, %lo(lift_seat_rise_speed)
    addu $a1, $s1, $zero
    jal PointTurn
     addiu $a2, $sp, 0x10
    lw $v0, 0x14($s1)
    lw $v1, 0x10($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x14($s1)
    lw $v0, 0x18($s1)
    lw $v1, 0x14($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x18($s1)
    lw $v0, 0x1C($s1)
    lw $v1, 0x18($sp)
    lw $a0, 0x3C($s1)
    addu $v0, $v0, $v1
    beq $a0, $zero, 1f
     sw $v0, 0x1C($s1)
    addiu $v0, $a0, -0x1
    j 2f
     sw $v0, 0x3C($s1)
1:
    lui $a0, %hi(LiftSeatToTop)
    jal TaskSetStep
     addiu $a0, $a0, %lo(LiftSeatToTop)
2:
    addu $s0, $zero, $zero
3:
    addu $a0, $s0, $zero
4:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 4b
     addu $a0, $s0, $zero
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8004728C LiftSeatToTop
# WHAT IT DOES: Puts the seat to the top of the course, still a way off.
# HOW: Faces it to 0x1000 and moves it back from the lift's end by a fixed step.
# Entry: the task. Exit: nothing.
.section .text.LiftSeatToTop, "ax", @progbits
.globl LiftSeatToTop
LiftSeatToTop:
    addiu $sp, $sp, -0x30
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x28($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    addu $a0, $s1, $zero
    li $a1, 0x1000
    jal TurnY
     addu $s0, $v0, $zero
    lbu $a0, 0x5C($s0)
    jal CourseFactsFind
     nop
    lui $a0, %hi(lift_seat_top_offset)
    addiu $a0, $a0, %lo(lift_seat_top_offset)
    addu $a1, $s1, $zero
    addu $s0, $v0, $zero
    jal PointTurn
     addiu $a2, $sp, 0x10
    lw $v0, 0xC($s0)
    lw $v1, 0x10($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x14($s1)
    lw $v0, 0x10($s0)
    lw $v1, 0x14($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x18($s1)
    lw $v1, 0x14($s0)
    lw $a1, 0x18($sp)
    lui $a0, %hi(LiftSeatComeUp)
    addiu $a0, $a0, %lo(LiftSeatComeUp)
    li $v0, 0x32
    sw $v0, 0x3C($s1)
    addu $v1, $v1, $a1
    jal TaskRunStep
     sw $v1, 0x1C($s1)
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80047330 LiftSeatComeUp
# WHAT IT DOES: The seat comes up to the top.
# HOW: Moves it for 50 frames.
# Entry: the task. Exit: nothing.
.section .text.LiftSeatComeUp, "ax", @progbits
.globl LiftSeatComeUp
LiftSeatComeUp:
    addiu $sp, $sp, -0x30
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x28($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 3f
     addu $s0, $zero, $zero
    lui $a0, %hi(lift_seat_rise_speed)
    addiu $a0, $a0, %lo(lift_seat_rise_speed)
    addu $a1, $s1, $zero
    jal PointTurn
     addiu $a2, $sp, 0x10
    lw $v0, 0x14($s1)
    lw $v1, 0x10($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x14($s1)
    lw $v0, 0x18($s1)
    lw $v1, 0x14($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x18($s1)
    lw $v0, 0x1C($s1)
    lw $v1, 0x18($sp)
    lw $a0, 0x3C($s1)
    addu $v0, $v0, $v1
    beq $a0, $zero, 1f
     sw $v0, 0x1C($s1)
    addiu $v0, $a0, -0x1
    j 2f
     sw $v0, 0x3C($s1)
1:
    li $v0, 0x2C
    lui $a0, %hi(LiftSeatPassTop)
    addiu $a0, $a0, %lo(LiftSeatPassTop)
    jal TaskSetStep
     sw $v0, 0x3C($s1)
2:
    addu $s0, $zero, $zero
3:
    addu $a0, $s0, $zero
4:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 4b
     addu $a0, $s0, $zero
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 800473F4 LiftSeatPassTop
# WHAT IT DOES: The seat goes level past the place where the rider gets off.
# HOW: Moves it for 44 frames.
# Entry: the task. Exit: nothing.
.section .text.LiftSeatPassTop, "ax", @progbits
.globl LiftSeatPassTop
LiftSeatPassTop:
    addiu $sp, $sp, -0x30
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x28($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 3f
     addu $s0, $zero, $zero
    lui $a0, %hi(lift_seat_level_speed)
    addiu $a0, $a0, %lo(lift_seat_level_speed)
    addu $a1, $s1, $zero
    jal PointTurn
     addiu $a2, $sp, 0x10
    lw $v0, 0x14($s1)
    lw $v1, 0x10($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x14($s1)
    lw $v0, 0x18($s1)
    lw $v1, 0x14($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x18($s1)
    lw $v0, 0x1C($s1)
    lw $v1, 0x18($sp)
    lw $a0, 0x3C($s1)
    addu $v0, $v0, $v1
    beq $a0, $zero, 1f
     sw $v0, 0x1C($s1)
    addiu $v0, $a0, -0x1
    j 2f
     sw $v0, 0x3C($s1)
1:
    lui $a0, %hi(LiftSeatSwing)
    addiu $a0, $a0, %lo(LiftSeatSwing)
    jal TaskSetStep
     sw $zero, 0x40($s1)
2:
    addu $s0, $zero, $zero
3:
    addu $a0, $s0, $zero
4:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 4b
     addu $a0, $s0, $zero
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 800474B4 LiftSeatSwing
# WHAT IT DOES: The seat swings round at the top.
# HOW: Turns it by 0x80 a frame until it has gone half way round and one step more.
# Entry: the task. Exit: nothing.
.section .text.LiftSeatSwing, "ax", @progbits
.globl LiftSeatSwing
LiftSeatSwing:
    addiu $sp, $sp, -0x30
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x28($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 1f
     addu $s0, $zero, $zero
    lw $v0, 0x40($s1)
    addu $a0, $s1, $zero
    addiu $a1, $v0, 0x1080
    andi $a1, $a1, 0xFFFF
    addiu $v0, $v0, 0x80
    jal TurnY
     sw $v0, 0x40($s1)
    lui $a0, %hi(lift_seat_swing_speed)
    addiu $a0, $a0, %lo(lift_seat_swing_speed)
    addu $a1, $s1, $zero
    jal PointTurn
     addiu $a2, $sp, 0x10
    lw $v0, 0x14($s1)
    lw $v1, 0x10($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x14($s1)
    lw $v0, 0x18($s1)
    lw $v1, 0x14($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x18($s1)
    lw $v0, 0x1C($s1)
    lw $v1, 0x18($sp)
    lw $a0, 0x40($s1)
    addu $v0, $v0, $v1
    sw $v0, 0x1C($s1)
    li $v0, 0x1080
    bne $a0, $v0, 1f
     addu $s0, $zero, $zero
    li $v0, 0x2C
    lui $a0, %hi(LiftSeatGoBack)
    addiu $a0, $a0, %lo(LiftSeatGoBack)
    jal TaskSetStep
     sw $v0, 0x3C($s1)
    addu $s0, $zero, $zero
1:
    addu $a0, $s0, $zero
2:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 2b
     addu $a0, $s0, $zero
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80047590 LiftSeatGoBack
# WHAT IT DOES: The empty seat goes back level.
# HOW: Faces it to 0 and moves it for 44 frames.
# Entry: the task. Exit: nothing.
.section .text.LiftSeatGoBack, "ax", @progbits
.globl LiftSeatGoBack
LiftSeatGoBack:
    addiu $sp, $sp, -0x30
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x28($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 3f
     addu $s0, $zero, $zero
    addu $a0, $s1, $zero
    jal TurnY
     addu $a1, $zero, $zero
    lui $a0, %hi(lift_seat_level_speed)
    addiu $a0, $a0, %lo(lift_seat_level_speed)
    addu $a1, $s1, $zero
    jal PointTurn
     addiu $a2, $sp, 0x10
    lw $v0, 0x14($s1)
    lw $v1, 0x10($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x14($s1)
    lw $v0, 0x18($s1)
    lw $v1, 0x14($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x18($s1)
    lw $v0, 0x1C($s1)
    lw $v1, 0x18($sp)
    lw $a0, 0x3C($s1)
    addu $v0, $v0, $v1
    beq $a0, $zero, 1f
     sw $v0, 0x1C($s1)
    addiu $v0, $a0, -0x1
    j 2f
     sw $v0, 0x3C($s1)
1:
    li $v0, 0x32
    lui $a0, %hi(LiftSeatSink)
    addiu $a0, $a0, %lo(LiftSeatSink)
    jal TaskSetStep
     sw $v0, 0x3C($s1)
2:
    addu $s0, $zero, $zero
3:
    addu $a0, $s0, $zero
4:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 4b
     addu $a0, $s0, $zero
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80047660 LiftSeatSink
# WHAT IT DOES: The empty seat sinks out of sight.
# HOW: Moves it for 50 frames and ends.
# Entry: the task. Exit: nothing.
.section .text.LiftSeatSink, "ax", @progbits
.globl LiftSeatSink
LiftSeatSink:
    addiu $sp, $sp, -0x30
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x28($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 3f
     addu $s0, $zero, $zero
    lui $a0, %hi(lift_seat_sink_speed)
    addiu $a0, $a0, %lo(lift_seat_sink_speed)
    addu $a1, $s1, $zero
    jal PointTurn
     addiu $a2, $sp, 0x10
    lw $v0, 0x14($s1)
    lw $v1, 0x10($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x14($s1)
    lw $v0, 0x18($s1)
    lw $v1, 0x14($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x18($s1)
    lw $v0, 0x1C($s1)
    lw $v1, 0x18($sp)
    lw $a0, 0x3C($s1)
    addu $v0, $v0, $v1
    beq $a0, $zero, 1f
     sw $v0, 0x1C($s1)
    addiu $v0, $a0, -0x1
    j 2f
     sw $v0, 0x3C($s1)
1:
    jal TaskEnd
     nop
2:
    addu $s0, $zero, $zero
3:
    addu $a0, $s0, $zero
4:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 4b
     addu $a0, $s0, $zero
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80047718 LiftSeatFree
# WHAT IT DOES: Gives back the seat's model.
# HOW: Frees its two files.
# Entry: the task. Exit: nothing.
.section .text.LiftSeatFree, "ax", @progbits
.globl LiftSeatFree
LiftSeatFree:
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
