# The flight over the course under the cursor: the view follows the course from one
# piece of its ground to the next, down for a while and then back up.

.set noreorder
.set noat
.set nomacro

# @routine 8001F6A0 CourseFlightInit
# WHAT IT DOES: Starts the flight over the course under the cursor.
# HOW: Sets where it begins and how high it goes, makes the model that is flown and asks for the course's ground.
# Entry: the task's work. Exit: nothing.
.section .text.CourseFlightInit, "ax", @progbits
.globl CourseFlightInit
CourseFlightInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addu $s1, $v0, $zero
    lb $v0, 0xB2C($s1)
    addu $v0, $s1, $v0
    lbu $v0, 0xB33($v0)
    lui $at, %hi(course_flight_starts)
    addu $at, $at, $v0
    lbu $v0, %lo(course_flight_starts)($at)
    li $a0, 0x6
    addiu $a1, $s1, 0x3B0
    sw $zero, 0x8($s0)
    sw $zero, 0x4($s0)
    sw $zero, 0x0($s0)
    sh $zero, 0x56($s0)
    jal ActorMakePlain
     sh $v0, 0x52($s0)
    sw $v0, 0x2C($s0)
    lb $v0, 0xB2C($s1)
    addu $v0, $s1, $v0
    lbu $v0, 0xB33($v0)
    lui $v1, %hi(course_flight_starts)
    addu $v1, $v1, $v0
    lbu $v1, %lo(course_flight_starts)($v1)
    lui $v0, 0x2                         # 0x0002E000
    ori $v0, $v0, 0xE000
    sw $v0, 0x5C($s0)
    lui $v0, 0x80                        # 0x00800000
    sw $v0, 0x60($s0)
    lui $v0, 0xA0                        # 0x00A00000
    sw $zero, 0x14($s0)
    sw $zero, 0x10($s0)
    sw $zero, 0xC($s0)
    sh $zero, 0x54($s0)
    sh $zero, 0x74($s0)
    sw $v0, 0x64($s0)
    sw $v0, 0x68($s0)
    sh $v1, 0x50($s0)
    lb $v0, 0xB2C($s1)
    addu $v0, $s1, $v0
    lbu $v1, 0xB33($v0)
    li $v0, 0x9
    bne $v1, $v0, 1f
     li $v0, 0x5
    lw $v0, 0x64($s0)
    lui $v1, 0xFFB0                      # 0xFFB00000
    addu $v0, $v0, $v1
    j 2f
     sw $v0, 0x64($s0)
1:
    bnel $v1, $v0, 3f
     sh $zero, 0x72($s0)
    li $v0, 0x1E0
    sh $v0, 0x74($s0)
2:
    sh $zero, 0x72($s0)
3:
    lb $v0, 0xB2C($s1)
    addu $v0, $s1, $v0
    jal CourseLoadFirstFile
     lbu $a0, 0xB33($v0)
    lui $a0, %hi(CourseFlightEnd)
    addiu $a0, $a0, %lo(CourseFlightEnd)
    jal TaskSetEnd
     sw $v0, 0x18($s0)
    lui $a0, %hi(CourseFlightPlace)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CourseFlightPlace)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8001F7C8 CourseFlightPlace
# WHAT IT DOES: Puts the view over the start of the course.
# HOW: Finds the parts of the ground, stands over the end of the first piece facing along it, and looks at a point further on.
# Entry: the task's work. Exit: nothing.
.section .text.CourseFlightPlace, "ax", @progbits
.globl CourseFlightPlace
CourseFlightPlace:
    addiu $sp, $sp, -0xA8
    sw $s2, 0x98($sp)
    addu $s2, $a0, $zero
    sw $ra, 0xA0($sp)
    sw $s3, 0x9C($sp)
    sw $s1, 0x94($sp)
    jal SceneMemory
     sw $s0, 0x90($sp)
    addiu $s0, $s2, 0x18
    addu $a0, $s0, $zero
    jal GroundInit
     addu $s3, $v0, $zero
    addu $a0, $s0, $zero
    lhu $a1, 0x52($s2)
    addiu $a2, $sp, 0x70
    addiu $s1, $sp, 0x80
    jal GroundCellEnds
     addu $a3, $s1, $zero
    addiu $a0, $s2, 0x30
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    addu $a0, $s2, $zero
    addu $a1, $s1, $zero
    jal memcpy
     li $a2, 0xC
    lhu $a1, 0x52($s2)
    addu $a0, $s0, $zero
    jal GroundFloorHeight
     addu $a2, $s2, $zero
    addu $a0, $v0, $zero
    sw $a0, 0x4($s2)
    lb $v0, 0xB2C($s3)
    addu $v0, $s3, $v0
    lbu $v1, 0xB33($v0)
    li $v0, 0x5
    bne $v1, $v0, 1f
     nop
    lw $v0, 0x68($s2)
    j 2f
     addu $v0, $a0, $v0
