# The board on show in the paint shop, and the one that makes room for it.

.set noreorder
.set noat
.set nomacro

# @routine 80031288 PaintShopBoardStart
# WHAT IT DOES: Makes the board on show: the first one, with the design it has.
# HOW: Leans it back and places it outside on the right.
# Entry: the task. Exit: nothing.
.section .text.PaintShopBoardStart, "ax", @progbits
.globl PaintShopBoardStart
PaintShopBoardStart:
    addiu $sp, $sp, -0x68
    sw $s2, 0x58($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x60($sp)
    sw $s3, 0x5C($sp)
    sw $s1, 0x54($sp)
    jal SceneMemory
     sw $s0, 0x50($sp)
    addiu $s3, $s2, 0x3C
    addu $a0, $s3, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    addiu $s1, $sp, 0x30
    addu $a0, $s1, $zero
    addu $a1, $s3, $zero
    jal memcpy
     li $a2, 0x20
    addiu $s0, $sp, 0x10
    addu $a0, $s0, $zero
    addu $a1, $s1, $zero
    jal memcpy
     li $a2, 0x20
    addu $a0, $s0, $zero
    li $a1, 0x1000
    jal TurnYX
     li $a2, 0x800
    addu $a0, $s1, $zero
    jal TurnZ
     li $a1, 0x1F00
    addu $a0, $s0, $zero
    addu $a1, $s1, $zero
    jal XformJoin
     addu $a2, $s3, $zero
    addu $a0, $s2, $zero
    addu $a1, $s3, $zero
    lui $v1, %hi(saved_game)
    lw $v1, %lo(saved_game)($v1)
    lui $v0, 0x60                        # 0x00600000
    sw $v0, 0x50($s2)
    lui $v0, 0xFFF8                      # 0xFFF80000
    sw $v0, 0x58($s2)
    lbu $s0, 0x30($v1)
    jal memcpy
     li $a2, 0x20
    jal BoardListsFind
     addu $a0, $zero, $zero
    addu $a0, $zero, $zero
    jal BoardModelLoad
     sw $v0, 0x20($s2)
    addu $a0, $zero, $zero
    jal BoardPicturesLoad
     sw $v0, 0x24($s2)
    sw $v0, 0x28($s2)
    jal BoardPaintLoad
     addiu $a0, $s0, -0x1
    lui $a0, %hi(PaintShopBoardEnd)
    addiu $a0, $a0, %lo(PaintShopBoardEnd)
    jal TaskSetEnd
     sw $v0, 0x2C($s2)
    lui $a0, %hi(PaintShopBoardWait)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PaintShopBoardWait)
    lw $ra, 0x60($sp)
    lw $s3, 0x5C($sp)
    lw $s2, 0x58($sp)
    lw $s1, 0x54($sp)
    lw $s0, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 800313A4 PaintShopBoardWait
# WHAT IT DOES: Waits until the shop is open.
# HOW: Then lets the board slide in.
# Entry: nothing. Exit: nothing.
.section .text.PaintShopBoardWait, "ax", @progbits
.globl PaintShopBoardWait
PaintShopBoardWait:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    lbu $v1, 0x79B($v0)
    li $v0, 0x1
    bne $v1, $v0, 1f
     nop
    lui $a0, %hi(PaintShopBoardEnter)
    jal TaskRunStep
     addiu $a0, $a0, %lo(PaintShopBoardEnter)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800313DC PaintShopBoardEnter
# WHAT IT DOES: Slides the first board in.
# HOW: Six steps to the middle; then the player may choose.
# Entry: the task. Exit: the shop's state at the end.
.section .text.PaintShopBoardEnter, "ax", @progbits
.globl PaintShopBoardEnter
PaintShopBoardEnter:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addu $a0, $s0, $zero
    lw $v1, 0x50($s0)
    addiu $a1, $s0, 0x3C
    lui $a2, 0xFFF0                      # 0xFFF00000
    addu $s1, $v0, $zero
    addu $v1, $v1, $a2
    li $a2, 0x20
    jal memcpy
     sw $v1, 0x50($s0)
    lw $v0, 0x50($s0)
    bne $v0, $zero, 1f
     addu $a0, $zero, $zero
    li $v0, 0xC
    lui $a0, %hi(PaintShopBoardStand)
    addiu $a0, $a0, %lo(PaintShopBoardStand)
    jal TaskRunStep
     sb $v0, 0x79B($s1)
    addu $a0, $zero, $zero
1:
    jal ModelShow
     addu $a1, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80031458 PaintShopBoardStand
