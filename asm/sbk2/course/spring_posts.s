# Seven posts of one course that turn on the spot. One a rider runs into throws
# back all who are near, shoots up to twice its height and sinks back.

.set noreorder
.set noat
.set nomacro

# @routine 8A0BBC28 SpringPostSetUp
# WHAT IT DOES: Sets up a post.
# HOW: Takes its place from the table by its number and lifts it by 0x100000, its top by 0x180000 more.
# Entry: the post. Exit: nothing.
.section .text.SpringPostSetUp, "ax", @progbits
.globl SpringPostSetUp
SpringPostSetUp:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal CourseLoadPlainFile
     li $a0, 0x8
    li $a0, 0x8
    jal CourseLoadThirdFile
     sw $v0, 0x24($s0)
    lbu $v1, 0x7C($s0)
    addiu $a0, $s0, 0x14
    sw $v0, 0x28($s0)
    lui $v0, %hi(spring_post_places)
    addiu $v0, $v0, %lo(spring_post_places)
    li $a2, 0xC
    sw $zero, 0x2C($s0)
    sll $a1, $v1, 1
    addu $a1, $a1, $v1
    sll $a1, $a1, 2
    jal memcpy
     addu $a1, $a1, $v0
    addiu $a0, $s0, 0x3C
    lw $v1, 0x18($s0)
    lw $a2, 0x24($s0)
    lw $a3, 0x28($s0)
    addu $a1, $zero, $zero
    lui $v0, 0x10                        # 0x00100000
    sw $zero, 0x68($s0)
    addu $v1, $v1, $v0
    sw $v1, 0x18($s0)
    sw $a2, 0x60($s0)
    jal TurnY
     sw $a3, 0x64($s0)
    lw $v1, 0x14($s0)
    li $v0, 0x2000
    sh $v0, 0x78($s0)
    lw $v0, 0x18($s0)
    lw $a1, 0x1C($s0)
    lui $a0, %hi(SpringPostEnd)
    addiu $a0, $a0, %lo(SpringPostEnd)
    sw $v1, 0x50($s0)
    lui $v1, 0x18                        # 0x00180000
    addu $v0, $v0, $v1
    sw $v0, 0x54($s0)
    jal TaskSetEnd
     sw $a1, 0x58($s0)
    lui $a0, %hi(SpringPostRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(SpringPostRun)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8A0BBCFC SpringPostRun
# WHAT IT DOES: Runs a post and draws it in the four views.
# HOW: The first rider within 0x200000 sets it off: everyone within 0x500000 is pushed and it jumps to double height. It sinks by 0x800 a frame; both models have a lit look until it is at rest.
# Entry: the post. Exit: nothing.
.section .text.SpringPostRun, "ax", @progbits
.globl SpringPostRun
SpringPostRun:
    addiu $sp, $sp, -0x40
    sw $s2, 0x30($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x38($sp)
    sw $s3, 0x34($sp)
    sw $s1, 0x2C($sp)
    jal SceneMemory
     sw $s0, 0x28($sp)
    addu $s3, $v0, $zero
    lbu $v0, 0x5E($s3)
    blez $v0, 2f
     addu $s0, $zero, $zero
    addu $s1, $zero, $zero
1:
    lw $a2, 0x10($s3)
    addiu $a0, $s2, 0x14
    lui $a1, 0x20                        # 0x00200000
    jal TouchPushByBall
     addu $a2, $a2, $s1
    bne $v0, $zero, 2f
     nop
    lbu $v0, 0x5E($s3)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0xBE8
2:
    lbu $a0, 0x5E($s3)
    beq $s0, $a0, 5f
     li $v0, 0x2000
    lh $v1, 0x78($s2)
    bne $v1, $v0, 5f
     nop
    beq $a0, $zero, 4f
     addu $s0, $zero, $zero
    addu $s1, $zero, $zero
3:
    lw $a2, 0x10($s3)
    addiu $a0, $s2, 0x14
    lui $a1, 0x50                        # 0x00500000
    jal TouchPushByBall
     addu $a2, $a2, $s1
    lbu $v0, 0x5E($s3)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 3b
     addiu $s1, $s1, 0xBE8
4:
    li $v0, 0x4000
    sh $v0, 0x78($s2)
    addiu $a0, $s2, 0x14
    jal SoundAt
     li $a1, 0x4E
5:
    lhu $v0, 0x7A($s2)
    addu $a0, $s2, $zero
    addiu $v0, $v0, 0x100
    andi $a1, $v0, 0xFFFF
    jal TurnY
     sh $v0, 0x7A($s2)
    lh $v0, 0x78($s2)
    li $s0, 0x2000
    beq $v0, $s0, 7f
     addu $v1, $v0, $zero
    lbu $v0, 0x76($s3)
    bne $v0, $zero, 6f
     addiu $v0, $v1, -0x800
    sh $v0, 0x78($s2)
6:
    lh $a1, 0x78($s2)
    addu $a0, $s2, $zero
    li $a2, 0x2000
    jal TurnScale
     addu $a3, $a1, $zero
    lh $v0, 0x78($s2)
    bne $v0, $s0, 8f
     nop
7:
    jal CourseThirdRecord
     li $a0, 0x8
    li $a0, 0x8
    addiu $v0, $v0, 0xD0
    jal CourseThirdRecord
     sw $v0, 0x20($s2)
    j 9f
     addiu $v0, $v0, 0xE0
8:
    jal CourseThirdRecord
     li $a0, 0x8
    li $a0, 0x8
    addiu $v0, $v0, 0xC0
    jal CourseThirdRecord
     sw $v0, 0x20($s2)
    addiu $v0, $v0, 0xF0
9:
    sw $v0, 0x5C($s2)
    addu $s0, $zero, $zero
    addu $a0, $s0, $zero
10:
    jal SeenModelShow
     addu $a1, $s2, $zero
    addu $a0, $s0, $zero
    jal SeenModelShow
     addiu $a1, $s2, 0x3C
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 10b
     addu $a0, $s0, $zero
    lw $ra, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8A0BBEA0 SpringPostEnd
# WHAT IT DOES: Ends a post.
# HOW: Gives the model's two files back.
# Entry: the task. Exit: nothing.
.section .text.SpringPostEnd, "ax", @progbits
.globl SpringPostEnd
SpringPostEnd:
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

# @routine 8A0BBED8 SpringPostsMake
# WHAT IT DOES: Makes the seven posts.
# HOW: One task for each, with its number.
# Entry: nothing. Exit: nothing.
.section .text.SpringPostsMake, "ax", @progbits
.globl SpringPostsMake
SpringPostsMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $zero, $zero
    sw $ra, 0x14($sp)
1:
    lui $a0, %hi(SpringPostSetUp)
    addiu $a0, $a0, %lo(SpringPostSetUp)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x32
    bnel $v0, $zero, 2f
     sb $s0, 0x7C($v0)
2:
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x7
    bne $v0, $zero, 1b
     nop
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