1:
    lw $v0, 0x64($s2)
    addu $v0, $a0, $v0
2:
    sw $v0, 0x4($s2)
    addiu $a0, $s2, 0x44
    addu $a1, $s2, $zero
    jal memcpy
     li $a2, 0xC
    lhu $a1, 0x56($s2)
    addiu $s0, $s2, 0x30
    jal TurnY
     addu $a0, $s0, $zero
    lw $a0, 0x2C($s2)
    jal ActorSetPlace
     addu $a1, $s0, $zero
    lw $a0, 0x2C($s2)
    jal ActorPlay
     li $a1, 0x90
    lw $a0, 0x70($sp)
    lw $a1, 0x78($sp)
    lw $a2, 0x80($sp)
    jal DirectionBetween
     lw $a3, 0x88($sp)
    addiu $v0, $v0, -0x1000
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x56($s2)
    lh $a0, 0x56($s2)
    sh $v0, 0x5A($s2)
    jal Sine
     sb $zero, 0x76($s2)
    sll $v1, $v0, 2
    addu $v1, $v1, $v0
    sll $v0, $v1, 12
    bltzl $v0, 3f
     addiu $v0, $v0, 0x1FFF
3:
    lh $a0, 0x56($s2)
    sra $v0, $v0, 13
    sll $v0, $v0, 8
    jal Cosine
     sw $v0, 0xC($s2)
    sll $v1, $v0, 2
    addu $v1, $v1, $v0
    sll $v0, $v1, 12
    bltzl $v0, 4f
     addiu $v0, $v0, 0x1FFF
4:
    addiu $s1, $s2, 0x18
    addu $a0, $s1, $zero
    lhu $a1, 0x50($s2)
    sra $v0, $v0, 13
    sll $v0, $v0, 8
    sw $v0, 0x14($s2)
    lw $v0, 0xC($s2)
    lw $a3, 0x0($s2)
    lw $v1, 0x14($s2)
    lw $t0, 0x8($s2)
    addiu $s0, $s2, 0xC
    addu $a2, $s0, $zero
    addu $v0, $v0, $a3
    addu $v1, $v1, $t0
    sw $v0, 0xC($s2)
    jal GroundCellFind
     sw $v1, 0x14($s2)
    addu $a0, $s1, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s0, $zero
    jal GroundFloorHeight
     sh $v0, 0x50($s2)
    addu $a0, $s0, $zero
    addu $a1, $s2, $zero
    lw $v1, 0x64($s2)
    addiu $s1, $sp, 0x50
    addu $a2, $s1, $zero
    sw $v0, 0x10($s2)
    addu $v0, $v0, $v1
    jal XformLookAt
     sw $v0, 0x10($s2)
    addiu $s0, $sp, 0x30
    addu $a0, $s0, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    addu $a0, $s0, $zero
    lw $v0, 0x60($s2)
    addu $a1, $s1, $zero
    addiu $a2, $sp, 0x10
    jal XformJoin
     sw $v0, 0x4C($sp)
    lhu $a0, 0x48A($s3)
    jal ViewGroupSetCamera
     addiu $a1, $sp, 0x10
    lui $a0, %hi(CourseFlightDown)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CourseFlightDown)
    lw $ra, 0xA0($sp)
    lw $s3, 0x9C($sp)
    lw $s2, 0x98($sp)
    lw $s1, 0x94($sp)
    lw $s0, 0x90($sp)
    jr $ra
     addiu $sp, $sp, 0xA8

# @routine 8001FA00 CourseFlightDown
# WHAT IT DOES: Flies down the course, one frame of it.
# HOW: Turns a little toward the way the piece of ground leads, moves on, and aims anew when it comes to another piece. The height follows the ground but falls only slowly. After as many frames as the course is given it stops.
# Entry: the task's work. Exit: nothing.
.section .text.CourseFlightDown, "ax", @progbits
.globl CourseFlightDown
CourseFlightDown:
    addiu $sp, $sp, -0xA8
    sw $s2, 0x98($sp)
    addu $s2, $a0, $zero
    sw $ra, 0xA4($sp)
    sw $s4, 0xA0($sp)
    sw $s3, 0x9C($sp)
    sw $s1, 0x94($sp)
    jal SceneMemory
     sw $s0, 0x90($sp)
    addiu $a0, $sp, 0x10
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    jal memcpy
     addu $s4, $v0, $zero
    lhu $v0, 0x74($s2)
    beq $v0, $zero, 1f
     addiu $v0, $v0, -0x1
    sh $v0, 0x74($s2)
    andi $v0, $v0, 0xFFFF
    sltiu $v0, $v0, 0x10E
    beq $v0, $zero, 1f
     nop
    lw $v0, 0x68($s2)
    addiu $v0, $v0, 0x2000
    sw $v0, 0x68($s2)
