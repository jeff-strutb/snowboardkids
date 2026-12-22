# A model that turns round in one place of course 12.

.set noreorder
.set noat
.set nomacro

# @routine 8E0BB2B0 WheelModelLoad
# WHAT IT DOES: Loads the turning model and puts it in its place.
# HOW: Its drawings follow the nine of the course itself. The course setup starts it when the course is number 12.
# Entry: the task. Exit: nothing.
.section .text.WheelModelLoad, "ax", @progbits
.globl WheelModelLoad
WheelModelLoad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $a0, 0x5C($v0)
    jal CourseThirdRecord
     nop
    li $a0, 0xC
    addiu $v0, $v0, 0x90
    jal CourseLoadPlainFile
     sw $v0, 0x20($s0)
    li $a0, 0xC
    jal CourseLoadThirdFile
     sw $v0, 0x24($s0)
    lui $a0, %hi(WheelModelEnd)
    addiu $a0, $a0, %lo(WheelModelEnd)
    sw $v0, 0x28($s0)
    lui $v0, 0x2599                      # 0x25990000
    sw $v0, 0x14($s0)
    lui $v0, 0x1A2B                      # 0x1A2B0000
    sw $v0, 0x18($s0)
    lui $v0, 0xF7A3                      # 0xF7A30000
    sw $zero, 0x2C($s0)
    jal TaskSetEnd
     sw $v0, 0x1C($s0)
    lui $a0, %hi(WheelModelRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(WheelModelRun)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8E0BB334 WheelModelRun
# WHAT IT DOES: Turns the model and draws it.
# HOW: A full turn takes 256 frames, also while the race is paused.
# Entry: the task. Exit: nothing.
.section .text.WheelModelRun, "ax", @progbits
.globl WheelModelRun
WheelModelRun:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s0, 0x10($sp)
    lhu $v0, 0x3C($s1)
    addu $s0, $zero, $zero
    addiu $v0, $v0, -0x20
    andi $a1, $v0, 0xFFFF
    jal TurnY
     sh $v0, 0x3C($s1)
    addu $a0, $s0, $zero
1:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 1b
     addu $a0, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8E0BB390 WheelModelEnd
# WHAT IT DOES: Gives back the memory of the turning model.
# HOW: Frees the shapes and the pictures.
# Entry: the task. Exit: nothing.
.section .text.WheelModelEnd, "ax", @progbits
.globl WheelModelEnd
WheelModelEnd:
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
