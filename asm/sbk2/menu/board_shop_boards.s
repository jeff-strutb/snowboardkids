# The boards on show in the board shop: up to three stand there, and with more
# for sale a fourth comes in at the side when the row slides.

.set noreorder
.set noat
.set nomacro

# @routine 8002F12C BoardShopBoardStart
# WHAT IT DOES: Makes one of the boards that stand in the shop.
# HOW: Leans it back, gives it its place in the row (a single one stays in the middle) and loads its shape and pictures by its number.
# Entry: the task, its index and spot set by its maker. Exit: nothing.
.section .text.BoardShopBoardStart, "ax", @progbits
.globl BoardShopBoardStart
BoardShopBoardStart:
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
    lbu $v1, 0x5C9($s4)
    li $v0, 0x1
    beq $v1, $v0, 1f
     li $v1, 0x2
    lb $v0, 0x62($s2)
    subu $v1, $v1, $v0
    sll $v1, $v1, 21
    lui $v0, 0x20                        # 0x00200000
    subu $v0, $v0, $v1
    sw $v0, 0x50($s2)
1:
    lb $v0, 0x61($s2)
    addu $a0, $s2, $zero
    addu $a1, $s3, $zero
    addu $v0, $s4, $v0
    lbu $s1, 0x5CA($v0)
    jal memcpy
     li $a2, 0x20
    andi $s0, $s1, 0x1F
    addu $s1, $s0, $zero
    jal BoardListsFind
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal BoardModelLoad
     sw $v0, 0x20($s2)
    addu $a0, $s0, $zero
    jal BoardPicturesLoad
     sw $v0, 0x24($s2)
    lui $v1, 0xAAAA                      # 0xAAAAAAAB
    ori $v1, $v1, 0xAAAB
    multu $s1, $v1
    sw $v0, 0x28($s2)
    mfhi $a3
    sll $a0, $a3, 15
    nop
    jal BoardPaintLoad
     sra $a0, $a0, 16
    lui $a0, %hi(BoardShopBoardEnd)
    addiu $a0, $a0, %lo(BoardShopBoardEnd)
    sw $v0, 0x2C($s2)
    jal TaskSetEnd
     sb $zero, 0x60($s2)
    lui $a0, %hi(BoardShopBoardStand)
    jal TaskSetStep
     addiu $a0, $a0, %lo(BoardShopBoardStand)
    lw $ra, 0x64($sp)
    lw $s4, 0x60($sp)
    lw $s3, 0x5C($sp)
    lw $s2, 0x58($sp)
    lw $s1, 0x54($sp)
    lw $s0, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 8002F290 BoardShopBoardStand