1:
    lh $v0, 0x56($s2)
    lh $v1, 0x5A($s2)
    beq $v0, $v1, 8f
     subu $v0, $v0, $v1
    bltzl $v0, 2f
     subu $v0, $zero, $v0
2:
    addu $a0, $v0, $zero
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    slti $v0, $v1, 0x100
    bne $v0, $zero, 3f
     slti $v0, $v1, 0x2
    j 4f
     li $v0, 0x6
3:
    beq $v0, $zero, 4f
     li $v0, 0x2
    j 5f
     sh $a0, 0x6C($s2)
4:
    sh $v0, 0x6C($s2)
5:
    lbu $v0, 0x76($s2)
    beq $v0, $zero, 6f
     nop
    lhu $v0, 0x56($s2)
    lhu $v1, 0x6C($s2)
    j 7f
     subu $v0, $v0, $v1
6:
    lhu $v0, 0x56($s2)
    lhu $v1, 0x6C($s2)
    addu $v0, $v0, $v1
7:
    sh $v0, 0x56($s2)
    lhu $v0, 0x56($s2)
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x56($s2)
8:
    jal Sine
     lh $a0, 0x56($s2)
    lw $v1, 0x5C($s2)
    sra $v1, $v1, 8
    mult $v0, $v1
    mflo $v0
    nop
    nop
    bltzl $v0, 9f
     addiu $v0, $v0, 0x1FFF
9:
    sra $v0, $v0, 13
    sll $v0, $v0, 8
    sw $v0, 0x70($sp)
    sw $zero, 0x74($sp)
    jal Cosine
     lh $a0, 0x56($s2)
    lw $v1, 0x5C($s2)
    sra $v1, $v1, 8
    mult $v0, $v1
    mflo $v0
    nop
    nop
    bltzl $v0, 10f
     addiu $v0, $v0, 0x1FFF
10:
    sra $v0, $v0, 13
    sll $v0, $v0, 8
    sw $v0, 0x78($sp)
    lw $v0, 0x0($s2)
    lw $v1, 0x70($sp)
    addiu $s0, $s2, 0x18
    addu $a0, $s0, $zero
    subu $v0, $v0, $v1
    sw $v0, 0x0($s2)
    lw $v0, 0x8($s2)
    lw $v1, 0x78($sp)
    lhu $a1, 0x52($s2)
    addu $a2, $s2, $zero
    subu $v0, $v0, $v1
    jal GroundCellFind
     sw $v0, 0x8($s2)
    lhu $v1, 0x52($s2)
    andi $a1, $v0, 0xFFFF
    beq $a1, $v1, 11f
     addu $a0, $s0, $zero
    addiu $a2, $sp, 0x70
    addiu $a3, $sp, 0x80
    jal GroundCellEnds
     sh $v0, 0x52($s2)
    lw $a0, 0x70($sp)
    lw $a1, 0x78($sp)
    lw $a2, 0x0($s2)
    jal DirectionBetween
     lw $a3, 0x8($s2)
    lhu $v1, 0x56($s2)
    addiu $v0, $v0, -0x1000
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x5A($s2)
    subu $v0, $v0, $v1
    andi $v0, $v0, 0x1FFF
    slti $v0, $v0, 0x1001
    bnel $v0, $zero, 11f
     sb $zero, 0x76($s2)
    li $v0, 0x1
    sb $v0, 0x76($s2)
11:
    lb $v0, 0xB2C($s4)
    addu $v0, $s4, $v0
    lbu $v1, 0xB33($v0)
    li $v0, 0x5
    bne $v1, $v0, 12f
     lui $a0, 0xFFFD                      # 0xFFFDB340
    lw $v0, 0x4($s2)
    j 13f
     lw $v1, 0x68($s2)
12:
    lw $v0, 0x4($s2)
    lw $v1, 0x64($s2)
13:
    ori $a0, $a0, 0xB340
    subu $v0, $v0, $v1
    addu $s1, $v0, $a0
    lhu $a1, 0x52($s2)
    addiu $a0, $s2, 0x18
    jal GroundFloorHeight
     addu $a2, $s2, $zero
    addu $v1, $v0, $zero
    slt $v0, $s1, $v1
    beq $v0, $zero, 14f
     sw $s1, 0x4($s2)
    sw $v1, 0x4($s2)
14:
    lb $v0, 0xB2C($s4)
    addu $v0, $s4, $v0
    lbu $v1, 0xB33($v0)
    li $v0, 0x5
    bne $v1, $v0, 15f
     nop
    lw $v0, 0x4($s2)
    lw $v1, 0x68($s2)
    j 16f
     addu $v0, $v0, $v1
15:
    lw $v0, 0x4($s2)
    lw $v1, 0x64($s2)
    addu $v0, $v0, $v1
