# The model that stands beside the choice of a course: a figure of its own, or the
# rider who tells about a special course.

.set noreorder
.set noat
.set nomacro

# @routine 80021270 CourseRiderInit
# WHAT IT DOES: Makes the model beside the choice of a course.
# HOW: A special course brings its own, turned the other way and to the right; the list has always the same one.
# Entry: the task's work. Exit: nothing.
.section .text.CourseRiderInit, "ax", @progbits
.globl CourseRiderInit
CourseRiderInit:
    addiu $sp, $sp, -0x30
    sw $s1, 0x1C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    addu $s2, $v0, $zero
    lbu $v0, 0xB45($s2)
    beq $v0, $zero, 1f
     li $s3, 0x3A
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x7($v0)
    sll $v0, $v0, 1
    lui $v1, %hi(course_rider_rest_motions)
    addu $v1, $v1, $v0
    lhu $v1, %lo(course_rider_rest_motions)($v1)
    lui $s3, %hi(course_rider_models)
    addu $s3, $s3, $v0
    lhu $s3, %lo(course_rider_models)($s3)
    lui $s0, %hi(course_rider_clothes)
    addu $s0, $s0, $v0
    lhu $s0, %lo(course_rider_clothes)($s0)
    j 2f
     sh $v1, 0x24($s1)
1:
    li $v0, 0xD
    sh $v0, 0x24($s1)
2:
    lbu $v0, 0xB45($s2)
    bne $v0, $zero, 3f
     addu $a0, $s3, $zero
    jal ActorMakePlain
     addu $a1, $s2, $zero
    j 4f
     sw $v0, 0x0($s1)
3:
    addu $a1, $s2, $zero
    sll $a2, $s0, 24
    sra $a2, $a2, 24
    li $v0, -0x1
    li $a3, -0x1
    sw $v0, 0x10($sp)
    jal ActorMake
     sw $v0, 0x14($sp)
    sw $v0, 0x0($s1)
4:
    addiu $s0, $s1, 0x4
    addu $a0, $s0, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    lbu $v1, 0xB45($s2)
    xori $v0, $s3, 0x3A
    sltu $v0, $zero, $v0
    sltu $v1, $zero, $v1
    and $v1, $v1, $v0
    beq $v1, $zero, 5f
     addu $a0, $s0, $zero
    jal TurnY
     li $a1, 0x1E00
    j 6f
     lui $v0, 0x28                        # 0x00280000
5:
    jal TurnY
     li $a1, 0x200
    lbu $v0, 0xB45($s2)
    bne $v0, $zero, 6f
     lui $v0, 0xFFD0                      # 0xFFD00000
    lui $v0, 0xFFD8                      # 0xFFD80000
6:
    sw $v0, 0x18($s1)
    lui $a0, %hi(CourseRiderEnd)
    addiu $a0, $a0, %lo(CourseRiderEnd)
    lui $v0, 0xFFD6                      # 0xFFD60000
    sw $v0, 0x1C($s1)
    lui $v0, 0x10                        # 0x00100000
    jal TaskSetEnd
     sw $v0, 0x20($s1)
    lui $a0, %hi(CourseRiderStart)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CourseRiderStart)
    lw $ra, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 800213C8 CourseRiderStart
# WHAT IT DOES: Stands the model in its place with its first motion.
# HOW: On the first special course its size is set to the usual one as well.
# Entry: the task's work. Exit: nothing.
.section .text.CourseRiderStart, "ax", @progbits
.globl CourseRiderStart
CourseRiderStart:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v0, 0xB45($v0)
    beq $v0, $zero, 1f
     nop
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x7($v0)
    li $v0, 0xC
    bne $v1, $v0, 1f
     addiu $a0, $s0, 0x4
    li $a1, 0x1000
    li $a2, 0x1000
    jal TurnScale
     li $a3, 0x1000
1:
    lw $a0, 0x0($s0)
    jal ActorSetPlace
     addiu $a1, $s0, 0x4
    lw $a0, 0x0($s0)
    jal ActorPlay
     lh $a1, 0x24($s0)
    jal ActorDraw
     lw $a0, 0x0($s0)
    lui $a0, %hi(CourseRiderUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CourseRiderUpdate)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8002144C CourseRiderUpdate
