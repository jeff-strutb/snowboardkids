# The new design appears on a board in the paint shop: the old board is drawn
# in a view that closes from above and from below, with sparks at both edges.

.set noreorder
.set noat
.set nomacro

# @routine 80030C70 PaintRevealStart
# WHAT IT DOES: Makes the old board that is drawn over the new one, with a view of its own.
# HOW: The view is a band of the picture; the scene's memory gets its edges, for the sparks.
# Entry: the task. Exit: the shop's top and bottom.
.section .text.PaintRevealStart, "ax", @progbits
.globl PaintRevealStart
PaintRevealStart:
    addiu $sp, $sp, -0x98
    sw $s1, 0x84($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x94($sp)
    sw $s4, 0x90($sp)
    sw $s3, 0x8C($sp)
    sw $s2, 0x88($sp)
    jal SceneMemory
     sw $s0, 0x80($sp)
    li $a0, 0x1D8
    jal TaskGetBlock
     addu $s4, $v0, $zero
    addu $a0, $v0, $zero
    li $a1, 0x1
    li $a2, 0xB
    addu $a3, $zero, $zero
    jal MenuViewFullScreen
     sw $a0, 0x0($s1)
    li $v0, -0x34
    sh $v0, 0x60($s1)
    lhu $v1, 0x60($s1)
    li $v0, 0x34
    sh $v0, 0x62($s1)
    sh $v1, 0x780($s4)
    lhu $v0, 0x62($s1)
    sh $v0, 0x782($s4)
    lh $v1, 0x60($s1)
    li $v0, 0x97
    sw $v0, 0x14($sp)
    sw $v1, 0x10($sp)
    lh $v0, 0x62($s1)
    addu $a1, $zero, $zero
    sw $v0, 0x18($sp)
    lw $a0, 0x0($s1)
    addu $a2, $zero, $zero
    jal ViewSetPlace
     li $a3, -0x98
    addiu $a0, $sp, 0x20
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    lui $a3, 0x58                        # 0x00580000
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    jal XformOrbit
     sw $zero, 0x18($sp)
    lw $v0, 0x0($s1)
    lhu $a0, 0xDA($v0)
    jal ViewGroupSetCamera
     addiu $a1, $sp, 0x20
    addiu $s3, $s1, 0x40
    addu $a0, $s3, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    addiu $s2, $sp, 0x60
    addu $a0, $s2, $zero
    addu $a1, $s3, $zero
    jal memcpy
     li $a2, 0x20
    addiu $s0, $sp, 0x40
    addu $a0, $s0, $zero
    addu $a1, $s2, $zero
    jal memcpy
     li $a2, 0x20
    addu $a0, $s0, $zero
    li $a1, 0x1000
    jal TurnYX
     li $a2, 0x800
    addu $a0, $s2, $zero
    jal TurnZ
     li $a1, 0x1F00
    addu $a0, $s0, $zero
    addu $a1, $s2, $zero
    jal XformJoin
     addu $a2, $s3, $zero
    addiu $a0, $s1, 0x4
    lui $v0, 0xFFF8                      # 0xFFF80000
    sw $v0, 0x5C($s1)
    lb $v1, 0x7A1($s4)
    addu $a1, $s3, $zero
    lbu $s0, 0x7A2($s4)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    lui $v1, %hi(saved_game)
    lw $v1, %lo(saved_game)($v1)
    addu $s0, $s0, $v0
    andi $v0, $s0, 0xFF
    addu $v1, $v1, $v0
    lbu $s2, 0x30($v1)
    jal memcpy
     li $a2, 0x20
    andi $s0, $s0, 0xFF
    jal BoardListsFind
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal BoardModelLoad
     sw $v0, 0x24($s1)
    addu $a0, $s0, $zero
    jal BoardPicturesLoad
     sw $v0, 0x28($s1)
    sw $v0, 0x2C($s1)
    jal BoardPaintLoad
     addiu $a0, $s2, -0x1
    lui $a0, %hi(PaintRevealEnd)
    addiu $a0, $a0, %lo(PaintRevealEnd)
    jal TaskSetEnd
     sw $v0, 0x30($s1)
    lui $a0, %hi(PaintRevealWait)
    addiu $a0, $a0, %lo(PaintRevealWait)
    li $v0, 0xC
    jal TaskSetStep
     sb $v0, 0x64($s1)
    lw $ra, 0x94($sp)
    lw $s4, 0x90($sp)
    lw $s3, 0x8C($sp)
    lw $s2, 0x88($sp)
    lw $s1, 0x84($sp)
    lw $s0, 0x80($sp)
    jr $ra
     addiu $sp, $sp, 0x98

# @routine 80030E54 PaintRevealWait
# WHAT IT DOES: Shows the old board for 12 frames.
# HOW: Counts down, then the view begins to close.
# Entry: the task. Exit: nothing.
.section .text.PaintRevealWait, "ax", @progbits
.globl PaintRevealWait
PaintRevealWait:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v0, 0x64($s0)
    addiu $v0, $v0, -0x1
    sb $v0, 0x64($s0)
    andi $v0, $v0, 0xFF
    bne $v0, $zero, 1f
     nop
    lui $a0, %hi(PaintRevealClose)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PaintRevealClose)