16:
    sw $v0, 0x4($s2)
    addiu $a0, $s2, 0x44
    addu $a1, $s2, $zero
    jal memcpy
     li $a2, 0xC
    lhu $a1, 0x56($s2)
    addiu $s0, $s2, 0x30
    jal TurnY
     addu $a0, $s0, $zero
    lw $a0, 0x2C($s2)
    jal ActorSetPlace
     addu $a1, $s0, $zero
    lh $a0, 0x56($s2)
    jal Sine
     nop
    sll $v1, $v0, 2
    addu $v1, $v1, $v0
    sll $v0, $v1, 12
    bltzl $v0, 17f
     addiu $v0, $v0, 0x1FFF
17:
    lh $a0, 0x56($s2)
    sra $v0, $v0, 13
    sll $v0, $v0, 8
    jal Cosine
     sw $v0, 0xC($s2)
    sll $v1, $v0, 2
    addu $v1, $v1, $v0
    sll $v0, $v1, 12
    bltzl $v0, 18f
     addiu $v0, $v0, 0x1FFF
18:
    lui $t3, 0xFFFD                      # 0xFFFDB340
    ori $t3, $t3, 0xB340
    addiu $s0, $s2, 0x18
    addu $a0, $s0, $zero
    lhu $a1, 0x50($s2)
    addiu $s3, $s2, 0xC
    addu $a2, $s3, $zero
    lw $a3, 0xC($s2)
    lw $t2, 0x0($s2)
    sra $v0, $v0, 13
    sll $v0, $v0, 8
    sw $v0, 0x14($s2)
    lw $v0, 0x10($s2)
    lw $t0, 0x64($s2)
    lw $v1, 0x14($s2)
    lw $t1, 0x8($s2)
    subu $v0, $v0, $t0
    addu $s1, $v0, $t3
    addu $a3, $a3, $t2
    addu $v1, $v1, $t1
    sw $a3, 0xC($s2)
    jal GroundCellFind
     sw $v1, 0x14($s2)
    addu $a0, $s0, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s3, $zero
    jal GroundFloorHeight
     sh $v0, 0x50($s2)
    sw $v0, 0x10($s2)
    slt $v0, $v0, $s1
    bnel $v0, $zero, 19f
     sw $s1, 0x10($s2)
19:
    addu $a0, $s3, $zero
    addu $a1, $s2, $zero
    lw $v0, 0x10($s2)
    lw $v1, 0x64($s2)
    addiu $s1, $sp, 0x50
    addu $a2, $s1, $zero
    addu $v0, $v0, $v1
    jal XformLookAt
     sw $v0, 0x10($s2)
    addiu $s0, $sp, 0x30
    addu $a0, $s0, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    addu $a0, $s0, $zero
    lw $v0, 0x60($s2)
    addu $a1, $s1, $zero
    addiu $a2, $sp, 0x10
    jal XformJoin
     sw $v0, 0x4C($sp)
    lhu $a0, 0x48A($s4)
    jal ViewGroupSetCamera
     addiu $a1, $sp, 0x10
    lb $v0, 0xB2C($s4)
    addu $v0, $s4, $v0
    lbu $v0, 0xB33($v0)
    lui $v1, %hi(course_flight_frames)
    addiu $v1, $v1, %lo(course_flight_frames)
    sll $v0, $v0, 1
    addu $a0, $v0, $v1
    lhu $v1, 0x72($s2)
    lhu $v0, 0x0($a0)
    sltu $v0, $v1, $v0
    beq $v0, $zero, 21f
     addiu $v0, $v1, 0x1
    sh $v0, 0x72($s2)
    lhu $v1, 0x0($a0)
    andi $v0, $v0, 0xFFFF
    bne $v0, $v1, 21f
     nop
    sh $zero, 0x72($s2)
    lb $v0, 0xB2C($s4)
    addu $v0, $s4, $v0
    lbu $v1, 0xB33($v0)
    li $v0, 0x5
    bne $v1, $v0, 20f
     li $v0, 0x10E
    sh $v0, 0x74($s2)
20:
    lui $a0, %hi(CourseFlightRestLow)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CourseFlightRestLow)
21:
    lw $ra, 0xA4($sp)
    lw $s4, 0xA0($sp)
    lw $s3, 0x9C($sp)
    lw $s2, 0x98($sp)
    lw $s1, 0x94($sp)
    lw $s0, 0x90($sp)
    jr $ra
     addiu $sp, $sp, 0xA8

