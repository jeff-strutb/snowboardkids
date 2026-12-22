# The thin frame of a window: four filled rectangles. Part of a set of window
# routines that nothing is known to load.

.set noreorder
.set noat
.set nomacro

# @routine 950BAF10 WindowBorderMake
# WHAT IT DOES: Makes a window with a frame.
# HOW: Fills in the window's record and starts the task that draws the frame. Without a free task the record stays
#   as it was.
# Entry: the record, the view, place, size and colour. Exit: nothing.
.section .text.WindowBorderMake, "ax", @progbits
.globl WindowBorderMake
WindowBorderMake:
    addiu $sp, $sp, -0x48
    sw $s3, 0x2C($sp)
    lhu $s3, 0x5A($sp)
    sw $s4, 0x30($sp)
    lhu $s4, 0x5E($sp)
    sw $s6, 0x38($sp)
    lbu $s6, 0x63($sp)
    sw $s7, 0x3C($sp)
    lbu $s7, 0x67($sp)
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $s2, 0x28($sp)
    addu $s2, $a2, $zero
    sw $s5, 0x34($sp)
    addu $s5, $a3, $zero
    lui $a0, %hi(WindowBorderStart)
    addiu $a0, $a0, %lo(WindowBorderStart)
    sw $a1, 0x1C($sp)
    addu $a1, $zero, $zero
    sw $fp, 0x40($sp)
    lbu $fp, 0x6B($sp)
    addu $a2, $zero, $zero
    li $a3, 0x64
    sw $ra, 0x44($sp)
    jal TaskStart
     sw $s0, 0x20($sp)
    addu $s0, $v0, $zero
    beq $s0, $zero, 1f
     addu $a0, $s1, $zero
    sll $a1, $s2, 16
    sra $a1, $a1, 16
    sll $a2, $s5, 16
    sra $a2, $a2, 16
    addu $a3, $s3, $zero
    jal WindowBorderSetPlace
     sw $s4, 0x10($sp)
    addu $a0, $s1, $zero
    addu $a1, $s6, $zero
    addu $a2, $s7, $zero
    jal WindowBorderSetColour
     addu $a3, $fp, $zero
    sw $s1, 0x0($s0)
    lw $v1, 0x1C($sp)
    sw $v1, 0x4($s0)
1:
    lw $ra, 0x44($sp)
    lw $fp, 0x40($sp)
    lw $s7, 0x3C($sp)
    lw $s6, 0x38($sp)
    lw $s5, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 950BAFF0 WindowBorderSetPlace
# WHAT IT DOES: Sets place and size of a window.
# HOW: Four stores.
# Entry: the window, its place and size. Exit: nothing.
.section .text.WindowBorderSetPlace, "ax", @progbits
.globl WindowBorderSetPlace
WindowBorderSetPlace:
    lhu $v0, 0x12($sp)
    sh $a1, 0x0($a0)
    sh $a2, 0x2($a0)
    sh $a3, 0x4($a0)
    jr $ra
     sh $v0, 0x6($a0)

# @routine 950BB008 WindowBorderSetCorners
# WHAT IT DOES: Sets a window by its corners. Nothing is known to reach it.
# HOW: The size is the difference.
# Entry: the window, its left, top, right and bottom. Exit: nothing.
.section .text.WindowBorderSetCorners, "ax", @progbits
.globl WindowBorderSetCorners
WindowBorderSetCorners:
    lw $v0, 0x10($sp)
    subu $a3, $a3, $a1
    sh $a1, 0x0($a0)
    sh $a2, 0x2($a0)
    sh $a3, 0x4($a0)
    subu $v0, $v0, $a2
    jr $ra
     sh $v0, 0x6($a0)

# @routine 950BB028 WindowBorderSetColour
# WHAT IT DOES: Sets the colour of a window's frame.
# HOW: Three stores.
# Entry: the window, red, green and blue. Exit: nothing.
.section .text.WindowBorderSetColour, "ax", @progbits
.globl WindowBorderSetColour
WindowBorderSetColour:
    sb $a1, 0x8($a0)
    sb $a2, 0x9($a0)
    jr $ra
     sb $a3, 0xA($a0)

# @routine 950BB038 WindowBorderShow
# WHAT IT DOES: Shows a window's frame. Nothing is known to reach it.
# HOW: State 0.
# Entry: the window. Exit: nothing.
.section .text.WindowBorderShow, "ax", @progbits
.globl WindowBorderShow
WindowBorderShow:
    jr $ra
     sb $zero, 0xB($a0)