1:
    jal ViewClearDepth
     lw $a0, 0x0($s0)
    li $a0, 0x1
    jal ModelShow
     addiu $a1, $s0, 0x4
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80030EAC PaintRevealClose
# WHAT IT DOES: Closes the view on the old board, so that the new one shows.
# HOW: One line from above and one from below each frame; at the middle the view goes and the task ends.
# Entry: the task. Exit: the shop's top and bottom; its timer, 1, at the end.
.section .text.PaintRevealClose, "ax", @progbits
.globl PaintRevealClose
PaintRevealClose:
    addiu $sp, $sp, -0x30
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x28($sp)
    jal SceneMemory
     sw $s1, 0x24($sp)
    lhu $v1, 0x60($s0)
    addiu $v1, $v1, 0x1
    sh $v1, 0x60($s0)
    lhu $v1, 0x62($s0)
    lhu $a0, 0x60($s0)
    addu $s1, $v0, $zero
    addiu $v1, $v1, -0x1
    sh $v1, 0x62($s0)
    sh $a0, 0x780($s1)
    lhu $v0, 0x62($s0)
    sh $v0, 0x782($s1)
    lh $v1, 0x60($s0)
    li $v0, 0x97
    sw $v0, 0x14($sp)
    sw $v1, 0x10($sp)
    lh $v0, 0x62($s0)
    addu $a1, $zero, $zero
    sw $v0, 0x18($sp)
    lw $a0, 0x0($s0)
    addu $a2, $zero, $zero
    jal ViewSetPlace
     li $a3, -0x98
    lh $v0, 0x60($s0)
    bne $v0, $zero, 1f
     li $v0, 0x1
    sh $v0, 0x77C($s1)
    jal ViewRemove
     lw $a0, 0x0($s0)
    jal TaskEnd
     nop
    j 2f
     nop
1:
    jal ViewClearDepth
     lw $a0, 0x0($s0)
    li $a0, 0x1
    jal ModelShow
     addiu $a1, $s0, 0x4