# @routine 8001FE64 CourseFlightRestLow
# WHAT IT DOES: Stands still at the lower end of the flight.
# HOW: For 150 frames.
# Entry: the task's work. Exit: nothing.
.section .text.CourseFlightRestLow, "ax", @progbits
.globl CourseFlightRestLow
CourseFlightRestLow:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lhu $v0, 0x72($s0)
    li $v1, 0x96
    addiu $v0, $v0, 0x1
    sh $v0, 0x72($s0)
    andi $v0, $v0, 0xFFFF
    bne $v0, $v1, 1f
     nop
    lui $a0, %hi(CourseFlightTurnBack)
    addiu $a0, $a0, %lo(CourseFlightTurnBack)
    jal TaskSetStep
     sh $zero, 0x72($s0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001FEB4 CourseFlightTurnBack
# WHAT IT DOES: Turns round for the flight back up.
# HOW: Half a turn at once; the view stays where it is, since it still looks at the same point. The way to turn from there is the shorter one toward the near end of the piece of ground.
# Entry: the task's work. Exit: nothing.
.section .text.CourseFlightTurnBack, "ax", @progbits
.globl CourseFlightTurnBack
CourseFlightTurnBack:
    addiu $sp, $sp, -0xA8
    sw $s2, 0x98($sp)
    addu $s2, $a0, $zero
    sw $ra, 0xA0($sp)
    sw $s3, 0x9C($sp)
    sw $s1, 0x94($sp)
    jal SceneMemory
     sw $s0, 0x90($sp)
    addiu $a0, $sp, 0x10
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    jal memcpy
     addu $s3, $v0, $zero
    lhu $a1, 0x52($s2)
    addiu $s0, $s2, 0x18
    addu $a0, $s0, $zero
    jal GroundCellFind
     addu $a2, $s2, $zero
    addu $a0, $s0, $zero
    andi $a1, $v0, 0xFFFF
    addiu $a2, $sp, 0x70
    addiu $a3, $sp, 0x80
    jal GroundCellEnds
     sh $v0, 0x52($s2)
    lw $a0, 0x80($sp)
    lw $a1, 0x88($sp)
    lw $a2, 0x0($s2)
    jal DirectionBetween
     lw $a3, 0x8($s2)
    lhu $v1, 0x56($s2)
    addiu $v0, $v0, -0x1000
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x5A($s2)
    lhu $v0, 0x5A($s2)
    addiu $v1, $v1, 0x1000
    andi $v1, $v1, 0x1FFF
    subu $v0, $v0, $v1
    andi $v0, $v0, 0x1FFF
    slti $v0, $v0, 0x1001
    bne $v0, $zero, 1f
     sh $v1, 0x56($s2)
    li $v0, 0x1
    j 2f
     sb $v0, 0x76($s2)
1:
    sb $zero, 0x76($s2)
2:
    addiu $a0, $s2, 0xC
    addu $a1, $s2, $zero
    addiu $s1, $sp, 0x50
    jal XformLookAt
     addu $a2, $s1, $zero
    addiu $s0, $sp, 0x30
    addu $a0, $s0, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    addu $a0, $s0, $zero
    lw $v0, 0x60($s2)
    addu $a1, $s1, $zero
    addiu $a2, $sp, 0x10
    jal XformJoin
     sw $v0, 0x4C($sp)
    lhu $a0, 0x48A($s3)
    jal ViewGroupSetCamera
     addiu $a1, $sp, 0x10
    lui $a0, %hi(CourseFlightUp)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CourseFlightUp)
    lw $ra, 0xA0($sp)
    lw $s3, 0x9C($sp)
    lw $s2, 0x98($sp)
    lw $s1, 0x94($sp)
    lw $s0, 0x90($sp)
    jr $ra
     addiu $sp, $sp, 0xA8

# @routine 8001FFE4 CourseFlightUp
# WHAT IT DOES: Flies back up the course, one frame of it.
# HOW: Like the flight down, but it aims at the other end of each piece of ground and looks backward. It ends when the point looked at comes to the piece before the first.
# Entry: the task's work. Exit: nothing.
.section .text.CourseFlightUp, "ax", @progbits
.globl CourseFlightUp
CourseFlightUp:
    addiu $sp, $sp, -0xA8
    sw $s2, 0x98($sp)
    addu $s2, $a0, $zero
    sw $ra, 0xA4($sp)
    sw $s4, 0xA0($sp)
    sw $s3, 0x9C($sp)
    sw $s1, 0x94($sp)
    jal SceneMemory
     sw $s0, 0x90($sp)
    addiu $a0, $sp, 0x10
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    jal memcpy
     addu $s4, $v0, $zero
    lhu $v1, 0x74($s2)
    beq $v1, $zero, 1f
     addiu $v1, $v1, -0x1
    lw $v0, 0x68($s2)
    sh $v1, 0x74($s2)
    addiu $v0, $v0, -0x2000
    sw $v0, 0x68($s2)
1:
    lh $v0, 0x56($s2)
    lh $v1, 0x5A($s2)
    beq $v0, $v1, 8f
     subu $v0, $v0, $v1
    bltzl $v0, 2f
     subu $v0, $zero, $v0
2:
    addu $a0, $v0, $zero
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    slti $v0, $v1, 0x100
    bne $v0, $zero, 3f
     slti $v0, $v1, 0x2
    j 4f
     li $v0, 0x6
