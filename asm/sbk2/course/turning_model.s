# A model that turns round and round at one place of the shooting course.

.set noreorder
.set noat
.set nomacro

# @routine 890BBA90 TurningModelSetUp
# WHAT IT DOES: Sets up the turning model.
# HOW: Its files are those of course 13; it stands at a fixed place.
# Entry: the task. Exit: nothing.
.section .text.TurningModelSetUp, "ax", @progbits
.globl TurningModelSetUp
TurningModelSetUp:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $a0, 0x5C($v0)
    jal CourseThirdRecord
     nop
    li $a0, 0xD
    addiu $v0, $v0, 0x90
    jal CourseLoadPlainFile
     sw $v0, 0x20($s0)
    li $a0, 0xD
    jal CourseLoadThirdFile
     sw $v0, 0x24($s0)
    lui $a0, %hi(TurningModelEnd)
    addiu $a0, $a0, %lo(TurningModelEnd)
    sw $v0, 0x28($s0)
    lui $v0, 0x2599                      # 0x25990000
    sw $v0, 0x14($s0)
    lui $v0, 0x1A2B                      # 0x1A2B0000
    sw $v0, 0x18($s0)
    lui $v0, 0xF7A3                      # 0xF7A30000
    sw $zero, 0x2C($s0)
    jal TaskSetEnd
     sw $v0, 0x1C($s0)
    lui $a0, %hi(TurningModelRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TurningModelRun)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 890BBB14 TurningModelRun
# WHAT IT DOES: Turns the model and draws it in the four views.
# HOW: 0x20 a frame, a full turn in 256 frames, also while the race is paused.
# Entry: the task. Exit: nothing.
.section .text.TurningModelRun, "ax", @progbits
.globl TurningModelRun
TurningModelRun:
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

# @routine 890BBB70 TurningModelEnd
# WHAT IT DOES: Ends the turning model.
# HOW: Gives the model's two files back.
# Entry: the task. Exit: nothing.
.section .text.TurningModelEnd, "ax", @progbits
.globl TurningModelEnd
TurningModelEnd:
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
