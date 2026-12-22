# The flash over an item's box in the race's display.

.set noreorder
.set noat
.set nomacro

# @routine 8005019C ItemFlashDraw
# WHAT IT DOES: Draws the flash, in its own rider's view only.
# HOW: Two frames to an image. The large one starts 8 further up and left.
# Entry: the flash. Exit: nothing.
.section .text.ItemFlashDraw, "ax", @progbits
.globl ItemFlashDraw
ItemFlashDraw:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s0, 0x20($sp)
    lui $t6, %hi(view_number)
    lbu $t6, %lo(view_number)($t6)
    lbu $t7, 0x20($a0)
    move $s0, $a0
    bne $t6, $t7, 4f
     lw $ra, 0x24($sp)
    lbu $t8, 0x21($a0)
    nop
    bne $t8, $zero, 2f
     nop
    lbu $t9, 0x22($a0)
    lui $a0, %hi(loaded_blocks+0x3E)
    bne $t9, $zero, 1f
     nop
    lui $a0, %hi(loaded_blocks+0x3E)
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    jal MemoryAddress
     nop
    lhu $a3, 0x1C($s0)
    lh $a0, 0x18($s0)
    sra $t0, $a3, 1
    addiu $a3, $t0, 0x5C
    andi $t1, $a3, 0xFFFF
    lh $a1, 0x1A($s0)
    li $t2, 0x1D
    sw $t2, 0x10($sp)
    move $a3, $t1
    jal SpriteDrawRecoloured
     move $a2, $v0
    b 4f
     lw $ra, 0x24($sp)
1:
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    jal MemoryAddress
     nop
    lhu $a3, 0x1C($s0)
    lh $a0, 0x18($s0)
    sra $t3, $a3, 1
    addiu $a3, $t3, 0x5C
    andi $t4, $a3, 0xFFFF
    lh $a1, 0x1A($s0)
    li $t5, 0x1E
    sw $t5, 0x10($sp)
    move $a3, $t4
    jal SpriteDrawRecoloured
     move $a2, $v0
    b 4f
     lw $ra, 0x24($sp)
2:
    lbu $t6, 0x22($s0)
    lui $a0, %hi(loaded_blocks+0x3E)
    bne $t6, $zero, 3f
     nop
    lui $a0, %hi(loaded_blocks+0x3E)
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    jal MemoryAddress
     nop
    lhu $a3, 0x1C($s0)
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    sra $t1, $a3, 1
    addiu $a3, $t1, 0x5C
    addiu $a0, $a0, -0x8
    addiu $a1, $a1, -0x8
    sll $t9, $a1, 16
    sll $t7, $a0, 16
    andi $t2, $a3, 0xFFFF
    li $t3, 0x1D
    li $t4, 0x1
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    move $a3, $t2
    sra $a0, $t7, 16
    sra $a1, $t9, 16
    jal SpriteDrawShrunkRecoloured
     move $a2, $v0
    b 4f
     lw $ra, 0x24($sp)
3:
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    jal MemoryAddress
     nop
    lhu $a3, 0x1C($s0)
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    sra $t9, $a3, 1
    addiu $a3, $t9, 0x5C
    addiu $a0, $a0, -0x8
    addiu $a1, $a1, -0x8
    sll $t7, $a1, 16
    sll $t5, $a0, 16
    andi $t0, $a3, 0xFFFF
    li $t1, 0x1E
    li $t2, 0x1
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    move $a3, $t0
    sra $a0, $t5, 16
    sra $a1, $t7, 16
    jal SpriteDrawShrunkRecoloured
     move $a2, $v0
    lw $ra, 0x24($sp)
4:
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80050340 ItemFlashUpdate
# WHAT IT DOES: Runs the flash for sixteen frames.
# HOW: Counts its age. It goes on in a pause.
# Entry: the flash. Exit: nothing.
.section .text.ItemFlashUpdate, "ax", @progbits
.globl ItemFlashUpdate
ItemFlashUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $t6, 0x1C($a0)
    move $a2, $a0
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    slti $at, $t8, 0x10
    bne $at, $zero, 1f
     sh $t7, 0x1C($a0)
    jal ObjectFree
     nop
    b 2f
     lw $ra, 0x14($sp)
1:
    lui $a0, %hi(view_front_draw_list)
    lui $a1, %hi(ItemFlashDraw)
    addiu $a1, $a1, %lo(ItemFlashDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(view_front_draw_list)
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80050398 ItemFlashInit
# WHAT IT DOES: Starts the flash.
# HOW: Age -1, which its first frame makes 0.
# Entry: the flash. Exit: nothing.
.section .text.ItemFlashInit, "ax", @progbits
.globl ItemFlashInit
ItemFlashInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    ori $t6, $zero, 0xFFFF
    sh $t6, 0x1C($a0)
    jal ItemFlashUpdate
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    lui $a1, %hi(ItemFlashUpdate)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ItemFlashUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800503D0 ItemFlashMake
# WHAT IT DOES: Makes a flash over an item's box.
# HOW: The place is the box's middle.
# Entry: the place on the screen, the view, whether it is the large one, which
#   of two palettes. Exit: nothing.
.section .text.ItemFlashMake, "ax", @progbits
.globl ItemFlashMake
ItemFlashMake:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    sw $a1, 0x1C($sp)
    sw $a2, 0x20($sp)
    lui $a0, %hi(ItemFlashInit)
    sw $a3, 0x24($sp)
    addiu $a0, $a0, %lo(ItemFlashInit)
    li $a2, 0x3
    jal ObjectMakeRaw
     li $a1, 0x5
    beq $v0, $zero, 1f
     lw $ra, 0x14($sp)
    lw $t6, 0x18($sp)
    nop
    addiu $t7, $t6, -0x8
    sh $t7, 0x18($v0)
    lw $t8, 0x1C($sp)
    nop
    addiu $t9, $t8, -0x8
    sh $t9, 0x1A($v0)
    lh $t0, 0x22($sp)
    nop
    sb $t0, 0x20($v0)
    lh $t1, 0x26($sp)
    nop
    sb $t1, 0x21($v0)
    lh $t2, 0x2A($sp)
    nop
    sb $t2, 0x22($v0)
    lw $ra, 0x14($sp)
1:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