3:
    beq $v0, $zero, 4f
     li $v0, 0x2
    j 5f
     sh $a0, 0x6C($s2)
4:
    sh $v0, 0x6C($s2)
5:
    lbu $v0, 0x76($s2)
    beq $v0, $zero, 6f
     nop
    lhu $v0, 0x56($s2)
    lhu $v1, 0x6C($s2)
    j 7f
     subu $v0, $v0, $v1
6:
    lhu $v0, 0x56($s2)
    lhu $v1, 0x6C($s2)
    addu $v0, $v0, $v1
7:
    sh $v0, 0x56($s2)
    lhu $v0, 0x56($s2)
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x56($s2)
8:
    jal Sine
     lh $a0, 0x56($s2)
    lw $v1, 0x5C($s2)
    sra $v1, $v1, 8
    mult $v0, $v1
    mflo $v0
    nop
    nop
    bltzl $v0, 9f
     addiu $v0, $v0, 0x1FFF
9:
    sra $v0, $v0, 13
    sll $v0, $v0, 8
    sw $v0, 0x70($sp)
    sw $zero, 0x74($sp)
    jal Cosine
     lh $a0, 0x56($s2)
    lw $v1, 0x5C($s2)
    sra $v1, $v1, 8
    mult $v0, $v1
    mflo $v0
    nop
    nop
    bltzl $v0, 10f
     addiu $v0, $v0, 0x1FFF
10:
    sra $v0, $v0, 13
    sll $v0, $v0, 8
    sw $v0, 0x78($sp)
    lw $v0, 0x0($s2)
    lw $v1, 0x70($sp)
    subu $v0, $v0, $v1
    sw $v0, 0x0($s2)
    lw $v0, 0x4($s2)
    lw $v1, 0x74($sp)
    addiu $s0, $s2, 0x18
    addu $a0, $s0, $zero
    addu $v0, $v0, $v1
    sw $v0, 0x4($s2)
    lw $v0, 0x8($s2)
    lw $v1, 0x78($sp)
    lhu $a1, 0x52($s2)
    addu $a2, $s2, $zero
    subu $v0, $v0, $v1
    jal GroundCellFind
     sw $v0, 0x8($s2)
    lhu $v1, 0x52($s2)
    andi $a1, $v0, 0xFFFF
    beq $a1, $v1, 11f
     addu $a0, $s0, $zero
    addiu $a2, $sp, 0x70
    addiu $a3, $sp, 0x80
    jal GroundCellEnds
     sh $v0, 0x52($s2)
    lw $a0, 0x80($sp)
    lw $a1, 0x88($sp)
    lw $a2, 0x0($s2)
    jal DirectionBetween
     lw $a3, 0x8($s2)
    lhu $v1, 0x56($s2)
    addiu $v0, $v0, -0x1000
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x5A($s2)
    subu $v0, $v0, $v1
    andi $v0, $v0, 0x1FFF
    slti $v0, $v0, 0x1001
    bnel $v0, $zero, 11f
     sb $zero, 0x76($s2)
    li $v0, 0x1
    sb $v0, 0x76($s2)
11:
    lb $v0, 0xB2C($s4)
    addu $v0, $s4, $v0
    lbu $v1, 0xB33($v0)
    li $v0, 0x5
    bne $v1, $v0, 12f
     lui $a0, 0xFFFD                      # 0xFFFDB340
    lw $v0, 0x4($s2)
    j 13f
     lw $v1, 0x68($s2)
12:
    lw $v0, 0x4($s2)
    lw $v1, 0x64($s2)
13:
    ori $a0, $a0, 0xB340
    subu $v0, $v0, $v1
    addu $s1, $v0, $a0
    lhu $a1, 0x52($s2)
    addiu $a0, $s2, 0x18
    jal GroundFloorHeight
     addu $a2, $s2, $zero
    addu $v1, $v0, $zero
    slt $v0, $s1, $v1
    beq $v0, $zero, 14f
     sw $s1, 0x4($s2)
    sw $v1, 0x4($s2)
14:
    lb $v0, 0xB2C($s4)
    addu $v0, $s4, $v0
    lbu $v1, 0xB33($v0)
    li $v0, 0x5
    bne $v1, $v0, 15f
     nop
    lw $v0, 0x4($s2)
    lw $v1, 0x68($s2)
    j 16f
     addu $v0, $v0, $v1
15:
    lw $v0, 0x4($s2)
    lw $v1, 0x64($s2)
    addu $v0, $v0, $v1