# @routine 950BB040 WindowBorderHide
# WHAT IT DOES: Hides a window's frame. Nothing is known to reach it.
# HOW: State 1.
# Entry: the window. Exit: nothing.
.section .text.WindowBorderHide, "ax", @progbits
.globl WindowBorderHide
WindowBorderHide:
    li $v0, 0x1
    jr $ra
     sb $v0, 0xB($a0)

# @routine 950BB04C WindowBorderThirdState
# WHAT IT DOES: Puts a window in its third state. Nothing is known to reach it.
# HOW: State 2 is drawn like state 0.
# Entry: the window. Exit: nothing.
.section .text.WindowBorderThirdState, "ax", @progbits
.globl WindowBorderThirdState
WindowBorderThirdState:
    li $v0, 0x2
    jr $ra
     sb $v0, 0xB($a0)

# @routine 950BB058 WindowBorderStart
# WHAT IT DOES: Starts the task of a frame.
# HOW: Goes over to drawing in the next frame.
# Entry: the task. Exit: nothing.
.section .text.WindowBorderStart, "ax", @progbits
.globl WindowBorderStart
WindowBorderStart:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(WindowBorderEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(WindowBorderEnd)
    lui $a0, %hi(WindowBorderDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(WindowBorderDraw)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 950BB084 WindowBorderDraw
# WHAT IT DOES: Draws the frame of a window.
# HOW: Each side is a rectangle one dot thick. They are set out anew each frame from the window's record.
# Entry: the task. Exit: nothing.
.section .text.WindowBorderDraw, "ax", @progbits
.globl WindowBorderDraw
WindowBorderDraw:
    addiu $sp, $sp, -0x28
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x24($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s0, 0x10($sp)
    lw $s2, 0x0($s1)
    lbu $v1, 0xB($s2)
    li $v0, 0x1
    beq $v1, $v0, 2f
     li $a0, 0x1
    lhu $v0, 0x0($s2)
    sh $v0, 0x8($s1)
    lhu $v0, 0x2($s2)
    sh $v0, 0xA($s1)
    lhu $v0, 0x4($s2)
    sh $a0, 0xE($s1)
    addiu $v0, $v0, -0x1
    sh $v0, 0xC($s1)
    lhu $v0, 0x0($s2)
    lhu $v1, 0x4($s2)
    addu $v0, $v0, $v1
    addiu $v0, $v0, -0x1
    sh $v0, 0x14($s1)
    lhu $v0, 0x2($s2)
    sh $a0, 0x18($s1)
    sh $v0, 0x16($s1)
    lhu $v0, 0x6($s2)
    addiu $v0, $v0, -0x1
    sh $v0, 0x1A($s1)
    lhu $v0, 0x0($s2)
    sh $v0, 0x20($s1)
    lhu $v0, 0x2($s2)
    lhu $v1, 0x6($s2)
    addu $v0, $v0, $v1
    addiu $v0, $v0, -0x1
    sh $v0, 0x22($s1)
    lhu $v0, 0x4($s2)
    sh $a0, 0x26($s1)
    addiu $v0, $v0, -0x1
    sh $v0, 0x24($s1)
    lhu $v0, 0x0($s2)
    sh $v0, 0x2C($s1)
    lhu $v0, 0x2($s2)
    addu $s4, $zero, $zero
    sh $a0, 0x30($s1)
    sh $v0, 0x2E($s1)
    lhu $v0, 0x6($s2)
    li $s3, 0x8
    addu $s0, $s1, $zero
    addiu $v0, $v0, -0x1
    sh $v0, 0x32($s1)
1:
    lbu $v0, 0x8($s2)
    sb $v0, 0x10($s0)
    lbu $v0, 0x9($s2)
    sb $v0, 0x11($s0)
    lbu $v0, 0xA($s2)
    addu $a3, $s1, $s3
    addiu $s3, $s3, 0xC
    sb $zero, 0x13($s0)
    sb $v0, 0x12($s0)
    lw $v0, 0x4($s1)
    addiu $s4, $s4, 0x1
    li $a1, 0x7
    lhu $a0, 0x16($v0)
    lui $a2, %hi(RectFill)
    addiu $a2, $a2, %lo(RectFill)
    jal DrawAdd
     addiu $s0, $s0, 0xC
    slti $v0, $s4, 0x4
    bne $v0, $zero, 1b
     nop
2:
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 950BB1CC WindowBorderEnd
# WHAT IT DOES: Does nothing when the task of a frame ends.
# HOW: It has no memory of its own.
# Entry: the task. Exit: nothing.
.section .text.WindowBorderEnd, "ax", @progbits
.globl WindowBorderEnd
WindowBorderEnd:
    jr $ra
     nop
