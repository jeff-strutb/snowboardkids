# The iris: a view that is black but for an opening in a shape of its own. The
# shape is drawn as a model into the depth buffer, then black is laid over the
# view at a depth at which only the outside takes it. The opening can grow,
# shrink and move, and one of the two shapes turns.

.set noreorder
.set noat
.set nomacro

# @routine 8000BFA0 IrisShapeBegin
# WHAT IT DOES: Turns the drawing to the depth buffer, for the shape.
# HOW: Makes it the colour image.
# Entry: nothing. Exit: nothing.
.section .text.IrisShapeBegin, "ax", @progbits
.globl IrisShapeBegin
IrisShapeBegin:
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $a0, 0xFF10                      # 0xFF10013F
    ori $a0, $a0, 0x13F
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, %hi(depth_buffer)
    addiu $v0, $v0, %lo(depth_buffer)
    sw $a0, 0x0($v1)
    jr $ra
     sw $v0, 0x4($v1)

# @routine 8000BFD0 IrisBlackDraw
# WHAT IT DOES: Turns the drawing back to the picture and blackens what lies outside of the shape.
# HOW: A black rectangle over the view with one depth for all of it.
# Entry: the task's work. Exit: nothing.
.section .text.IrisBlackDraw, "ax", @progbits
.globl IrisBlackDraw
IrisBlackDraw:
    lw $a2, 0x0($a0)
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $a0, %hi(framebuffer_now)
    lw $a0, %lo(framebuffer_now)($a0)
    lui $v0, 0xFF10                      # 0xFF10013F
    ori $v0, $v0, 0x13F
    sll $v1, $a0, 2
    addu $v1, $v1, $a0
    sw $v0, 0x0($a1)
    sll $v0, $v1, 4
    subu $v0, $v0, $v1
    sll $v0, $v0, 11
    lui $v1, %hi(framebuffers)
    addiu $v1, $v1, %lo(framebuffers)
    addu $v0, $v0, $v1
    sw $v0, 0x4($a1)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x8($a1)
    lui $v0, %hi(iris_black_setup_list)
    addiu $v0, $v0, %lo(iris_black_setup_list)
    sw $v0, 0xC($a1)
    lh $v0, 0xB0($a2)
    lui $at, 0x4080                      # 4f
    mtc1 $at, $f4
    mtc1 $v0, $f0
    nop
    cvt.s.w $f0, $f0
    mul.s $f0, $f0, $f4
    lh $v0, 0xB2($a2)
    mtc1 $v0, $f2
    nop
    cvt.s.w $f2, $f2
    mul.s $f2, $f2, $f4
    lui $t0, 0xE200                      # 0xE2001D00
    ori $t0, $t0, 0x1D00
    trunc.w.s $f6, $f0
    mfc1 $v0, $f6
    nop
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    trunc.w.s $f0, $f2
    mfc1 $v1, $f0
    nop
    andi $v1, $v1, 0xFFF
    lui $a0, 0xED00                      # 0xED000000
    or $v1, $v1, $a0
    or $v0, $v0, $v1
    sw $v0, 0x10($a1)
    lh $v1, 0xB4($a2)
    lh $a0, 0xB6($a2)
    lui $a3, 0x400                       # 0x04000000
    lui $v0, 0xFA00                      # 0xFA000000
    sw $v0, 0x18($a1)
    li $v0, 0xFF
    mtc1 $v1, $f2
    nop
    cvt.s.w $f2, $f2
    mul.s $f2, $f2, $f4
    sw $v0, 0x1C($a1)
    lui $v0, 0xEE00                      # 0xEE000000
    sw $v0, 0x20($a1)
    lui $v0, 0xFFFC                      # 0xFFFC0000
    sw $v0, 0x24($a1)
    mtc1 $a0, $f0
    nop
    cvt.s.w $f0, $f0
    mul.s $f0, $f0, $f4
    li $v0, 0x4
    sw $t0, 0x28($a1)
    sw $v0, 0x2C($a1)
    trunc.w.s $f4, $f2
    mfc1 $v0, $f4
    nop
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    trunc.w.s $f2, $f0
    mfc1 $v1, $f2
    nop
    andi $v1, $v1, 0xFFF
    or $v0, $v0, $v1
    sw $v0, 0x14($a1)
    lh $v1, 0xB4($a2)
    lh $v0, 0xB6($a2)
    lui $a0, 0xE400                      # 0xE4000000
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    sll $v0, $v0, 2
    andi $v0, $v0, 0xFFF
    or $v0, $v0, $a0
    or $v1, $v1, $v0
    sw $v1, 0x30($a1)
    lh $v1, 0xB0($a2)
    ori $a3, $a3, 0x400
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x38
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x40
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lh $v0, 0xB2($a2)
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    sll $v0, $v0, 2
    andi $v0, $v0, 0xFFF
    or $v1, $v1, $v0
    lui $v0, 0xE100                      # 0xE1000000
    sw $v1, 0x34($a1)
    sw $v0, 0x38($a1)
    addiu $v0, $a1, 0x48
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF100                      # 0xF1000000
    sw $v0, 0x40($a1)
    addiu $v0, $a1, 0x50
    sw $zero, 0x3C($a1)
    sw $a3, 0x44($a1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $t0, 0x48($a1)
    jr $ra
     sw $zero, 0x4C($a1)

# @routine 8000C208 IrisAddBlack
# WHAT IT DOES: Has the black laid over the view in this frame.
# HOW: Puts IrisBlackDraw on the view's list, last.
# Entry: the task's work. Exit: nothing.
.section .text.IrisAddBlack, "ax", @progbits
.globl IrisAddBlack
IrisAddBlack:
    addiu $sp, $sp, -0x18
    addu $a3, $a0, $zero
    sw $ra, 0x10($sp)
    lw $v0, 0x0($a3)
    lhu $a0, 0x16($v0)
    lui $a2, %hi(IrisBlackDraw)
    addiu $a2, $a2, %lo(IrisBlackDraw)
    jal DrawAdd
     li $a1, 0x7
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000C238 IrisAddShape
# WHAT IT DOES: Has the shape drawn into the depth buffer in this frame.
# HOW: Puts IrisShapeBegin on the view's list, first.
# Entry: the task's work. Exit: nothing.
.section .text.IrisAddShape, "ax", @progbits
.globl IrisAddShape
IrisAddShape:
    addiu $sp, $sp, -0x18
    addu $a3, $a0, $zero
    sw $ra, 0x10($sp)
    lw $v0, 0x0($a3)
    lhu $a0, 0x16($v0)
    lui $a2, %hi(IrisShapeBegin)
    addiu $a2, $a2, %lo(IrisShapeBegin)
    jal DrawAdd
     addu $a1, $zero, $zero
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000C268 IrisTurnOn
# WHAT IT DOES: Turns the iris on.
# HOW: Sets its mark.
# Entry: the iris. Exit: nothing.
.section .text.IrisTurnOn, "ax", @progbits
.globl IrisTurnOn
IrisTurnOn:
    lw $v0, 0x210($a0)
    ori $v0, $v0, 0x1
    jr $ra
     sw $v0, 0x210($a0)

# @routine 8000C278 IrisTurnOff
# WHAT IT DOES: Turns the iris off.
# HOW: Clears its mark.
# Entry: the iris. Exit: nothing.
.section .text.IrisTurnOff, "ax", @progbits
.globl IrisTurnOff
IrisTurnOff:
    lw $v0, 0x210($a0)
    li $v1, -0x2
    and $v0, $v0, $v1
    jr $ra
     sw $v0, 0x210($a0)

# @routine 8000C28C IrisSetPlace
# WHAT IT DOES: Puts the opening at a place. Nothing is known to reach it.
# HOW: Copies the place.
# Entry: the iris, the place. Exit: nothing.
.section .text.IrisSetPlace, "ax", @progbits
.globl IrisSetPlace
IrisSetPlace:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    addiu $a0, $a0, 0x1E4
    jal memcpy
     li $a2, 0xC
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000C2AC IrisSetSize
# WHAT IT DOES: Sets the opening's size. Nothing is known to reach it.
# HOW: Stores it.
# Entry: the iris, the size. Exit: nothing.
.section .text.IrisSetSize, "ax", @progbits
.globl IrisSetSize
IrisSetSize:
    jr $ra
     sw $a1, 0x204($a0)

# @routine 8000C2B4 IrisSetShape
# WHAT IT DOES: Chooses the opening's shape.
# HOW: Stores it.
# Entry: the iris, the shape. Exit: nothing.
.section .text.IrisSetShape, "ax", @progbits
.globl IrisSetShape
IrisSetShape:
    jr $ra
     sb $a1, 0x218($a0)

# @routine 8000C2BC IrisSetColor
# WHAT IT DOES: Sets a colour with the iris; its drawing does not use it.
# HOW: Stores the three parts.
# Entry: the iris, red, green, blue. Exit: nothing.
.section .text.IrisSetColor, "ax", @progbits
.globl IrisSetColor
IrisSetColor:
    sb $a1, 0x214($a0)
    sb $a2, 0x215($a0)
    jr $ra
     sb $a3, 0x216($a0)

# @routine 8000C2CC IrisSizeTo
# WHAT IT DOES: Lets the opening come to a size in a time.
# HOW: Works out the step for a frame; in no time it is there at once.
# Entry: the iris, the size, the frames. Exit: nothing.
.section .text.IrisSizeTo, "ax", @progbits
.globl IrisSizeTo
IrisSizeTo:
    addu $a3, $a2, $zero
    sll $a2, $a2, 16
    sra $a2, $a2, 16
    bne $a2, $zero, 1f
     nop
    sh $zero, 0x20C($a0)
    sw $zero, 0x208($a0)
    j 4f
     sw $a1, 0x204($a0)
1:
    lw $v0, 0x204($a0)
    subu $v0, $a1, $v0
    div $zero, $v0, $a2
    bne $a2, $zero, 2f
     nop
    break 7
2:
    li $at, -0x1
    bne $a2, $at, 3f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 3f
     nop
    break 6
3:
    mflo $v0
    sh $a3, 0x20C($a0)
    sw $v0, 0x208($a0)
4:
    jr $ra
     nop

# @routine 8000C334 IrisMoveTo
# WHAT IT DOES: Lets the opening come to a place in a time.
# HOW: Works out the steps for a frame; in no time it is there at once.
# Entry: the iris, the place, the frames. Exit: nothing.
.section .text.IrisMoveTo, "ax", @progbits
.globl IrisMoveTo
IrisMoveTo:
    addu $v0, $a2, $zero
    sll $a2, $a2, 16
    sra $a2, $a2, 16
    bnel $a2, $zero, 1f
     sh $v0, 0x1FC($a0)
    sh $zero, 0x1FC($a0)
    sh $zero, 0x1FE($a0)
    sh $zero, 0x200($a0)
    sw $zero, 0x1F0($a0)
    sw $zero, 0x1F4($a0)
    sw $zero, 0x1F8($a0)
    lw $v0, 0x0($a1)
    sw $v0, 0x1E4($a0)
    lw $v0, 0x4($a1)
    sw $v0, 0x1E8($a0)
    lw $v0, 0x8($a1)
    j 8f
     sw $v0, 0x1EC($a0)
1:
    sh $v0, 0x1FE($a0)
    sh $v0, 0x200($a0)
    lw $v0, 0x0($a1)
    lw $v1, 0x1E4($a0)
    subu $v0, $v0, $v1
    div $zero, $v0, $a2
    bne $a2, $zero, 2f
     nop
    break 7
2:
    li $at, -0x1
    bne $a2, $at, 3f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 3f
     nop
    break 6
3:
    mflo $v0
    lw $v1, 0x1E8($a0)
    sw $v0, 0x1F0($a0)
    lw $v0, 0x4($a1)
    subu $v0, $v0, $v1
    div $zero, $v0, $a2
    bne $a2, $zero, 4f
     nop
    break 7
4:
    li $at, -0x1
    bne $a2, $at, 5f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 5f
     nop
    break 6
5:
    mflo $v0
    lw $v1, 0x1EC($a0)
    sw $v0, 0x1F4($a0)
    lw $v0, 0x8($a1)
    subu $v0, $v0, $v1
    div $zero, $v0, $a2
    bne $a2, $zero, 6f
     nop
    break 7
6:
    li $at, -0x1
    bne $a2, $at, 7f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 7f
     nop
    break 6
7:
    mflo $v0
    sw $v0, 0x1F8($a0)
8:
    jr $ra
     nop

# @routine 8000C440 IrisOpen
# WHAT IT DOES: Opens the iris's view and starts its task.
# HOW: The view covers the whole screen, with one light from the front above. The iris is off at first.
# Entry: the iris, the view's number and priority, its id, the shape, the task's kind and id. Exit: nothing.
.section .text.IrisOpen, "ax", @progbits
.globl IrisOpen
IrisOpen:
    addiu $sp, $sp, -0x58
    sw $s4, 0x50($sp)
    addu $s4, $a0, $zero
    sw $s3, 0x4C($sp)
    lbu $s3, 0x6B($sp)
    andi $v0, $a1, 0xFFFF
    addu $a1, $zero, $zero
    sw $s1, 0x44($sp)
    lhu $s1, 0x6E($sp)
    andi $v1, $a2, 0xFF
    addu $a2, $v0, $zero
    sw $s0, 0x40($sp)
    addu $s0, $a3, $zero
    sw $s2, 0x48($sp)
    lhu $s2, 0x72($sp)
    addu $a3, $v1, $zero
    li $v0, 0x1
    sw $ra, 0x54($sp)
    jal ViewAdd
     sw $v0, 0x10($sp)
    lui $at, 0x3F80                      # 1f
    mtc1 $at, $f0
    nop
    mfc1 $a1, $f0
    addu $a0, $s4, $zero
    jal ViewSetScale
     addu $a2, $a1, $zero
    addu $a0, $s4, $zero
    jal ViewSetGroup
     andi $a1, $s0, 0xFFFF
    addu $a0, $s4, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, -0xA0
    li $v0, -0x78
    sw $v0, 0x10($sp)
    li $v0, 0x9F
    sw $v0, 0x14($sp)
    li $v0, 0x77
    jal ViewSetPlace
     sw $v0, 0x18($sp)
    lui $a1, 0x4220                      # 0x42200000
    lui $a2, 0x3FAA                      # 0x3FAAAAAB
    ori $a2, $a2, 0xAAAB
    lui $a3, 0x4120                      # 0x41200000
    lui $at, 0x461C                      # 0x461C4000
    ori $at, $at, 0x4000
    mtc1 $at, $f0
    addu $a0, $s4, $zero
    jal ViewSetLens
     swc1 $f0, 0x10($sp)
    lhu $a0, 0xDA($s4)
    li $a1, 0x1
    addiu $a2, $s4, 0x1D8
    addiu $a3, $s4, 0x1E0
    li $v0, 0x7F
    sb $zero, 0x1DC($s4)
    sb $v0, 0x1DD($s4)
    sb $v0, 0x1DE($s4)
    sb $zero, 0x1D8($s4)
    sb $zero, 0x1D9($s4)
    sb $zero, 0x1DA($s4)
    sb $zero, 0x1E0($s4)
    sb $zero, 0x1E1($s4)
    jal ViewGroupSetLights
     sb $zero, 0x1E2($s4)
    lui $a0, %hi(IrisLoad)
    addiu $a0, $a0, %lo(IrisLoad)
    andi $a1, $s1, 0xFF
    andi $a2, $s2, 0xFF
    addu $a3, $zero, $zero
    sw $zero, 0x210($s4)
    jal TaskStart
     sb $s3, 0x218($s4)
    bnel $v0, $zero, 1f
     sw $s4, 0x0($v0)
1:
    lw $ra, 0x54($sp)
    lw $s4, 0x50($sp)
    lw $s3, 0x4C($sp)
    lw $s2, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 8000C590 IrisClose
# WHAT IT DOES: Closes the iris's view.
# HOW: Hands it on.
# Entry: the iris. Exit: nothing.
.section .text.IrisClose, "ax", @progbits
.globl IrisClose
IrisClose:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal ViewRemove
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000C5AC IrisLoad
# WHAT IT DOES: Loads the two shapes.
# HOW: The opening is at full size and at rest.
# Entry: the task's work. Exit: nothing.
.section .text.IrisLoad, "ax", @progbits
.globl IrisLoad
IrisLoad:
    addiu $sp, $sp, -0x28
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x24($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    lw $v1, 0x0($s0)
    lui $v0, 0x1                         # 0x00010000
    sw $zero, 0x30($s0)
    sw $zero, 0x2C($s0)
    sw $zero, 0x28($s0)
    sw $zero, 0x6C($s0)
    sw $zero, 0x68($s0)
    sw $zero, 0x64($s0)
    sw $v0, 0x204($v1)
    lw $v0, 0x0($s0)
    addiu $s3, $s0, 0x4
    sw $zero, 0x208($v0)
    lw $v0, 0x0($s0)
    addu $a0, $s3, $zero
    lui $s1, %hi(identity_matrix)
    addiu $s1, $s1, %lo(identity_matrix)
    sh $zero, 0x20C($v0)
    lw $v0, 0x0($s0)
    addu $a1, $s1, $zero
    li $a2, 0x20
    jal memcpy
     sh $zero, 0x20E($v0)
    addiu $s4, $s0, 0x40
    addu $a0, $s4, $zero
    addu $a1, $s1, $zero
    jal memcpy
     li $a2, 0x20
    lw $v0, 0x0($s0)
    sh $zero, 0x200($v0)
    sh $zero, 0x1FE($v0)
    sh $zero, 0x1FC($v0)
    lw $v0, 0x0($s0)
    lui $s1, %hi(iris_files)
    addiu $s1, $s1, %lo(iris_files)
    sw $zero, 0x1F8($v0)
    sw $zero, 0x1F4($v0)
    sw $zero, 0x1F0($v0)
    lw $a0, 0x0($s1)
    lui $a1, %hi(iris_files+0x4)
    lw $a1, %lo(iris_files+0x4)($a1)
    jal LoadPlain
     li $s2, 0x2000
    sw $v0, 0x28($s0)
    lui $a0, %hi(iris_files+0x8)
    lw $a0, %lo(iris_files+0x8)($a0)
    lui $a1, %hi(iris_files+0xC)
    lw $a1, %lo(iris_files+0xC)($a1)
    lui $a2, %hi(iris_files+0x10)
    jal LoadPacked
     lhu $a2, %lo(iris_files+0x10)($a2)
    sw $v0, 0x2C($s0)
    sw $zero, 0x30($s0)
    lui $v0, %hi(iris_files+0x14)
    lw $v0, %lo(iris_files+0x14)($v0)
    lw $v1, 0x0($s0)
    sw $v0, 0x24($s0)
    lw $v0, 0x204($v1)
    sra $v0, $v0, 8
    mult $v0, $s2
    addu $a0, $s3, $zero
    mfhi $t0
    mflo $t1
    srl $v1, $t1, 8
    sll $a1, $t0, 24
    or $v1, $v1, $a1
    sra $v0, $t0, 8
    sll $a1, $v1, 16
    sra $a1, $a1, 16
    addu $a2, $a1, $zero
    jal TurnScale
     addu $a3, $a1, $zero
    lw $a0, 0x18($s1)
    lui $a1, %hi(iris_files+0x1C)
    jal LoadPlain
     lw $a1, %lo(iris_files+0x1C)($a1)
    sw $v0, 0x64($s0)
    lui $a0, %hi(iris_files+0x20)
    lw $a0, %lo(iris_files+0x20)($a0)
    lui $a1, %hi(iris_files+0x24)
    lw $a1, %lo(iris_files+0x24)($a1)
    lui $a2, %hi(iris_files+0x28)
    jal LoadPacked
     lhu $a2, %lo(iris_files+0x28)($a2)
    sw $v0, 0x68($s0)
    sw $zero, 0x6C($s0)
    lui $v0, %hi(iris_files+0x2C)
    lw $v0, %lo(iris_files+0x2C)($v0)
    lw $v1, 0x0($s0)
    sw $v0, 0x60($s0)
    lw $v0, 0x204($v1)
    sra $v0, $v0, 8
    mult $v0, $s2
    addu $a0, $s4, $zero
    mfhi $t0
    mflo $t1
    srl $v1, $t1, 8
    sll $a1, $t0, 24
    or $v1, $v1, $a1
    sra $v0, $t0, 8
    sll $a1, $v1, 16
    sra $a1, $a1, 16
    addu $a2, $a1, $zero
    jal TurnScale
     addu $a3, $a1, $zero
    lui $a0, %hi(IrisEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(IrisEnd)
    lui $a0, %hi(IrisUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(IrisUpdate)
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8000C7A4 IrisUpdate
# WHAT IT DOES: Draws the iris and moves it on.
# HOW: The shape stands as the view's camera does, so that it is seen from the front. The second one turns, but only while
#   its size changes. The size and each part of the place have a time of their own. While the iris is off its size is set back.
# Entry: the task's work. Exit: nothing.
.section .text.IrisUpdate, "ax", @progbits
.globl IrisUpdate
IrisUpdate:
    addiu $sp, $sp, -0x68
    sw $s1, 0x54($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x60($sp)
    sw $s3, 0x5C($sp)
    sw $s2, 0x58($sp)
    sw $s0, 0x50($sp)
    lw $v1, 0x0($s1)
    lw $v0, 0x210($v1)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 7f
     addiu $s3, $sp, 0x10
    addu $a0, $s3, $zero
    lui $s0, %hi(identity_matrix)
    addiu $s0, $s0, %lo(identity_matrix)
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0x20
    addiu $s2, $sp, 0x30
    addu $a0, $s2, $zero
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0x20
    lw $a0, 0x0($s1)
    jal ViewClearDepth
     nop
    jal IrisAddBlack
     addu $a0, $s1, $zero
    lw $v1, 0x0($s1)
    lb $a0, 0x218($v1)
    beq $a0, $zero, 1f
     li $v0, 0x1
    beq $a0, $v0, 2f
     nop
    j 3f
     nop
1:
    sh $zero, 0x20E($v1)
    lw $a1, 0x0($s1)
    addiu $s0, $s1, 0x4
    addu $a0, $s0, $zero
    li $a2, 0x20
    jal memcpy
     addiu $a1, $a1, 0x120
    lw $a1, 0x0($s1)
    addiu $a0, $s1, 0x18
    li $a2, 0xC
    jal memcpy
     addiu $a1, $a1, 0x1E4
    lw $v0, 0x0($s1)
    lw $v0, 0x204($v0)
    li $v1, 0x2000
    sra $v0, $v0, 8
    mult $v0, $v1
    addu $a0, $s0, $zero
    mfhi $t0
    mflo $t1
    srl $v1, $t1, 8
    sll $a1, $t0, 24
    or $v1, $v1, $a1
    sra $v0, $t0, 8
    sll $a1, $v1, 16
    sra $a1, $a1, 16
    addu $a2, $a1, $zero
    jal TurnScale
     addu $a3, $a1, $zero
    lw $v0, 0x0($s1)
    lhu $a0, 0x16($v0)
    jal ModelShow
     addu $a1, $s0, $zero
    j 3f
     nop
2:
    lhu $a1, 0x20E($v1)
    jal TurnZ
     addu $a0, $s3, $zero
    lw $a1, 0x0($s1)
    addu $a0, $s2, $zero
    li $a2, 0x20
    jal memcpy
     addiu $a1, $a1, 0x120
    addu $a0, $s3, $zero
    addu $a1, $s2, $zero
    addiu $s0, $s1, 0x40
    jal XformJoin
     addu $a2, $s0, $zero
    lw $a1, 0x0($s1)
    addiu $a0, $s1, 0x54
    li $a2, 0xC
    jal memcpy
     addiu $a1, $a1, 0x1E4
    lw $v0, 0x0($s1)
    lw $v0, 0x204($v0)
    li $v1, 0x2000
    sra $v0, $v0, 8
    mult $v0, $v1
    addu $a0, $s0, $zero
    mfhi $t0
    mflo $t1
    srl $v1, $t1, 8
    sll $a1, $t0, 24
    or $v1, $v1, $a1
    sra $v0, $t0, 8
    sll $a1, $v1, 16
    sra $a1, $a1, 16
    addu $a2, $a1, $zero
    jal TurnScale
     addu $a3, $a1, $zero
    lw $v0, 0x0($s1)
    lhu $a0, 0x16($v0)
    jal ModelShow
     addu $a1, $s0, $zero
    lw $v1, 0x0($s1)
    lh $v0, 0x20C($v1)
    beq $v0, $zero, 3f
     nop
    lhu $v0, 0x20E($v1)
    addiu $v0, $v0, 0xB6
    sh $v0, 0x20E($v1)
3:
    jal IrisAddShape
     addu $a0, $s1, $zero
    lw $a0, 0x0($s1)
    lh $v0, 0x20C($a0)
    blez $v0, 4f
     nop
    lw $v0, 0x204($a0)
    lw $v1, 0x208($a0)
    addu $v0, $v0, $v1
    sw $v0, 0x204($a0)
    lw $v1, 0x0($s1)
    lhu $v0, 0x20C($v1)
    addiu $v0, $v0, -0x1
    sh $v0, 0x20C($v1)
    lw $a0, 0x0($s1)
4:
    lh $v0, 0x1FC($a0)
    blez $v0, 5f
     nop
    lw $v0, 0x1E4($a0)
    lw $v1, 0x1F0($a0)
    addu $v0, $v0, $v1
    sw $v0, 0x1E4($a0)
    lw $v1, 0x0($s1)
    lhu $v0, 0x1FC($v1)
    addiu $v0, $v0, -0x1
    sh $v0, 0x1FC($v1)
5:
    lw $a0, 0x0($s1)
    lh $v0, 0x1FE($a0)
    blez $v0, 6f
     nop
    lw $v0, 0x1E8($a0)
    lw $v1, 0x1F4($a0)
    addu $v0, $v0, $v1
    sw $v0, 0x1E8($a0)
    lw $v1, 0x0($s1)
    lhu $v0, 0x1FE($v1)
    addiu $v0, $v0, -0x1
    sh $v0, 0x1FE($v1)
    lw $a0, 0x0($s1)
6:
    lh $v0, 0x200($a0)
    blez $v0, 8f
     nop
    lw $v0, 0x1EC($a0)
    lw $v1, 0x1F8($a0)
    addu $v0, $v0, $v1
    sw $v0, 0x1EC($a0)
    lw $v1, 0x0($s1)
    lhu $v0, 0x200($v1)
    addiu $v0, $v0, -0x1
    j 8f
     sh $v0, 0x200($v1)
7:
    lui $v0, 0x1                         # 0x00010000
    sw $v0, 0x204($v1)
    lw $v0, 0x0($s1)
    sw $zero, 0x208($v0)
    lw $v0, 0x0($s1)
    sh $zero, 0x20C($v0)
    lw $v0, 0x0($s1)
    sh $zero, 0x20E($v0)
8:
    lw $ra, 0x60($sp)
    lw $s3, 0x5C($sp)
    lw $s2, 0x58($sp)
    lw $s1, 0x54($sp)
    lw $s0, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 8000CA80 IrisEnd
# WHAT IT DOES: Gives back the two shapes' files.
# HOW: From the last to the first.
# Entry: the task's work. Exit: nothing.
.section .text.IrisEnd, "ax", @progbits
.globl IrisEnd
IrisEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x30($s0)
    lw $a0, 0x2C($s0)
    jal BlockFree
     sw $v0, 0x30($s0)
    lw $a0, 0x28($s0)
    jal BlockFree
     sw $v0, 0x2C($s0)
    lw $a0, 0x6C($s0)
    jal BlockFree
     sw $v0, 0x28($s0)
    lw $a0, 0x68($s0)
    jal BlockFree
     sw $v0, 0x6C($s0)
    lw $a0, 0x64($s0)
    jal BlockFree
     sw $v0, 0x68($s0)
    sw $v0, 0x64($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