16:
    sw $v0, 0x4($s2)
    addiu $a0, $s2, 0x44
    addu $a1, $s2, $zero
    jal memcpy
     li $a2, 0xC
    lhu $a1, 0x56($s2)
    addiu $s0, $s2, 0x30
    jal TurnY
     addu $a0, $s0, $zero
    lw $a0, 0x2C($s2)
    jal ActorSetPlace
     addu $a1, $s0, $zero
    lhu $v0, 0x56($s2)
    addiu $v0, $v0, 0x1000
    andi $s0, $v0, 0x1FFF
    jal Sine
     addu $a0, $s0, $zero
    sll $v1, $v0, 2
    addu $v1, $v1, $v0
    sll $v0, $v1, 12
    bltzl $v0, 17f
     addiu $v0, $v0, 0x1FFF
17:
    sra $v0, $v0, 13
    sll $v0, $v0, 8
    sw $v0, 0xC($s2)
    jal Cosine
     addu $a0, $s0, $zero
    sll $v1, $v0, 2
    addu $v1, $v1, $v0
    sll $v0, $v1, 12
    bltzl $v0, 18f
     addiu $v0, $v0, 0x1FFF
18:
    lui $t3, 0xFFFD                      # 0xFFFDB340
    ori $t3, $t3, 0xB340
    addiu $s0, $s2, 0x18
    addu $a0, $s0, $zero
    lhu $a1, 0x50($s2)
    addiu $s3, $s2, 0xC
    addu $a2, $s3, $zero
    lw $a3, 0xC($s2)
    lw $t2, 0x0($s2)
    sra $v0, $v0, 13
    sll $v0, $v0, 8
    sw $v0, 0x14($s2)
    lw $v0, 0x10($s2)
    lw $t0, 0x64($s2)
    lw $v1, 0x14($s2)
    lw $t1, 0x8($s2)
    subu $v0, $v0, $t0
    addu $s1, $v0, $t3
    addu $a3, $a3, $t2
    addu $v1, $v1, $t1
    sw $a3, 0xC($s2)
    jal GroundCellFind
     sw $v1, 0x14($s2)
    addu $a0, $s0, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s3, $zero
    jal GroundFloorHeight
     sh $v0, 0x50($s2)
    sw $v0, 0x10($s2)
    slt $v0, $v0, $s1
    bnel $v0, $zero, 19f
     sw $s1, 0x10($s2)
19:
    addu $a0, $s3, $zero
    addu $a1, $s2, $zero
    lw $v0, 0x10($s2)
    lw $v1, 0x64($s2)
    addiu $s1, $sp, 0x50
    addu $a2, $s1, $zero
    addu $v0, $v0, $v1
    jal XformLookAt
     sw $v0, 0x10($s2)
    addiu $s0, $sp, 0x30
    addu $a0, $s0, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    addu $a0, $s0, $zero
    lw $v0, 0x60($s2)
    addu $a1, $s1, $zero
    addiu $a2, $sp, 0x10
    jal XformJoin
     sw $v0, 0x4C($sp)
    lhu $a0, 0x48A($s4)
    jal ViewGroupSetCamera
     addiu $a1, $sp, 0x10
    lb $v0, 0xB2C($s4)
    addu $v0, $s4, $v0
    lbu $v0, 0xB33($v0)
    lui $at, %hi(course_flight_starts)
    addu $at, $at, $v0
    lbu $v0, %lo(course_flight_starts)($at)
    lhu $v1, 0x50($s2)
    addiu $v0, $v0, -0x1
    bne $v1, $v0, 20f
     nop
    lui $a0, %hi(CourseFlightRestHigh)
    addiu $a0, $a0, %lo(CourseFlightRestHigh)
    jal TaskSetStep
     sh $zero, 0x72($s2)
20:
    lw $ra, 0xA4($sp)
    lw $s4, 0xA0($sp)
    lw $s3, 0x9C($sp)
    lw $s2, 0x98($sp)
    lw $s1, 0x94($sp)
    lw $s0, 0x90($sp)
    jr $ra
     addiu $sp, $sp, 0xA8