# WHAT IT DOES: Shows the board and does what the shop's state asks: another board, a new design, or leaving.
# HOW: For another board it gives its pictures back at once and is not drawn in this frame.
# Entry: the task. Exit: nothing.
.section .text.PaintShopBoardStand, "ax", @progbits
.globl PaintShopBoardStand
PaintShopBoardStand:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $a0, 0x79B($v0)
    xori $v1, $a0, 0x3
    sltiu $v1, $v1, 0x1
    xori $v0, $a0, 0x1A
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 2f
     li $v0, 0x3
    bne $a0, $v0, 1f
     nop
    jal BlockFree
     lw $a0, 0x24($s0)
    lw $a0, 0x28($s0)
    jal BlockFree
     sw $v0, 0x24($s0)
    lw $a0, 0x2C($s0)
    jal BlockFree
     sw $v0, 0x28($s0)
    lui $a0, %hi(PaintShopBoardLoadNext)
    addiu $a0, $a0, %lo(PaintShopBoardLoadNext)
    jal TaskSetStep
     sw $v0, 0x2C($s0)
    j 5f
     nop
1:
    lui $a0, %hi(PaintShopBoardUnpaint)
    j 3f
     addiu $a0, $a0, %lo(PaintShopBoardUnpaint)
2:
    li $v0, 0x32
    bne $a0, $v0, 4f
     addu $a0, $zero, $zero
    lui $a0, %hi(PaintShopBoardLeave)
    addiu $a0, $a0, %lo(PaintShopBoardLeave)
3:
    jal TaskSetStep
     nop
    addu $a0, $zero, $zero
4:
    jal ModelShow
     addu $a1, $s0, $zero
5:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80031510 PaintShopBoardLoadNext
# WHAT IT DOES: Loads the next board outside the picture.
# HOW: On the side it comes from, with the design it has.
# Entry: the task. Exit: nothing.
.section .text.PaintShopBoardLoadNext, "ax", @progbits
.globl PaintShopBoardLoadNext
PaintShopBoardLoadNext:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s2, $v0, $zero
    lbu $v0, 0x79C($s2)
    bne $v0, $zero, 1f
     lui $v0, 0x60                        # 0x00600000
    lui $v0, 0xFFA0                      # 0xFFA00000
1:
    sw $v0, 0x50($s1)
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    lbu $v1, 0x79E($s2)
    addu $a0, $s1, $zero
    addiu $a1, $s1, 0x3C
    addu $v0, $v0, $v1
    lbu $s0, 0x30($v0)
    jal memcpy
     li $a2, 0x20
    lbu $a0, 0x79E($s2)
    jal BoardListsFind
     nop
    sw $v0, 0x20($s1)
    jal BoardModelLoad
     lbu $a0, 0x79E($s2)
    sw $v0, 0x24($s1)
    jal BoardPicturesLoad
     lbu $a0, 0x79E($s2)
    addiu $a0, $s0, -0x1
    jal BoardPaintLoad
     sw $v0, 0x28($s1)
    lui $a0, %hi(PaintShopBoardSlideIn)
    addiu $a0, $a0, %lo(PaintShopBoardSlideIn)
    jal TaskSetStep
     sw $v0, 0x2C($s1)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800315C0 PaintShopBoardSlideIn
# WHAT IT DOES: Slides the next board to the middle.
# HOW: Six steps; then it counts itself off the ones that move.
# Entry: the task. Exit: the shop's count of moving boards.
.section .text.PaintShopBoardSlideIn, "ax", @progbits
.globl PaintShopBoardSlideIn
PaintShopBoardSlideIn:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addu $a0, $s0, $zero
    addu $s1, $v0, $zero
    lbu $v0, 0x79C($s1)
    addiu $a1, $s0, 0x3C
    lui $a3, 0x10                        # 0x00100000
    lui $a2, 0xFFF0                      # 0xFFF00000
    lw $v1, 0x50($s0)
    xori $v0, $v0, 0x1
    sltiu $v0, $v0, 0x1
    subu $v0, $zero, $v0
    and $v0, $v0, $a2
    or $v0, $v0, $a3
    addu $v1, $v1, $v0
    li $a2, 0x20
    jal memcpy
     sw $v1, 0x50($s0)
    lw $v0, 0x50($s0)
    bne $v0, $zero, 1f
     addu $a0, $zero, $zero
    lbu $v0, 0x79D($s1)
    lui $a0, %hi(PaintShopBoardStand)
    addiu $a0, $a0, %lo(PaintShopBoardStand)
    addiu $v0, $v0, -0x1
    jal TaskSetStep
     sb $v0, 0x79D($s1)
    addu $a0, $zero, $zero
