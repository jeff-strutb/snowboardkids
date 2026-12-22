# A car of course 0 that drives off when the first rider comes near.

.set noreorder
.set noat
.set nomacro

# @routine 910BB2B0 PassingCarLoad
# WHAT IT DOES: Loads the car and its four wheels.
# HOW: The wheels share the shapes and pictures of the body; where they sit is in the course's list of places. The
#   course setup starts it on course 0.
# Entry: the task. Exit: nothing.
.section .text.PassingCarLoad, "ax", @progbits
.globl PassingCarLoad
PassingCarLoad:
    addiu $sp, $sp, -0x30
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x28($sp)
    sw $s5, 0x24($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addu $s2, $v0, $zero
    lbu $a0, 0x5C($s2)
    jal CourseThirdRecord
     addu $s5, $zero, $zero
    addiu $v0, $v0, 0x90
    sw $v0, 0x38($s0)
    lbu $a0, 0x5C($s2)
    jal CourseLoadPlainFile
     addu $s4, $zero, $zero
    sw $v0, 0x3C($s0)
    lbu $a0, 0x5C($s2)
    addu $s3, $s0, $zero
    jal CourseLoadThirdFile
     addu $s1, $zero, $zero
    li $a0, 0xF0
    sw $v0, 0x40($s0)
    sw $zero, 0x44($s0)
    jal TaskGetBlock
     sh $zero, 0xD8($s0)
    sw $v0, 0x54($s0)
1:
    lbu $a0, 0x5C($s2)
    jal CourseThirdRecord
     addiu $s5, $s5, 0x1
    lw $v1, 0x54($s0)
    addiu $v0, $v0, 0xA0
    addu $v1, $s1, $v1
    sw $v0, 0x20($v1)
    lw $v0, 0x54($s0)
    lw $v1, 0x3C($s0)
    addu $v0, $s1, $v0
    sw $v1, 0x24($v0)
    lw $v0, 0x54($s0)
    lw $v1, 0x40($s0)
    addu $v0, $s1, $v0
    sw $v1, 0x28($v0)
    lw $v0, 0x54($s0)
    addiu $a0, $s3, 0x6C
    addiu $s3, $s3, 0x20
    addu $v0, $s1, $v0
    sw $zero, 0x2C($v0)
    lw $a1, 0x48($s2)
    li $a2, 0xC
    addiu $s1, $s1, 0x3C
    addu $a1, $s4, $a1
    jal memcpy
     addiu $a1, $a1, 0x30
    slti $v0, $s5, 0x4
    bne $v0, $zero, 1b
     addiu $s4, $s4, 0xC
    lui $a0, %hi(PassingCarEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(PassingCarEnd)
    lui $a0, %hi(PassingCarWait)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PassingCarWait)
    lw $ra, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 910BB3D8 PassingCarWait
# WHAT IT DOES: Waits for a player to come near, then puts the car on the road.
# HOW: Near means on the piece of ground 0x3D or further.
# Entry: the task. Exit: nothing.
.section .text.PassingCarWait, "ax", @progbits
.globl PassingCarWait
PassingCarWait:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    addu $a1, $v0, $zero
    lbu $v0, 0x5F($a1)
    blez $v0, 3f
     addu $a0, $zero, $zero
    lui $t2, 0x1C84                      # 0x1C84A5B9
    ori $t2, $t2, 0xA5B9
    lui $a2, 0xB1F                       # 0x0B1F0000
    lui $t1, 0x2C7                       # 0x02C792C4
    ori $t1, $t1, 0x92C4
    lui $a3, 0x1CE4                      # 0x1CE44F4D
    ori $a3, $a3, 0x4F4D
    lui $t0, 0x2E1                       # 0x02E17D96
    ori $t0, $t0, 0x7D96
    addu $v1, $zero, $zero
1:
    lw $v0, 0x10($a1)
    addu $v0, $v1, $v0
    lhu $v0, 0xB94($v0)
    sltiu $v0, $v0, 0x3D
    bne $v0, $zero, 2f
     addiu $a0, $a0, 0x1
    lui $a0, %hi(PassingCarDrive)
    addiu $a0, $a0, %lo(PassingCarDrive)
    sw $t2, 0x0($s0)
    sw $a2, 0x4($s0)
    sw $t1, 0x8($s0)
    sw $a3, 0xC($s0)
    sw $a2, 0x10($s0)
    jal TaskRunStep
     sw $t0, 0x14($s0)
    j 3f
     nop
2:
    lbu $v0, 0x5F($a1)
    slt $v0, $a0, $v0
    bne $v0, $zero, 1b
     addiu $v1, $v1, 0xBE8
3:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 910BB488 PassingCarDrive
# WHAT IT DOES: Drives the car along its way and draws it.
# HOW: The front goes 0x10000 a frame to the next of three points; at the last it slows down by seven eighths of the
#   way left at once. The back is drawn after it at a distance of 0x200000, which turns the car. The wheels on one
#   side are turned round and roll the other way. It drives on while the race is paused.
# Entry: the task. Exit: nothing.
.section .text.PassingCarDrive, "ax", @progbits
.globl PassingCarDrive
PassingCarDrive:
    addiu $sp, $sp, -0x48
    sw $s3, 0x34($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x40($sp)
    sw $s5, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    sw $s0, 0x28($sp)
    lh $v1, 0xD8($s3)
    lw $v0, 0x0($s3)
    sll $v1, $v1, 3
    lui $a0, %hi(passing_car_way)
    addu $a0, $a0, $v1
    lw $a0, %lo(passing_car_way)($a0)
    subu $s4, $a0, $v0
    mult $s4, $s4
    lui $at, %hi(passing_car_way+0x4)
    addu $at, $at, $v1
    lw $v1, %lo(passing_car_way+0x4)($at)
    lw $v0, 0x8($s3)
    mfhi $a0
    mflo $a1
    subu $s5, $v1, $v0
    nop
    mult $s5, $s5
    mfhi $t0
    mflo $t1
    sw $t0, 0x20($sp)
    sw $t1, 0x24($sp)
    addu $a1, $a1, $t1
    sltu $v0, $a1, $t1
    addu $a0, $a0, $t0
    jal SquareRootLong
     addu $a0, $a0, $v0
    addu $v1, $v0, $zero
    lui $s2, 0x1                         # 0x00010000
    slt $v0, $s2, $v1
    beq $v0, $zero, 1f
     mult $s4, $s2
    addu $s1, $v1, $zero
    sra $s0, $v1, 31
    mfhi $a0
    mflo $a1
    addu $a2, $s0, $zero
    nop
    jal __divdi3
     addu $a3, $s1, $zero
    nop
    mult $s5, $s2
    addu $s4, $v1, $zero
    addu $a2, $s0, $zero
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     addu $a3, $s1, $zero
    lhu $a0, 0xDA($s3)
    addu $s5, $v1, $zero
    addiu $a0, $a0, 0x40
    j 3f
     sh $a0, 0xDA($s3)
1:
    lh $v1, 0xD8($s3)
    li $v0, 0x2
    beq $v1, $v0, 2f
     addu $a0, $v1, $zero
    addiu $v0, $a0, 0x1
    j 3f
     sh $v0, 0xD8($s3)
2:
    sra $v0, $s4, 3
    subu $s4, $s4, $v0
    sra $v0, $s5, 3
    subu $s5, $s5, $v0
3:
    lw $v0, 0x0($s3)
    lw $v1, 0xC($s3)
    addu $v0, $v0, $s4
    sw $v0, 0x0($s3)
    lw $v0, 0x0($s3)
    subu $s4, $v1, $v0
    mult $s4, $s4
    lw $v0, 0x8($s3)
    lw $v1, 0x14($s3)
    mfhi $a0
    mflo $a1
    addu $v0, $v0, $s5
    subu $s5, $v1, $v0
    mult $s5, $s5
    mfhi $t0
    mflo $t1
    sw $t0, 0x20($sp)
    sw $t1, 0x24($sp)
    sw $v0, 0x8($s3)
    lw $t0, 0x20($sp)
    lw $t1, 0x24($sp)
    addu $a1, $a1, $t1
    sltu $v0, $a1, $t1
    addu $a0, $a0, $t0
    jal SquareRootLong
     addu $a0, $a0, $v0
    lui $s2, 0x20                        # 0x00200000
    mult $s4, $s2
    addu $v1, $v0, $zero
    addu $s1, $v1, $zero
    mfhi $t0
    mflo $t1
    sw $t0, 0x20($sp)
    sw $t1, 0x24($sp)
    lw $a0, 0x20($sp)
    lw $a1, 0x24($sp)
    sra $s0, $v1, 31
    addu $a2, $s0, $zero
    jal __divdi3
     addu $a3, $s1, $zero
    nop
    mult $s5, $s2
    mfhi $t0
    mflo $t1
    sw $t0, 0x20($sp)
    sw $t1, 0x24($sp)
    lw $a0, 0x20($sp)
    lw $a1, 0x24($sp)
    addu $s4, $v1, $zero
    addu $a2, $s0, $zero
    jal __divdi3
     addu $a3, $s1, $zero
    lw $a0, 0x0($s3)
    lw $a2, 0x0($s3)
    lw $a1, 0x8($s3)
    lw $a3, 0x8($s3)
    addu $a2, $s4, $a2
    sw $a2, 0xC($s3)
    lw $a2, 0xC($s3)
    addu $a3, $v1, $a3
    jal DirectionBetween
     sw $a3, 0x14($s3)
    addiu $a0, $s3, 0x18
    jal TurnY
     andi $a1, $v0, 0xFFFF
    lw $v0, 0xC($s3)
    lw $a0, 0x0($s3)
    lw $a1, 0x4($s3)
    subu $v0, $v0, $a0
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    lw $v1, 0x10($s3)
    sra $v0, $v0, 1
    addu $v0, $v0, $a0
    lw $a0, 0x8($s3)
    addu $s4, $zero, $zero
    sw $v0, 0x2C($s3)
    subu $v1, $v1, $a1
    srl $v0, $v1, 31
    addu $v1, $v1, $v0
    lw $v0, 0x14($s3)
    sra $v1, $v1, 1
    addu $v1, $v1, $a1
    sw $v1, 0x30($s3)
    subu $v0, $v0, $a0
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    addu $v0, $v0, $a0
    sw $v0, 0x34($s3)
    addu $a0, $s4, $zero
4:
    jal SeenModelShow
     addiu $a1, $s3, 0x18
    addu $s1, $zero, $zero
    addu $s2, $zero, $zero
    li $s0, 0x58
5:
    slti $v0, $s1, 0x2
    beq $v0, $zero, 6f
     addu $a0, $s3, $s0
    lhu $a1, 0xDA($s3)
    jal TurnX
     addu $a0, $s3, $s0
    j 7f
     addu $a0, $s3, $s0
6:
    lhu $a1, 0xDA($s3)
    li $a2, 0x1000
    subu $a1, $zero, $a1
    jal TurnXY
     andi $a1, $a1, 0xFFFF
    addu $a0, $s3, $s0
7:
    lw $a2, 0x54($s3)
    addiu $a1, $s3, 0x18
    addiu $s0, $s0, 0x20
    jal XformJoin
     addu $a2, $a2, $s2
    lw $a1, 0x54($s3)
    addiu $s1, $s1, 0x1
    addu $a0, $s4, $zero
    jal SeenModelShow
     addu $a1, $a1, $s2
    slti $v0, $s1, 0x4
    bne $v0, $zero, 5b
     addiu $s2, $s2, 0x3C
    addiu $s4, $s4, 0x1
    slti $v0, $s4, 0x4
    bne $v0, $zero, 4b
     addu $a0, $s4, $zero
    lw $ra, 0x40($sp)
    lw $s5, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 910BB7D0 PassingCarEnd
# WHAT IT DOES: Gives back the memory of the car.
# HOW: Frees the shapes, the pictures and the wheels.
# Entry: the task. Exit: nothing.
.section .text.PassingCarEnd, "ax", @progbits
.globl PassingCarEnd
PassingCarEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x3C($s0)
    lw $a0, 0x40($s0)
    jal BlockFree
     sw $v0, 0x3C($s0)
    lw $a0, 0x54($s0)
    jal BlockFree
     sw $v0, 0x40($s0)
    sw $v0, 0x54($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
