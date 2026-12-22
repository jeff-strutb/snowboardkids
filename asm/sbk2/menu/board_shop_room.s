# The picture behind the board shop.

.set noreorder
.set noat
.set nomacro

# @routine 8002F9C4 BoardShopRoomLoad
# WHAT IT DOES: Loads the picture behind the board shop.
# HOW: Asks for it; the task goes on when it is there.
# Entry: the task. Exit: nothing.
.section .text.BoardShopRoomLoad, "ax", @progbits
.globl BoardShopRoomLoad
BoardShopRoomLoad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x43                        # 0x00430000
    addiu $a0, $a0, -0xE30
    lui $a2, 0x1                         # 0x00014410
    lui $a1, 0x44                        # 0x00440000
    addiu $a1, $a1, -0x6000
    sw $ra, 0x14($sp)
    jal LoadPacked
     ori $a2, $a2, 0x4410
    lui $a0, %hi(BoardShopRoomEnd)
    addiu $a0, $a0, %lo(BoardShopRoomEnd)
    jal TaskSetEnd
     sw $v0, 0x2C($s0)
    lui $a0, %hi(BoardShopRoomReady)
    jal TaskSetStep
     addiu $a0, $a0, %lo(BoardShopRoomReady)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8002FA1C BoardShopRoomReady
# WHAT IT DOES: Gets the picture ready to be drawn.
# HOW: Makes the drawer's record from it.
# Entry: the task. Exit: nothing.
.section .text.BoardShopRoomReady, "ax", @progbits
.globl BoardShopRoomReady
BoardShopRoomReady:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal TileMapInit
     lw $a1, 0x2C($a0)
    lui $a0, %hi(BoardShopRoomDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(BoardShopRoomDraw)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8002FA44 BoardShopRoomDraw
# WHAT IT DOES: Draws the picture behind the board shop.
# HOW: Behind everything else.
# Entry: the task. Exit: nothing.
.section .text.BoardShopRoomDraw, "ax", @progbits
.globl BoardShopRoomDraw
BoardShopRoomDraw:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    addu $a3, $a0, $zero
    li $a0, 0x1
    lui $a2, %hi(TileMapDraw)
    addiu $a2, $a2, %lo(TileMapDraw)
    jal DrawAdd
     addu $a1, $zero, $zero
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8002FA70 BoardShopRoomEnd
# WHAT IT DOES: Gives back the file the picture used.
# HOW: Frees it.
# Entry: the task. Exit: nothing.
.section .text.BoardShopRoomEnd, "ax", @progbits
.globl BoardShopRoomEnd
BoardShopRoomEnd:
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