# WHAT IT DOES: Moves and draws the model.
# HOW: When a motion ends the next may follow it: beside the list once, on the page as the course has it. The scene may ask for a motion through pose.
# Entry: the task's work. Exit: nothing.
.section .text.CourseRiderUpdate, "ax", @progbits
.globl CourseRiderUpdate
CourseRiderUpdate:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lw $a0, 0x0($s0)
    addiu $a1, $s0, 0x4
    jal ActorSetPlace
     addu $s1, $v0, $zero
    lw $a0, 0x0($s0)
    jal ActorStep
     nop
    addu $a0, $s1, $zero
    jal ViewClearDepth
     addu $s2, $v0, $zero
    lw $a0, 0x0($s0)
    jal ActorDraw
     nop
    lbu $v0, 0xB45($s1)
    beq $v0, $zero, 2f
     nop
    lbu $a0, 0xB47($s1)
    beq $a0, $zero, 1f
     nop
    jal CourseRiderSetPose
     addu $a1, $s0, $zero
    j 3f
     nop
1:
    beq $s2, $zero, 3f
     li $v0, 0x8
    lbu $v1, 0xB2F($s1)
    bne $v1, $v0, 3f
     nop
    jal CourseRiderNextMotion
     addu $a0, $s0, $zero
    j 3f
     nop
2:
    beq $s2, $zero, 3f
     li $v0, 0xD
    lhu $a1, 0x24($s0)
    andi $v1, $a1, 0xFFFF
    bne $v1, $v0, 3f
     addiu $v0, $a1, 0x1
    lw $a0, 0x0($s0)
    sll $a1, $v0, 16
    sra $a1, $a1, 16
    jal ActorPlay
     sh $v0, 0x24($s0)
3:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8002152C CourseRiderEnd
# WHAT IT DOES: Ends the model.
# HOW: Nothing else to clear up.
# Entry: the task's work. Exit: nothing.
.section .text.CourseRiderEnd, "ax", @progbits
.globl CourseRiderEnd
CourseRiderEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal ActorFree
     lw $a0, 0x0($a0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80021548 CourseRiderSetPose
# WHAT IT DOES: Gives the model the motion the scene asks for.
# HOW: At rest or on the page, by course; the wish is struck off.
# Entry: the pose, the task's work. Exit: nothing.
.section .text.CourseRiderSetPose, "ax", @progbits
.globl CourseRiderSetPose
CourseRiderSetPose:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    sw $s0, 0x10($sp)
    sw $ra, 0x18($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    andi $s0, $s0, 0xFF
    sb $zero, 0xB47($v0)
    li $v0, 0x2
    bne $s0, $v0, 1f
     nop
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x7($v0)
    sll $v0, $v0, 1
    lui $at, %hi(course_rider_rest_motions)
    addu $at, $at, $v0
    lhu $v0, %lo(course_rider_rest_motions)($at)
    j 2f
     sh $v0, 0x24($s1)
1:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x7($v0)
    sll $v0, $v0, 1
    lui $at, %hi(course_rider_page_motions)
    addu $at, $at, $v0
    lhu $v0, %lo(course_rider_page_motions)($at)
    sh $v0, 0x24($s1)
2:
    lw $a0, 0x0($s1)
    jal ActorPlay
     lh $a1, 0x24($s1)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800215DC CourseRiderNextMotion
# WHAT IT DOES: Lets the second motion on the page follow the first.
# HOW: Only two of the special courses have one.
# Entry: the task's work. Exit: nothing.
.section .text.CourseRiderNextMotion, "ax", @progbits
.globl CourseRiderNextMotion
CourseRiderNextMotion:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x7($v0)
    li $v0, 0xD
    bne $v1, $v0, 1f
     li $v0, 0xE
    lhu $v0, 0x24($s0)
    bne $v0, $v1, 3f
     addiu $v0, $v0, 0x1
    lw $a0, 0x0($s0)
    sll $a1, $v0, 16
    j 2f
     sra $a1, $a1, 16
1:
    bne $v1, $v0, 3f
     li $v0, 0x1
    lhu $v1, 0x24($s0)
    bne $v1, $v0, 3f
     li $a1, 0x2
    lw $a0, 0x0($s0)
    li $v0, 0x2
2:
    jal ActorPlay
     sh $v0, 0x24($s0)
3:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