# @routine 80020418 CourseFlightRestHigh
# WHAT IT DOES: Stands still at the upper end, then turns round and flies down again.
# HOW: After 90 frames, by half a turn at once. A matrix is set up here and never used.
# Entry: the task's work. Exit: nothing.
.section .text.CourseFlightRestHigh, "ax", @progbits
.globl CourseFlightRestHigh
CourseFlightRestHigh:
    addiu $sp, $sp, -0x60
    sw $s1, 0x54($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x5C($sp)
    sw $s2, 0x58($sp)
    jal SceneMemory
     sw $s0, 0x50($sp)
    lhu $v1, 0x72($s1)
    addu $s2, $v0, $zero
    li $v0, 0x5A
    addiu $v1, $v1, 0x1
    sh $v1, 0x72($s1)
    andi $v1, $v1, 0xFFFF
    bne $v1, $v0, 2f
     addiu $a0, $sp, 0x10
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    jal memcpy
     sh $zero, 0x72($s1)
    lhu $a1, 0x52($s1)
    addiu $s0, $s1, 0x18
    addu $a0, $s0, $zero
    jal GroundCellFind
     addu $a2, $s1, $zero
    addu $a0, $s0, $zero
    andi $a1, $v0, 0xFFFF
    addiu $a2, $sp, 0x30
    addiu $a3, $sp, 0x40
    jal GroundCellEnds
     sh $v0, 0x52($s1)
    lw $a0, 0x30($sp)
    lw $a1, 0x38($sp)
    lw $a2, 0x0($s1)
    jal DirectionBetween
     lw $a3, 0x8($s1)
    lhu $v1, 0x56($s1)
    addiu $v0, $v0, -0x1000
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x5A($s1)
    lhu $v0, 0x5A($s1)
    addiu $v1, $v1, 0x1000
    andi $v1, $v1, 0x1FFF
    sh $v1, 0x56($s1)
    lhu $v1, 0x56($s1)
    subu $v0, $v0, $v1
    andi $v0, $v0, 0x1FFF
    slti $v0, $v0, 0x1001
    bne $v0, $zero, 1f
     sb $zero, 0x76($s1)
    li $v0, 0x1
    sb $v0, 0x76($s1)
1:
    lui $a0, %hi(CourseFlightDown)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CourseFlightDown)
    lb $v0, 0xB2C($s2)
    addu $v0, $s2, $v0
    lbu $v1, 0xB33($v0)
    li $v0, 0x5
    bne $v1, $v0, 2f
     li $v0, 0x1E0
    sh $v0, 0x74($s1)
2:
    lw $ra, 0x5C($sp)
    lw $s2, 0x58($sp)
    lw $s1, 0x54($sp)
    lw $s0, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 80020528 CourseFlightEnd
# WHAT IT DOES: Clears up after the flight.
# HOW: Gives the ground's file back and ends the model.
# Entry: the task's work. Exit: nothing.
.section .text.CourseFlightEnd, "ax", @progbits
.globl CourseFlightEnd
CourseFlightEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x18($s0)
    lw $a0, 0x2C($s0)
    jal ActorFree
     sw $v0, 0x18($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8002055C CourseFlightGroundTop
# WHAT IT DOES: Finds the highest ground round the point the view looks at. Nothing is known to reach it.
# HOW: Asks the ground at four points a quarter turn apart, further out on one course.
# Entry: the task's work. Exit: the height, at least that of the point looked at.
.section .text.CourseFlightGroundTop, "ax", @progbits
.globl CourseFlightGroundTop
CourseFlightGroundTop:
    addiu $sp, $sp, -0x40
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    lw $s5, 0x10($s1)
    lhu $a0, 0x54($s1)
    lb $v1, 0xB2C($v0)
    li $s4, 0x500
    addiu $a0, $a0, -0x400
    addu $v1, $v1, $v0
    lbu $v1, 0xB33($v1)
    li $v0, 0x9
    bne $v1, $v0, 1f
     andi $s6, $a0, 0x1FFF
    li $s4, 0x5000
1:
    addu $s2, $zero, $zero
    addiu $s3, $s1, 0x18
    addiu $v0, $s6, 0x800
2:
    andi $v0, $v0, 0x1FFF
    addu $s6, $v0, $zero
    addu $s0, $v0, $zero
    jal Sine
     addu $a0, $s0, $zero
    nop
    mult $v0, $s4
    mflo $v0
    nop
    nop
    bltzl $v0, 3f
     addiu $v0, $v0, 0x1FFF
3:
    sra $v0, $v0, 13
    sll $v0, $v0, 8
    sw $v0, 0x10($sp)
    jal Cosine
     addu $a0, $s0, $zero
    nop
    mult $v0, $s4
    mflo $v0
    nop
    nop
    bltzl $v0, 4f
     addiu $v0, $v0, 0x1FFF
4:
    sra $a0, $v0, 13
    lw $v0, 0x10($sp)
    sll $a0, $a0, 8
    sw $a0, 0x18($sp)
    lw $v1, 0xC($s1)
    addu $v0, $v0, $v1
    sw $v0, 0x10($sp)
    lw $v0, 0x14($s1)
    addu $a0, $a0, $v0
    sw $a0, 0x18($sp)
    lhu $a1, 0x50($s1)
    addiu $a2, $sp, 0x10
    jal GroundCellFind
     addu $a0, $s3, $zero
    addu $a0, $s3, $zero
    andi $a1, $v0, 0xFFFF
    jal GroundFloorHeight
     addiu $a2, $sp, 0x10
    addu $v1, $v0, $zero
    slt $v0, $s5, $v1
    bnel $v0, $zero, 5f
     addu $s5, $v1, $zero
5:
    addiu $s2, $s2, 0x1
    slti $v0, $s2, 0x4
    bne $v0, $zero, 2b
     addiu $v0, $s6, 0x800
    addu $v0, $s5, $zero
    lw $ra, 0x3C($sp)
    lw $s6, 0x38($sp)
    lw $s5, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x40
