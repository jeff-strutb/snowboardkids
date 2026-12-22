# The thing of course 6 that shoots across the track when a rider
# comes by, and the start of all that stands on that course.

.set noreorder
.set noat
.set nomacro

# @routine 940BB808 CourseGunLoad
# WHAT IT DOES: Loads the gun and puts it in its place.
# HOW: It is ready after 300 frames.
# Entry: the task. Exit: nothing.
.section .text.CourseGunLoad, "ax", @progbits
.globl CourseGunLoad
CourseGunLoad:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addu $s1, $v0, $zero
    jal CourseLoadPlainFile
     lbu $a0, 0x5C($s1)
    sw $v0, 0x24($s0)
    jal CourseLoadThirdFile
     lbu $a0, 0x5C($s1)
    addu $a0, $s0, $zero
    li $a1, 0x6C0
    sw $v0, 0x28($s0)
    jal TurnY
     sw $zero, 0x2C($s0)
    lui $a0, 0xDD19                      # 0xDD196FEA
    ori $a0, $a0, 0x6FEA
    lui $v1, 0xABD                       # 0x0ABD4CA3
    ori $v1, $v1, 0x4CA3
    lui $v0, 0xE270                      # 0xE270649E
    ori $v0, $v0, 0x649E
    sw $v0, 0x1C($s0)
    li $v0, 0x12C
    sw $a0, 0x14($s0)
    sw $v1, 0x18($s0)
    sh $v0, 0x3C($s0)
    sh $zero, 0x3E($s0)
    jal CourseThirdRecord
     lbu $a0, 0x5C($s1)
    lui $a0, %hi(CourseGunEnd)
    addiu $a0, $a0, %lo(CourseGunEnd)
    addiu $v0, $v0, 0xB0
    jal TaskSetEnd
     sw $v0, 0x20($s0)
    lui $a0, %hi(CourseGunRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CourseGunRun)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 940BB8B8 CourseGunRun
# WHAT IT DOES: Shoots when a rider comes by and draws the gun.
# HOW: Step 0 waits, step 1 watches the pieces of ground 0x60 to 0x65, step 2 shows the model that has just shot for
#   24 frames. Direction and speed of the shot come from chance.
# Entry: the task. Exit: nothing.
.section .text.CourseGunRun, "ax", @progbits
.globl CourseGunRun
CourseGunRun:
    addiu $sp, $sp, -0x28
    sw $s1, 0x1C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x20($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    lh $v1, 0x3E($s1)
    addu $a0, $v0, $zero
    li $v0, 0x1
    beq $v1, $v0, 3f
     slti $v0, $v1, 0x2
    beql $v0, $zero, 1f
     li $v0, 0x2
    beq $v1, $zero, 2f
     addu $s0, $zero, $zero
    j 9f
     nop
1:
    beq $v1, $v0, 7f
     addu $s0, $zero, $zero
    j 9f
     nop
2:
    lbu $v0, 0x76($a0)
    bne $v0, $zero, 9f
     nop
    lhu $v0, 0x3C($s1)
    addiu $v0, $v0, -0x1
    sh $v0, 0x3C($s1)
    sll $v0, $v0, 16
    bne $v0, $zero, 10f
     addu $a0, $s0, $zero
    lhu $v0, 0x3E($s1)
    j 6f
     addiu $v0, $v0, 0x1
3:
    lbu $v0, 0x76($a0)
    bne $v0, $zero, 9f
     addu $s0, $zero, $zero
    lbu $v0, 0x5E($a0)
    blez $v0, 9f
     addu $a1, $v0, $zero
    lw $v1, 0x10($a0)
4:
    lhu $v0, 0xB94($v1)
    addiu $v0, $v0, -0x60
    sltiu $v0, $v0, 0x6
    bne $v0, $zero, 5f
     addiu $s0, $s0, 0x1
    slt $v0, $s0, $a1
    bne $v0, $zero, 4b
     addiu $v1, $v1, 0xBE8
    j 9f
     addu $s0, $zero, $zero
5:
    lbu $a0, 0x5C($a0)
    jal CourseThirdRecord
     nop
    addiu $v0, $v0, 0xC0
    jal RandomNext
     sw $v0, 0x20($s1)
    andi $v0, $v0, 0xFF
    addiu $v0, $v0, -0x60
    sll $s0, $v0, 1
    addu $s0, $s0, $v0
    jal RandomNext
     addiu $s0, $s0, 0x6C0
    addu $a0, $s0, $zero
    andi $v0, $v0, 0xFF
    sll $v0, $v0, 12
    lui $a1, 0x10                        # 0x00100000
    jal CourseGunShotFire
     or $a1, $v0, $a1
    addiu $a0, $s1, 0x14
    jal SoundAt
     li $a1, 0x23
    lhu $v0, 0x3E($s1)
    li $v1, 0x18
    sh $v1, 0x3C($s1)
    addiu $v0, $v0, 0x1
6:
    j 8f
     sh $v0, 0x3E($s1)
7:
    lbu $v0, 0x76($a0)
    bne $v0, $zero, 9f
     nop
    lhu $v0, 0x3C($s1)
    addiu $v0, $v0, -0x1
    sh $v0, 0x3C($s1)
    sll $v0, $v0, 16
    bnel $v0, $zero, 10f
     addu $a0, $s0, $zero
    sh $zero, 0x3E($s1)
    jal CourseThirdRecord
     lbu $a0, 0x5C($a0)
    addiu $v0, $v0, 0xB0
    sw $v0, 0x20($s1)
    li $v0, 0x14
    sh $v0, 0x3C($s1)
8:
    addu $s0, $zero, $zero
9:
    addu $a0, $s0, $zero
10:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 10b
     addu $a0, $s0, $zero
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 940BBA60 CourseGunEnd
# WHAT IT DOES: Gives back the memory of the gun.
# HOW: Frees the shapes and the pictures.
# Entry: the task. Exit: nothing.
.section .text.CourseGunEnd, "ax", @progbits
.globl CourseGunEnd
CourseGunEnd:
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

# @routine 940BBA98 SnatchersAndGunMake
# WHAT IT DOES: Makes the five snatchers and the gun of course 6.
# HOW: Each snatcher is told the first of its two places.
# Entry: nothing. Exit: nothing.
.section .text.SnatchersAndGunMake, "ax", @progbits
.globl SnatchersAndGunMake
SnatchersAndGunMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    lui $s0, %hi(SnatcherStart)
    addiu $s0, $s0, %lo(SnatcherStart)
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0x32
    addu $v1, $v0, $zero
    bnel $v1, $zero, 1f
     sh $zero, 0xA6($v1)
1:
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x32
    addu $v1, $v0, $zero
    beq $v1, $zero, 2f
     li $v0, 0x2
    sh $v0, 0xA6($v1)
2:
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x32
    addu $v1, $v0, $zero
    beq $v1, $zero, 3f
     li $v0, 0x4
    sh $v0, 0xA6($v1)
3:
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x32
    addu $v1, $v0, $zero
    beq $v1, $zero, 4f
     li $v0, 0x6
    sh $v0, 0xA6($v1)
4:
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x32
    addu $v1, $v0, $zero
    beq $v1, $zero, 5f
     li $v0, 0x8
    sh $v0, 0xA6($v1)
5:
    lui $a0, %hi(CourseGunLoad)
    addiu $a0, $a0, %lo(CourseGunLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xC8
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