# WHAT IT DOES: Shows a board and waits for the row to slide.
# HOW: Then it takes the next spot; one that leaves the row at one side starts again beyond the other, to come back as another board.
# Entry: the task. Exit: nothing.
.section .text.BoardShopBoardStand, "ax", @progbits
.globl BoardShopBoardStand
BoardShopBoardStand:
    addiu $sp, $sp, -0x38
    sw $s0, 0x30($sp)
    sw $ra, 0x34($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    addu $a0, $v0, $zero
    lbu $v1, 0x5C5($a0)
    li $v0, 0x2
    bnel $v1, $v0, 7f
     addu $a0, $zero, $zero
    lbu $v0, 0x5C6($a0)
    bne $v0, $v1, 1f
     nop
    lb $v0, 0x62($s0)
    bne $v0, $zero, 1f
     li $v0, 0x2
    sb $v0, 0x62($s0)
    lui $v0, 0x40                        # 0x00400000
    sw $v0, 0x50($s0)
    li $v0, 0x1
    j 6f
     sb $v0, 0x60($s0)
1:
    lbu $v1, 0x5C6($a0)
    li $v0, 0x1
    bne $v1, $v0, 3f
     li $v0, 0x2
    lb $v1, 0x62($s0)
    bne $v1, $v0, 2f
     nop
    lui $v0, 0xFFC0                      # 0xFFC00000
    sw $v0, 0x50($s0)
    li $v0, 0x1
    sb $zero, 0x62($s0)
    j 6f
     sb $v0, 0x60($s0)
2:
    lbu $v1, 0x5C6($a0)
3:
    bne $v1, $v0, 4f
     nop
    lbu $v0, 0x62($s0)
    j 5f
     addiu $v0, $v0, -0x1
4:
    lbu $v0, 0x62($s0)
    addiu $v0, $v0, 0x1
5:
    sb $v0, 0x62($s0)
    sb $zero, 0x60($s0)
6:
    lui $a0, %hi(BoardShopBoardUnload)
    jal TaskSetStep
     addiu $a0, $a0, %lo(BoardShopBoardUnload)
    addu $a0, $zero, $zero
7:
    jal ModelShow
     addu $a1, $s0, $zero
    lw $ra, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8002F36C BoardShopBoardUnload
# WHAT IT DOES: Gives back the pictures of a board that changes into another.
# HOW: Frees them and does not draw the board in this frame; the others are drawn.
# Entry: the task. Exit: nothing.
.section .text.BoardShopBoardUnload, "ax", @progbits
.globl BoardShopBoardUnload
BoardShopBoardUnload:
    addiu $sp, $sp, -0x38
    sw $s0, 0x30($sp)
    sw $ra, 0x34($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v0, 0x60($s0)
    beq $v0, $zero, 1f
     addu $a0, $zero, $zero
    lw $a0, 0x24($s0)
    jal BlockFree
     nop
    lw $a0, 0x28($s0)
    jal BlockFree
     sw $v0, 0x24($s0)
    lw $a0, 0x2C($s0)
    jal BlockFree
     sw $v0, 0x28($s0)
    lbu $v1, 0x60($s0)
    bne $v1, $zero, 2f
     sw $v0, 0x2C($s0)
    addu $a0, $zero, $zero
1:
    jal ModelShow
     addu $a1, $s0, $zero
2:
    lui $a0, %hi(BoardShopBoardLoad)
    jal TaskSetStep
     addiu $a0, $a0, %lo(BoardShopBoardLoad)
    lw $ra, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8002F3E4 BoardShopBoardLoad
# WHAT IT DOES: Loads the board that comes in at the side.
# HOW: It is the one before or behind the cursor, going round at the ends.
# Entry: the task. Exit: nothing.
.section .text.BoardShopBoardLoad, "ax", @progbits
.globl BoardShopBoardLoad
BoardShopBoardLoad:
    addiu $sp, $sp, -0x40
    sw $s2, 0x38($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x3C($sp)
    sw $s1, 0x34($sp)
    jal SceneMemory
     sw $s0, 0x30($sp)
    lbu $v1, 0x60($s2)
    addu $a0, $v0, $zero
    li $v0, 0x1
    bnel $v1, $v0, 3f
     addu $a0, $zero, $zero
    lbu $v1, 0x5C6($a0)
    li $v0, 0x2
    bne $v1, $v0, 1f
     nop
    lbu $v0, 0x5C8($a0)
    addiu $v0, $v0, 0x1
    sb $v0, 0x61($s2)
    lbu $v1, 0x5C9($a0)
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    beql $v0, $v1, 2f
     sb $zero, 0x61($s2)
    j 2f
     nop
1:
    lbu $v0, 0x5C8($a0)
    addiu $v0, $v0, -0x1
    sb $v0, 0x61($s2)
    sll $v0, $v0, 24
    bgez $v0, 2f
     nop
    lbu $v0, 0x5C9($a0)
    addiu $v0, $v0, -0x1
    sb $v0, 0x61($s2)
2:
    lb $v0, 0x61($s2)
    addiu $a1, $s2, 0x3C
    addu $v0, $a0, $v0
    lbu $s0, 0x5CA($v0)
    li $a2, 0x20
    addu $a0, $s2, $zero
    jal memcpy
     andi $s0, $s0, 0x1F
    sll $s0, $s0, 24
    sra $s1, $s0, 24
    jal BoardListsFind
     addu $a0, $s1, $zero
    addu $a0, $s1, $zero
    jal BoardModelLoad
     sw $v0, 0x20($s2)
    addu $a0, $s1, $zero
    jal BoardPicturesLoad
     sw $v0, 0x24($s2)
    lui $v1, 0x5555                      # 0x55555556
    ori $v1, $v1, 0x5556
    mult $s1, $v1
    sra $s0, $s0, 31
    sw $v0, 0x28($s2)
    mfhi $a3
    subu $s0, $a3, $s0
    sll $s0, $s0, 24
    jal BoardPaintLoad
     sra $a0, $s0, 24
    sw $v0, 0x2C($s2)
    j 4f
     sb $zero, 0x60($s2)
3:
    jal ModelShow
     addu $a1, $s2, $zero
4:
    lui $a0, %hi(BoardShopBoardSlide)
    jal TaskSetStep
     addiu $a0, $a0, %lo(BoardShopBoardSlide)
    lw $ra, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8002F518 BoardShopBoardSlide
# WHAT IT DOES: Slides a board to its new spot.
# HOW: Four steps of a quarter; then it counts itself as arrived.
# Entry: the task. Exit: the shop's count of those that have arrived.
.section .text.BoardShopBoardSlide, "ax", @progbits
.globl BoardShopBoardSlide
BoardShopBoardSlide:
    addiu $sp, $sp, -0x40
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x38($sp)
    jal SceneMemory
     sw $s1, 0x34($sp)
    addu $a0, $s0, $zero
    addu $s1, $v0, $zero
    lbu $v0, 0x5C6($s1)
    addiu $a1, $s0, 0x3C
    lui $a3, 0x8                         # 0x00080000
    lui $a2, 0xFFF8                      # 0xFFF80000
    lw $v1, 0x50($s0)
    xori $v0, $v0, 0x2
    sltiu $v0, $v0, 0x1
    subu $v0, $zero, $v0
    and $v0, $v0, $a2
    or $v0, $v0, $a3
    addu $v1, $v1, $v0
    li $a2, 0x20
    jal memcpy
     sw $v1, 0x50($s0)
    lbu $v0, 0x60($s0)
    li $v1, 0x4
    addiu $v0, $v0, 0x1
    sb $v0, 0x60($s0)
    andi $v0, $v0, 0xFF
    bne $v0, $v1, 1f
     addu $a0, $zero, $zero
    sb $zero, 0x60($s0)
    lbu $v0, 0x5C7($s1)
    lui $a0, %hi(BoardShopBoardWait)
    addiu $a0, $a0, %lo(BoardShopBoardWait)
    addiu $v0, $v0, 0x1
    jal TaskSetStep
     sb $v0, 0x5C7($s1)
    addu $a0, $zero, $zero
1:
    jal ModelShow
     addu $a1, $s0, $zero
    lw $ra, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8002F5C8 BoardShopBoardWait
# WHAT IT DOES: Shows a board until the player may choose again.
# HOW: Then goes back to waiting for a slide.
# Entry: the task. Exit: nothing.
.section .text.BoardShopBoardWait, "ax", @progbits
.globl BoardShopBoardWait
BoardShopBoardWait:
    addiu $sp, $sp, -0x38
    sw $s0, 0x30($sp)
    sw $ra, 0x34($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v1, 0x5C5($v0)
    li $v0, 0x1
    bne $v1, $v0, 1f
     addu $a0, $zero, $zero
    lui $a0, %hi(BoardShopBoardStand)
    jal TaskSetStep
     addiu $a0, $a0, %lo(BoardShopBoardStand)
    addu $a0, $zero, $zero
1:
    jal ModelShow
     addu $a1, $s0, $zero
    lw $ra, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8002F614 BoardShopBoardEnd
# WHAT IT DOES: Gives back the board's shape and pictures.
# HOW: Frees the three files.
# Entry: the task. Exit: nothing.
.section .text.BoardShopBoardEnd, "ax", @progbits
.globl BoardShopBoardEnd
BoardShopBoardEnd:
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

# @routine 8002F658 BoardShopSpareStart
# WHAT IT DOES: Makes the board that slides out of the row, or into it, when more than three are for sale.
# HOW: Leans it as the others; it has no shape yet.
# Entry: the task. Exit: nothing.
.section .text.BoardShopSpareStart, "ax", @progbits
.globl BoardShopSpareStart
BoardShopSpareStart:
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
    lui $a0, %hi(BoardShopSpareEnd)
    addiu $a0, $a0, %lo(BoardShopSpareEnd)
    sb $zero, 0x60($s2)
    sw $zero, 0x20($s2)
    sw $zero, 0x24($s2)
    sw $zero, 0x28($s2)
    jal TaskSetEnd
     sw $zero, 0x2C($s2)
    lui $a0, %hi(BoardShopSpareWait)
    jal TaskSetStep
     addiu $a0, $a0, %lo(BoardShopSpareWait)
    lw $ra, 0x60($sp)
    lw $s3, 0x5C($sp)
    lw $s2, 0x58($sp)
    lw $s1, 0x54($sp)
    lw $s0, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 8002F72C BoardShopSpareWait
# WHAT IT DOES: Waits for the row to slide and loads the board that is then two places from the cursor.
# HOW: Starts at the spot on that side of the row and will move with it, going round at the ends of the list.
# Entry: the task. Exit: nothing.
.section .text.BoardShopSpareWait, "ax", @progbits
.globl BoardShopSpareWait
BoardShopSpareWait:
    addiu $sp, $sp, -0x20
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $a1, $v0, $zero
    lbu $v1, 0x5C5($a1)
    li $v0, 0x2
    bne $v1, $v0, 3f
     li $v0, 0x1
    lbu $v1, 0x5C6($a1)
    bne $v1, $v0, 1f
     lui $v0, 0xFFE0                      # 0xFFE00000
    lui $v0, 0x20                        # 0x00200000
    sw $v0, 0x50($s2)
    lui $v0, 0x8                         # 0x00080000
    sw $v0, 0x5C($s2)
    lbu $v0, 0x5C8($a1)
    addiu $v1, $v0, 0x2
    sb $v1, 0x61($s2)
    lbu $a0, 0x5C9($a1)
    sll $v0, $v1, 24
    sra $v0, $v0, 24
    slt $v0, $v0, $a0
    bne $v0, $zero, 2f
     subu $v0, $v1, $a0
    j 2f
     sb $v0, 0x61($s2)
1:
    sw $v0, 0x50($s2)
    lui $v0, 0xFFF8                      # 0xFFF80000
    sw $v0, 0x5C($s2)
    lbu $v0, 0x5C8($a1)
    addiu $v1, $v0, -0x2
    sll $v0, $v1, 24
    bgez $v0, 2f
     sb $v1, 0x61($s2)
    lbu $v0, 0x5C9($a1)
    addu $v0, $v0, $v1
    sb $v0, 0x61($s2)
2:
    lb $v0, 0x61($s2)
    addu $a0, $s2, $zero
    li $a2, 0x20
    addu $v0, $a1, $v0
    lbu $s1, 0x5CA($v0)
    jal memcpy
     addiu $a1, $s2, 0x3C
    andi $s1, $s1, 0x1F
    addu $s0, $s1, $zero
    jal BoardListsFind
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal BoardModelLoad
     sw $v0, 0x20($s2)
    addu $a0, $s0, $zero
    jal BoardPicturesLoad
     sw $v0, 0x24($s2)
    lui $v1, 0xAAAA                      # 0xAAAAAAAB
    ori $v1, $v1, 0xAAAB
    multu $s1, $v1
    sw $v0, 0x28($s2)
    mfhi $a3
    srl $a0, $a3, 1
    nop
    jal BoardPaintLoad
     andi $a0, $a0, 0xFF
    lui $a0, %hi(BoardShopSpareShow)
    addiu $a0, $a0, %lo(BoardShopSpareShow)
    jal TaskSetStep
     sw $v0, 0x2C($s2)
3:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8002F860 BoardShopSpareShow
# WHAT IT DOES: Shows the leaving board for one frame where it stands.
# HOW: So that it sets off with the others, which load at that time.
# Entry: the task. Exit: nothing.
.section .text.BoardShopSpareShow, "ax", @progbits
.globl BoardShopSpareShow
BoardShopSpareShow:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    addu $a1, $a0, $zero
    jal ModelShow
     addu $a0, $zero, $zero
    lui $a0, %hi(BoardShopSpareSlide)
    jal TaskSetStep
     addiu $a0, $a0, %lo(BoardShopSpareSlide)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8002F88C BoardShopSpareSlide
# WHAT IT DOES: Slides the leaving board out.
# HOW: After four steps it counts itself as arrived and gives its pictures back.
# Entry: the task. Exit: the shop's count of those that have arrived.
.section .text.BoardShopSpareSlide, "ax", @progbits
.globl BoardShopSpareSlide
BoardShopSpareSlide:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lw $v1, 0x50($s0)
    lw $a2, 0x5C($s0)
    addu $a0, $s0, $zero
    addiu $a1, $s0, 0x3C
    addu $s1, $v0, $zero
    addu $v1, $v1, $a2
    li $a2, 0x20
    jal memcpy
     sw $v1, 0x50($s0)
    lbu $v0, 0x60($s0)
    li $v1, 0x4
    addiu $v0, $v0, 0x1
    sb $v0, 0x60($s0)
    andi $v0, $v0, 0xFF
    bne $v0, $v1, 1f
     addu $a0, $zero, $zero
    lbu $v0, 0x5C7($s1)
    addiu $v0, $v0, 0x1
    sb $v0, 0x5C7($s1)
    lw $a0, 0x24($s0)
    jal BlockFree
     sb $zero, 0x60($s0)
    lw $a0, 0x28($s0)
    jal BlockFree
     sw $v0, 0x24($s0)
    lw $a0, 0x2C($s0)
    jal BlockFree
     sw $v0, 0x28($s0)
    lui $a0, %hi(BoardShopSpareRest)
    addiu $a0, $a0, %lo(BoardShopSpareRest)
    jal TaskRunStep
     sw $v0, 0x2C($s0)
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

# @routine 8002F948 BoardShopSpareRest
# WHAT IT DOES: Waits until the slide is over.
# HOW: Then waits for the next one, from this frame on.
# Entry: nothing. Exit: nothing.
.section .text.BoardShopSpareRest, "ax", @progbits
.globl BoardShopSpareRest
BoardShopSpareRest:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    lbu $v1, 0x5C5($v0)
    li $v0, 0x2
    beq $v1, $v0, 1f
     nop
    lui $a0, %hi(BoardShopSpareWait)
    jal TaskRunStep
     addiu $a0, $a0, %lo(BoardShopSpareWait)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8002F980 BoardShopSpareEnd
# WHAT IT DOES: Gives back the board's shape and pictures.
# HOW: Frees the three files.
# Entry: the task. Exit: nothing.
.section .text.BoardShopSpareEnd, "ax", @progbits
.globl BoardShopSpareEnd
BoardShopSpareEnd:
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