1:
    jal ModelShow
     addu $a1, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003165C PaintShopBoardUnpaint
# WHAT IT DOES: Gives the board's pictures back, for its new design.
# HOW: Frees them; the new ones are loaded in the next frame.
# Entry: the task. Exit: nothing.
.section .text.PaintShopBoardUnpaint, "ax", @progbits
.globl PaintShopBoardUnpaint
PaintShopBoardUnpaint:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x24($s0)
    lw $a0, 0x28($s0)
    jal BlockFree
     sw $v0, 0x24($s0)
    lw $a0, 0x2C($s0)
    jal BlockFree
     sw $v0, 0x28($s0)
    lui $a0, %hi(PaintShopBoardRepaint)
    addiu $a0, $a0, %lo(PaintShopBoardRepaint)
    jal TaskSetStep
     sw $v0, 0x2C($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800316AC PaintShopBoardRepaint
# WHAT IT DOES: Loads the board again with the design under the cursor.
# HOW: The list's row gives the design.
# Entry: the task. Exit: nothing.
.section .text.PaintShopBoardRepaint, "ax", @progbits
.globl PaintShopBoardRepaint
PaintShopBoardRepaint:
    addiu $sp, $sp, -0x20
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v1, 0x799($v0)
    addu $a0, $s2, $zero
    lb $a1, 0x7A1($v0)
    lbu $s0, 0x7A2($v0)
    addu $v1, $v0, $v1
    lbu $a2, 0x784($v1)
    sll $v1, $a1, 1
    addu $v1, $v1, $a1
    addu $s0, $s0, $v1
    andi $s0, $s0, 0xFF
    addiu $a1, $s2, 0x3C
    addu $v0, $v0, $a2
    lbu $s1, 0x788($v0)
    jal memcpy
     li $a2, 0x20
    jal BoardListsFind
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal BoardModelLoad
     sw $v0, 0x20($s2)
    addu $a0, $s0, $zero
    jal BoardPicturesLoad
     sw $v0, 0x24($s2)
    sw $v0, 0x28($s2)
    jal BoardPaintLoad
     addu $a0, $s1, $zero
    lui $a0, %hi(PaintShopBoardStand)
    addiu $a0, $a0, %lo(PaintShopBoardStand)
    jal TaskSetStep
     sw $v0, 0x2C($s2)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80031758 PaintShopBoardLeave
# WHAT IT DOES: Slides the board out when the player leaves the shop.
# HOW: Six steps to the right; then it tells the shop and ends.
# Entry: the task. Exit: the shop's mark that it is gone.
.section .text.PaintShopBoardLeave, "ax", @progbits
.globl PaintShopBoardLeave
PaintShopBoardLeave:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addu $a0, $s0, $zero
    lw $v1, 0x50($s0)
    addiu $a1, $s0, 0x3C
    lui $a2, 0x10                        # 0x00100000
    addu $s1, $v0, $zero
    addu $v1, $v1, $a2
    li $a2, 0x20
    jal memcpy
     sw $v1, 0x50($s0)
    lw $v1, 0x50($s0)
    lui $v0, 0x60                        # 0x00600000
    bne $v1, $v0, 1f
     addu $a0, $zero, $zero
    li $v0, 0x1
    jal TaskEnd
     sb $v0, 0x79A($s1)
    j 2f
     nop
1:
    jal ModelShow
     addu $a1, $s0, $zero
2:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800317D4 PaintShopBoardEnd
# WHAT IT DOES: Gives back the board's shape and pictures.
# HOW: Frees the three files.
# Entry: the task. Exit: nothing.
.section .text.PaintShopBoardEnd, "ax", @progbits
.globl PaintShopBoardEnd
PaintShopBoardEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x24($s0)
    lw $a0, 0x28($s0)
    jal BlockFree
     sw $v0, 0x24($s0)
    lw $a0, 0x2C($s0)
    jal BlockFree
     sw $v0, 0x28($s0)
    sw $v0, 0x2C($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80031818 PaintShopOldBoardStart
# WHAT IT DOES: Makes the board that slides out while the next one comes in.
# HOW: Stands in the middle as the board on show did.
# Entry: the task. Exit: nothing.
.section .text.PaintShopOldBoardStart, "ax", @progbits
.globl PaintShopOldBoardStart
PaintShopOldBoardStart:
    addiu $sp, $sp, -0x68
    sw $s2, 0x58($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x64($sp)
    sw $s4, 0x60($sp)
    sw $s3, 0x5C($sp)
    sw $s1, 0x54($sp)
    jal SceneMemory
     sw $s0, 0x50($sp)
    addiu $s3, $s2, 0x3C
    addu $a0, $s3, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    jal memcpy
     addu $s4, $v0, $zero
    addiu $s1, $sp, 0x30
    addu $a0, $s1, $zero
    addu $a1, $s3, $zero
    jal memcpy
     li $a2, 0x20
    addiu $s0, $sp, 0x10
    addu $a0, $s0, $zero
    addu $a1, $s1, $zero
    jal memcpy
     li $a2, 0x20
    addu $a0, $s0, $zero
    li $a1, 0x1000
    jal TurnYX
     li $a2, 0x800
    addu $a0, $s1, $zero
    jal TurnZ
     li $a1, 0x1F00
    addu $a0, $s0, $zero
    addu $a1, $s1, $zero
    jal XformJoin
     addu $a2, $s3, $zero
    addu $a0, $s2, $zero
    addu $a1, $s3, $zero
    li $a2, 0x20
    lui $v0, 0xFFF8                      # 0xFFF80000
    jal memcpy
     sw $v0, 0x58($s2)
    lbu $v0, 0x79F($s4)
    lui $v1, %hi(saved_game)
    lw $v1, %lo(saved_game)($v1)
    addu $s0, $v0, $zero
    addu $v0, $v0, $v1
    lbu $s1, 0x30($v0)
    jal BoardListsFind
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal BoardModelLoad
     sw $v0, 0x20($s2)
    addu $a0, $s0, $zero
    jal BoardPicturesLoad
     sw $v0, 0x24($s2)
    sw $v0, 0x28($s2)
    jal BoardPaintLoad
     addiu $a0, $s1, -0x1
    lui $a0, %hi(PaintShopOldBoardEnd)
    addiu $a0, $a0, %lo(PaintShopOldBoardEnd)
    jal TaskSetEnd
     sw $v0, 0x2C($s2)
    lui $a0, %hi(PaintShopOldBoardSlide)
    jal TaskRunStep
     addiu $a0, $a0, %lo(PaintShopOldBoardSlide)
    lw $ra, 0x64($sp)
    lw $s4, 0x60($sp)
    lw $s3, 0x5C($sp)
    lw $s2, 0x58($sp)
    lw $s1, 0x54($sp)
    lw $s0, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 80031944 PaintShopOldBoardSlide
# WHAT IT DOES: Slides the leaving board out.
# HOW: Six steps to the side the next one does not come from; then the task ends.
# Entry: the task. Exit: nothing.
.section .text.PaintShopOldBoardSlide, "ax", @progbits
.globl PaintShopOldBoardSlide
PaintShopOldBoardSlide:
    addiu $sp, $sp, -0x40
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x38($sp)
    jal SceneMemory
     sw $s1, 0x34($sp)
    lui $a2, 0x10                        # 0x00100000
    lbu $v1, 0x79C($v0)
    li $v0, 0x1
    bne $v1, $v0, 1f
     lui $s1, 0x60                        # 0x00600000
    lui $a2, 0xFFF0                      # 0xFFF00000
    lui $s1, 0xFFA0                      # 0xFFA00000
1:
    lw $v0, 0x50($s0)
    addu $a0, $s0, $zero
    addiu $a1, $s0, 0x3C
    addu $v0, $v0, $a2
    li $a2, 0x20
    jal memcpy
     sw $v0, 0x50($s0)
    addu $a0, $zero, $zero
    jal ModelShow
     addu $a1, $s0, $zero
    lw $v0, 0x50($s0)
    bne $v0, $s1, 2f
     nop
    jal TaskEnd
     nop
2:
    lw $ra, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 800319C8 PaintShopOldBoardEnd
# WHAT IT DOES: Gives back the board's shape and pictures.
# HOW: Frees the three files.
# Entry: the task. Exit: nothing.
.section .text.PaintShopOldBoardEnd, "ax", @progbits
.globl PaintShopOldBoardEnd
PaintShopOldBoardEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x24($s0)
    lw $a0, 0x28($s0)
    jal BlockFree
     sw $v0, 0x24($s0)
    lw $a0, 0x2C($s0)
    jal BlockFree
     sw $v0, 0x28($s0)
    sw $v0, 0x2C($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