2:
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80030F6C PaintRevealEnd
# WHAT IT DOES: Gives back the old board and its view.
# HOW: Frees the four pieces.
# Entry: the task. Exit: nothing.
.section .text.PaintRevealEnd, "ax", @progbits
.globl PaintRevealEnd
PaintRevealEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x0($s0)
    lw $a0, 0x28($s0)
    jal BlockFree
     sw $v0, 0x0($s0)
    lw $a0, 0x2C($s0)
    jal BlockFree
     sw $v0, 0x28($s0)
    lw $a0, 0x30($s0)
    jal BlockFree
     sw $v0, 0x2C($s0)
    sw $v0, 0x30($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80030FBC PaintSparksStart
# WHAT IT DOES: Makes twenty sparks, ten along each edge of the view that closes.
# HOW: Six dots apart, at a random height near the edge and with a random picture.
# Entry: the task. Exit: nothing.
.section .text.PaintSparksStart, "ax", @progbits
.globl PaintSparksStart
PaintSparksStart:
    addiu $sp, $sp, -0x30
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x2C($sp)
    sw $s6, 0x28($sp)
    sw $s5, 0x24($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lui $a0, 0x45                        # 0x00450000
    addiu $a0, $a0, 0x47D0
    addu $s5, $v0, $zero
    lui $a1, 0x46                        # 0x00460000
    addiu $a1, $a1, -0x71D0
    jal LoadPacked
     ori $a2, $zero, 0x9488
    li $a0, 0xF0
    jal TaskGetBlock
     addu $s6, $v0, $zero
    lui $a0, %hi(PaintSparksEnd)
    addiu $a0, $a0, %lo(PaintSparksEnd)
    jal TaskSetEnd
     sw $v0, 0x0($s1)
    addu $s2, $zero, $zero
    addu $s0, $zero, $zero
    li $s4, -0x60
    li $s3, -0x24
1:
    slti $v0, $s2, 0xA
    beq $v0, $zero, 2f
     nop
    lw $v0, 0x0($s1)
    addu $v0, $s0, $v0
    jal RandomNextSecond
     sh $s3, 0x0($v0)
    lw $a0, 0x0($s1)
    lhu $v1, 0x780($s5)
    j 3f
     andi $v0, $v0, 0x7
2:
    lw $v0, 0x0($s1)
    addu $v0, $s0, $v0
    jal RandomNextSecond
     sh $s4, 0x0($v0)
    lw $a0, 0x0($s1)
    lhu $v1, 0x782($s5)
    andi $v0, $v0, 0x7
3:
    addiu $v0, $v0, -0xA
    addu $a0, $s0, $a0
    addu $v1, $v1, $v0
    sh $v1, 0x2($a0)
    lw $v0, 0x0($s1)
    addiu $s4, $s4, 0x6
    addu $v0, $s0, $v0
    jal RandomNextSecond
     sw $s6, 0x4($v0)
    lw $v1, 0x0($s1)
    addiu $s3, $s3, 0x6
    addiu $s2, $s2, 0x1
    andi $v0, $v0, 0x7
    ori $v0, $v0, 0x10
    addu $v1, $s0, $v1
    sh $v0, 0x8($v1)
    slti $v0, $s2, 0x14
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0xC
    li $v0, 0xC
    lui $a0, %hi(PaintSparksWait)
    addiu $a0, $a0, %lo(PaintSparksWait)
    jal TaskSetStep
     sb $v0, 0x4($s1)
    lw $ra, 0x2C($sp)
    lw $s6, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80031100 PaintSparksWait
# WHAT IT DOES: Waits as long as the old board does.
# HOW: Counts 12 frames down.
# Entry: the task. Exit: nothing.
.section .text.PaintSparksWait, "ax", @progbits
.globl PaintSparksWait
PaintSparksWait:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v0, 0x4($a0)
    addiu $v0, $v0, -0x1
    sb $v0, 0x4($a0)
    andi $v0, $v0, 0xFF
    bne $v0, $zero, 1f
     nop
    lui $a0, %hi(PaintSparksUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PaintSparksUpdate)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80031138 PaintSparksUpdate
# WHAT IT DOES: Makes the sparks jump along the edges of the view until it has closed.
# HOW: A new random height each frame, a new picture every fourth.
# Entry: the task. Exit: nothing.
.section .text.PaintSparksUpdate, "ax", @progbits
.globl PaintSparksUpdate
PaintSparksUpdate:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v1, 0x4($s1)
    addu $s2, $v0, $zero
    addu $s0, $zero, $zero
    addiu $v1, $v1, 0x1
    andi $v1, $v1, 0x3
    sb $v1, 0x4($s1)
    slti $v0, $s0, 0x78
1:
    beq $v0, $zero, 2f
     nop
    jal RandomNextSecond
     nop
    lw $a0, 0x0($s1)
    lhu $v1, 0x780($s2)
    j 3f
     andi $v0, $v0, 0x7
2:
    jal RandomNextSecond
     nop
    lw $a0, 0x0($s1)
    lhu $v1, 0x782($s2)
    andi $v0, $v0, 0x7
3:
    addiu $v0, $v0, -0xA
    addu $a0, $s0, $a0
    addu $v1, $v1, $v0
    sh $v1, 0x2($a0)
    lbu $v0, 0x4($s1)
    bne $v0, $zero, 4f
     nop
    lw $v1, 0x0($s1)
    addu $v1, $s0, $v1
    lhu $v0, 0x8($v1)
    addiu $v0, $v0, 0x1
    sh $v0, 0x8($v1)
    lw $v0, 0x0($s1)
    addu $v1, $s0, $v0
    lhu $v0, 0x8($v1)
    sltiu $v0, $v0, 0x18
    bne $v0, $zero, 4f
     li $v0, 0x10
    sh $v0, 0x8($v1)
4:
    lw $a3, 0x0($s1)
    li $a0, 0x8
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     addu $a3, $a3, $s0
    addiu $s0, $s0, 0xC
    slti $v0, $s0, 0xF0
    bne $v0, $zero, 1b
     slti $v0, $s0, 0x78
    lh $v0, 0x780($s2)
    bne $v0, $zero, 5f
     nop
    jal TaskEnd
     nop
5:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80031248 PaintSparksEnd
# WHAT IT DOES: Gives back the sparks and their sheet.
# HOW: Frees the sheet, which the first one names, then the sparks.
# Entry: the task. Exit: nothing.
.section .text.PaintSparksEnd, "ax", @progbits
.globl PaintSparksEnd
PaintSparksEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $v0, 0x0($s0)
    jal BlockFree
     lw $a0, 0x4($v0)
    lw $v1, 0x0($s0)
    sw $v0, 0x4($v1)
    jal BlockFree
     lw $a0, 0x0($s0)
    sw $v0, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
