# The picture behind the paint shop.

.set noreorder
.set noat
.set nomacro

# @routine 80031C68 PaintShopRoomLoad
# WHAT IT DOES: Loads the picture behind the paint shop.
# HOW: Asks for it; the task goes on when it is there.
# Entry: the task. Exit: nothing.
.section .text.PaintShopRoomLoad, "ax", @progbits
.globl PaintShopRoomLoad
PaintShopRoomLoad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x45                        # 0x00450000
    addiu $a0, $a0, -0x7720
    lui $a2, 0x1                         # 0x00014410
    lui $a1, 0x45                        # 0x00450000
    addiu $a1, $a1, 0x47D0
    sw $ra, 0x14($sp)
    jal LoadPacked
     ori $a2, $a2, 0x4410
    lui $a0, %hi(PaintShopRoomEnd)
    addiu $a0, $a0, %lo(PaintShopRoomEnd)
    jal TaskSetEnd
     sw $v0, 0x2C($s0)
    lui $a0, %hi(PaintShopRoomReady)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PaintShopRoomReady)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80031CC0 PaintShopRoomReady
# WHAT IT DOES: Gets the picture ready to be drawn.
# HOW: Makes the drawer's record from it.
# Entry: the task. Exit: nothing.
.section .text.PaintShopRoomReady, "ax", @progbits
.globl PaintShopRoomReady
PaintShopRoomReady:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal TileMapInit
     lw $a1, 0x2C($a0)
    lui $a0, %hi(PaintShopRoomDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PaintShopRoomDraw)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80031CE8 PaintShopRoomDraw
# WHAT IT DOES: Draws the picture behind the paint shop.
# HOW: Behind everything else.
# Entry: the task. Exit: nothing.
.section .text.PaintShopRoomDraw, "ax", @progbits
.globl PaintShopRoomDraw
PaintShopRoomDraw:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    addu $a3, $a0, $zero
    li $a0, 0x9
    lui $a2, %hi(TileMapDraw)
    addiu $a2, $a2, %lo(TileMapDraw)
    jal DrawAdd
     addu $a1, $zero, $zero
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80031D14 PaintShopRoomEnd
# WHAT IT DOES: Gives back the file the picture used.
# HOW: Frees it.
# Entry: the task. Exit: nothing.
.section .text.PaintShopRoomEnd, "ax", @progbits
.globl PaintShopRoomEnd
PaintShopRoomEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x2C($s0)
    sw $v0, 0x2C($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
