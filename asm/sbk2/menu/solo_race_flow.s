# What a player alone goes through before a race: the course, then the rider.

.set noreorder
.set noat
.set nomacro

# @routine 80021BD0 SoloFlowCourse
# WHAT IT DOES: Lets the player choose a course.
# HOW: Starts that scene and waits for it.
# Entry: nothing. Exit: nothing.
.section .text.SoloFlowCourse, "ax", @progbits
.globl SoloFlowCourse
SoloFlowCourse:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(CourseSelectOpenList)
    addiu $a0, $a0, %lo(CourseSelectOpenList)
    jal SceneStartChild
     li $a1, 0x64
    lui $a0, %hi(SoloFlowCourseDone)
    jal SceneSetStep
     addiu $a0, $a0, %lo(SoloFlowCourseDone)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80021C00 SoloFlowCourseDone
# WHAT IT DOES: Goes on or back after the choice of a course.
# HOW: By what the scene told.
# Entry: nothing. Exit: nothing.
.section .text.SoloFlowCourseDone, "ax", @progbits
.globl SoloFlowCourseDone
SoloFlowCourseDone:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    li $v0, 0xFF
    bne $v1, $v0, 1f
     li $v0, 0x1
    lui $a0, %hi(SoloFlowReturnBack)
    jal SceneEnd
     addiu $a0, $a0, %lo(SoloFlowReturnBack)
    j 2f
     nop
1:
    bne $v1, $v0, 2f
     nop
    lui $a0, %hi(SoloFlowRider)
    jal SceneSetStep
     addiu $a0, $a0, %lo(SoloFlowRider)
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80021C58 SoloFlowRider
# WHAT IT DOES: Lets the player choose a rider and a board.
# HOW: Starts that scene and waits for it.
# Entry: nothing. Exit: nothing.
.section .text.SoloFlowRider, "ax", @progbits
.globl SoloFlowRider
SoloFlowRider:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SongPlay
     li $a0, 0x2
    lui $a0, %hi(RiderSelectInit)
    addiu $a0, $a0, %lo(RiderSelectInit)
    jal SceneStartChild
     li $a1, 0x64
    lui $a0, %hi(SoloFlowRiderDone)
    jal SceneSetStep
     addiu $a0, $a0, %lo(SoloFlowRiderDone)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80021C90 SoloFlowRiderDone
# WHAT IT DOES: Goes on or back after the choice of a rider.
# HOW: Back leads to the choice of a course again.
# Entry: nothing. Exit: nothing.
.section .text.SoloFlowRiderDone, "ax", @progbits
.globl SoloFlowRiderDone
SoloFlowRiderDone:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    beq $v1, $zero, 2f
     li $v0, 0xFF
    bne $v1, $v0, 1f
     nop
    lui $a0, %hi(SoloFlowCourse)
    jal SceneSetStep
     addiu $a0, $a0, %lo(SoloFlowCourse)
    j 2f
     nop
1:
    lui $a0, %hi(SoloFlowReturnOn)
    jal SceneEnd
     addiu $a0, $a0, %lo(SoloFlowReturnOn)
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80021CE4 SoloFlowReturnOn
# WHAT IT DOES: Tells the scene before that the race may start.
# HOW: Its result is 1.
# Entry: nothing. Exit: nothing.
.section .text.SoloFlowReturnOn, "ax", @progbits
.globl SoloFlowReturnOn
SoloFlowReturnOn:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneSetResult
     li $a0, 0x1
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80021D00 SoloFlowReturnBack
# WHAT IT DOES: Tells the scene before that the player went back.
# HOW: Its result is 0xFF.
# Entry: nothing. Exit: nothing.
.section .text.SoloFlowReturnBack, "ax", @progbits
.globl SoloFlowReturnBack
SoloFlowReturnBack:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneSetResult
     li $a0, 0xFF
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
