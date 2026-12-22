# Drawing a rider: its shadow, its board with the design chosen for it, and the
# thirteen parts of its body, solid or see-through.

.set noreorder
.set noat
.set nomacro

# @routine 8007BE80 RiderShadowDraw
# WHAT IT DOES: Draws a rider's shadow on the ground.
# HOW: The first time in a frame it makes four vertices, one for each corner the
#   rider's code left, from the first corner on, and a matrix that moves them
#   there and a little up; the matrix gets 0x100 bytes though it needs 0x40.
#   Drawn as two pairs of triangles, seen from both sides, if the place is in
#   view.
# Entry: the rider. Exit: bit 8 of flags, set when the shadow could be made.
.section .text.RiderShadowDraw, "ax", @progbits
.globl RiderShadowDraw
RiderShadowDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    beq $t6, $zero, 3f
     sw $ra, 0x1C($sp)
    lw $t7, 0x2FC($a0)
    li $at, -0x101
    and $t8, $t7, $at
    sw $t8, 0x2FC($a0)
    jal MatrixHeapAlloc
     li $a0, 0x40
    beq $v0, $zero, 4f
     sw $v0, 0x498($s0)
    move $v0, $zero
    move $a0, $zero
    move $v1, $s0
    li $a2, 0x30
    li $a1, 0x30
1:
    lw $t9, 0x468($v1)
    lw $t1, 0x468($s0)
    lw $t4, 0x498($s0)
    subu $t2, $t9, $t1
    sra $t3, $t2, 14
    addu $t5, $t4, $v0
    sh $t3, 0x0($t5)
    lw $t7, 0x46C($s0)
    lw $t6, 0x46C($v1)
    lw $t1, 0x498($s0)
    subu $t8, $t6, $t7
    sra $t9, $t8, 14
    addu $t2, $t1, $v0
    sh $t9, 0x2($t2)
    lw $t3, 0x470($s0)
    lw $t4, 0x470($v1)
    lw $t7, 0x498($s0)
    subu $t5, $t4, $t3
    sra $t6, $t5, 14
    addu $t8, $t7, $v0
    sh $t6, 0x4($t8)
    lw $t1, 0x498($s0)
    addiu $a0, $a0, 0xC
    addu $t9, $t1, $v0
    sh $zero, 0x6($t9)
    lw $t2, 0x498($s0)
    addiu $v1, $v1, 0xC
    addu $t4, $t2, $v0
    sb $zero, 0xC($t4)
    lw $t3, 0x498($s0)
    nop
    addu $t5, $t3, $v0
    sb $zero, 0xD($t5)
    lw $t7, 0x498($s0)
    nop
    addu $t6, $t7, $v0
    sb $zero, 0xE($t6)
    lw $t8, 0x498($s0)
    nop
    addu $t1, $t8, $v0
    addiu $v0, $v0, 0x10
    bne $a0, $a2, 1b
     sb $a1, 0xF($t1)
    jal MatrixHeapAlloc
     li $a0, 0x100
    beq $v0, $zero, 4f
     sw $v0, 0x49C($s0)
    lui $t2, %hi(unit_matrix)
    addiu $t2, $t2, %lo(unit_matrix)
    lw $t9, 0x49C($s0)
    lui $v0, 0xFFFF                      # 0xFFFF0000
    ori $v1, $zero, 0xA000
    addiu $t3, $t2, 0x3C
2:
    lw $at, 0x0($t2)
    addiu $t2, $t2, 0xC
    sw $at, 0x0($t9)
    lw $at, -0x8($t2)
    addiu $t9, $t9, 0xC
    sw $at, -0x8($t9)
    lw $at, -0x4($t2)
    bne $t2, $t3, 2b
     sw $at, -0x4($t9)
    lw $at, 0x0($t2)
    nop
    sw $at, 0x0($t9)
    lw $t5, 0x46C($s0)
    lw $t1, 0x468($s0)
    addu $t7, $t5, $v1
    sra $t6, $t7, 16
    lw $t2, 0x49C($s0)
    andi $t8, $t6, 0xFFFF
    and $t4, $t1, $v0
    or $t3, $t8, $t4
    sw $t3, 0x18($t2)
    lw $t9, 0x470($s0)
    lw $t6, 0x49C($s0)
    and $t5, $t9, $v0
    ori $t7, $t5, 0x1
    sw $t7, 0x1C($t6)
    lw $t3, 0x468($s0)
    lw $t1, 0x46C($s0)
    sll $t2, $t3, 16
    addu $t8, $t1, $v1
    lw $t7, 0x49C($s0)
    andi $t4, $t8, 0xFFFF
    and $t9, $t2, $v0
    or $t5, $t4, $t9
    sw $t5, 0x38($t7)
    lw $t6, 0x470($s0)
    lw $t3, 0x49C($s0)
    sll $t1, $t6, 16
    and $t8, $t1, $v0
    sw $t8, 0x3C($t3)
    lw $t2, 0x2FC($s0)
    nop
    ori $t4, $t2, 0x100
    sw $t4, 0x2FC($s0)
3:
    jal ViewDrawsPoint
     addiu $a0, $s0, 0x468
    beq $v0, $zero, 5f
     lw $ra, 0x1C($sp)
    lw $t9, 0x2FC($s0)
    lui $v1, %hi(gfx_next)
    andi $t5, $t9, 0x100
    beq $t5, $zero, 4f
     addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t1, %hi(shadow_setup_dl)
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    addiu $t1, $t1, %lo(shadow_setup_dl)
    lui $t6, 0x600                       # 0x06000000
    sw $t6, 0x0($v0)
    sw $t1, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t3, 0x102                       # 0x01020040
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t3, $t3, 0x40
    sw $t3, 0x0($v0)
    lw $t2, 0x49C($s0)
    lui $t9, 0x400                       # 0x0400103F
    sw $t2, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t9, $t9, 0x103F
    addiu $t4, $v0, 0x8
    sw $t4, 0x0($v1)
    sw $t9, 0x0($v0)
    lw $t5, 0x498($s0)
    lui $t1, 0x2                         # 0x00020400
    sw $t5, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xB102                      # 0xB1020604
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t6, $t6, 0x604
    ori $t1, $t1, 0x400
    sw $t1, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t2, 0x4                         # 0x00040200
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t3, 0xB104                      # 0xB1040602
    ori $t3, $t3, 0x602
    ori $t2, $t2, 0x200
    sw $t2, 0x4($v0)
    sw $t3, 0x0($v0)
4:
    lw $ra, 0x1C($sp)
5:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8007C130 BoardDraw
# WHAT IT DOES: Draws a board with the design asked for.
# HOW: Loads the design, a picture of 64 by 64 in sixteen colours, then runs
#   the board's own display list.
# Entry: its matrix, which board, which design. Exit: nothing.
.section .text.BoardDraw, "ax", @progbits
.globl BoardDraw
BoardDraw:
    addiu $sp, $sp, -0x78
    sw $s0, 0x18($sp)
    lui $s0, %hi(gfx_next)
    addiu $s0, $s0, %lo(gfx_next)
    lw $v1, 0x0($s0)
    sw $ra, 0x1C($sp)
    addiu $t6, $v1, 0x8
    sw $a0, 0x78($sp)
    sw $a1, 0x7C($sp)
    sw $a2, 0x80($sp)
    sw $t6, 0x0($s0)
    lui $t7, 0xE700                      # 0xE7000000
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t9, 0xBC00                      # 0xBC000806
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($s0)
    ori $t9, $t9, 0x806
    lui $a0, %hi(loaded_blocks+0x18)
    sw $t9, 0x0($v1)
    lh $a0, %lo(loaded_blocks+0x18)($a0)
    jal MemoryAddress
     sw $v1, 0x68($sp)
    lw $a3, 0x68($sp)
    lui $t7, 0x102                       # 0x01020040
    sw $v0, 0x4($a3)
    lw $v1, 0x0($s0)
    ori $t7, $t7, 0x40
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s0)
    sw $t7, 0x0($v1)
    lw $t8, 0x78($sp)
    lui $a0, %hi(loaded_blocks+0x1A)
    sw $t8, 0x4($v1)
    lh $a0, %lo(loaded_blocks+0x1A)($a0)
    jal MemoryAddress
     nop
    lhu $a1, 0x82($sp)
    move $a0, $v0
    addiu $a2, $sp, 0x74
    jal SpriteFind
     addiu $a3, $sp, 0x70
    lw $v1, 0x0($s0)
    lui $t6, 0xFD50                      # 0xFD500000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s0)
    sw $t6, 0x0($v1)
    lw $t7, 0x74($sp)
    lui $t6, 0x708                       # 0x07080200
    sw $t7, 0x4($v1)
    lw $v1, 0x0($s0)
    ori $t6, $t6, 0x200
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($s0)
    lui $t9, 0xF550                      # 0xF5500000
    sw $t9, 0x0($v1)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t4, 0xE600                      # 0xE6000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    sw $zero, 0x4($v1)
    sw $t4, 0x0($v1)
    lw $v1, 0x0($s0)
    lui $t6, 0x73F                       # 0x073FF200
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($s0)
    ori $t6, $t6, 0xF200
    lui $t9, 0xF300                      # 0xF3000000
    sw $t9, 0x0($v1)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t5, 0xE700                      # 0xE7000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    sw $zero, 0x4($v1)
    sw $t5, 0x0($v1)
    lw $v1, 0x0($s0)
    lui $t6, 0x8                         # 0x00080200
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($s0)
    lui $t9, 0xF540                      # 0xF5400800
    ori $t9, $t9, 0x800
    ori $t6, $t6, 0x200
    sw $t6, 0x4($v1)
    sw $t9, 0x0($v1)
    lw $v1, 0x0($s0)
    lui $t9, 0xF                         # 0x000FC0FC
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    ori $t9, $t9, 0xC0FC
    lui $t8, 0xF200                      # 0xF2000000
    sw $t8, 0x0($v1)
    sw $t9, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t7, 0xFD10                      # 0xFD100000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s0)
    sw $t7, 0x0($v1)
    lw $t8, 0x70($sp)
    lui $t6, 0xE800                      # 0xE8000000
    sw $t8, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t8, 0xF500                      # 0xF5000000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s0)
    sw $zero, 0x4($v1)
    sw $t6, 0x0($v1)
    lw $v1, 0x0($s0)
    lui $t9, 0x700                       # 0x07000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    ori $t8, $t8, 0x100
    sw $t8, 0x0($v1)
    sw $t9, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t9, 0x703                       # 0x0703C000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s0)
    sw $zero, 0x4($v1)
    sw $t4, 0x0($v1)
    lw $v1, 0x0($s0)
    ori $t9, $t9, 0xC000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    lui $t8, 0xF000                      # 0xF0000000
    sw $t8, 0x0($v1)
    sw $t9, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t8, 0x600                       # 0x06000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s0)
    sw $zero, 0x4($v1)
    sw $t5, 0x0($v1)
    lw $v1, 0x0($s0)
    nop
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    sw $t8, 0x0($v1)
    lh $t9, 0x7E($sp)
    lui $t7, %hi(board_dls)
    sll $t6, $t9, 2
    addu $t7, $t7, $t6
    lw $t7, %lo(board_dls)($t7)
    nop
    sw $t7, 0x4($v1)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x78

# @routine 8007C38C BoardClearDraw
# WHAT IT DOES: Draws a board that can be seen through with the design asked for.
# HOW: Loads the design, a picture of 64 by 64 in sixteen colours, then runs
#   the board's own display list.
# Entry: its matrix, which board, which design. Exit: nothing.
.section .text.BoardClearDraw, "ax", @progbits
.globl BoardClearDraw
BoardClearDraw:
    addiu $sp, $sp, -0x78
    sw $s0, 0x18($sp)
    lui $s0, %hi(gfx_next)
    addiu $s0, $s0, %lo(gfx_next)
    lw $v1, 0x0($s0)
    sw $ra, 0x1C($sp)
    addiu $t6, $v1, 0x8
    sw $a0, 0x78($sp)
    sw $a1, 0x7C($sp)
    sw $a2, 0x80($sp)
    sw $t6, 0x0($s0)
    lui $t7, 0xE700                      # 0xE7000000
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t9, 0xBC00                      # 0xBC000806
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($s0)
    ori $t9, $t9, 0x806
    lui $a0, %hi(loaded_blocks+0x18)
    sw $t9, 0x0($v1)
    lh $a0, %lo(loaded_blocks+0x18)($a0)
    jal MemoryAddress
     sw $v1, 0x68($sp)
    lw $a3, 0x68($sp)
    lui $t7, 0x102                       # 0x01020040
    sw $v0, 0x4($a3)
    lw $v1, 0x0($s0)
    ori $t7, $t7, 0x40
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s0)
    sw $t7, 0x0($v1)
    lw $t8, 0x78($sp)
    lui $a0, %hi(loaded_blocks+0x1A)
    sw $t8, 0x4($v1)
    lh $a0, %lo(loaded_blocks+0x1A)($a0)
    jal MemoryAddress
     nop
    lhu $a1, 0x82($sp)
    move $a0, $v0
    addiu $a2, $sp, 0x74
    jal SpriteFind
     addiu $a3, $sp, 0x70
    lw $v1, 0x0($s0)
    lui $t6, 0xFD50                      # 0xFD500000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s0)
    sw $t6, 0x0($v1)
    lw $t7, 0x74($sp)
    lui $t6, 0x708                       # 0x07080200
    sw $t7, 0x4($v1)
    lw $v1, 0x0($s0)
    ori $t6, $t6, 0x200
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($s0)
    lui $t9, 0xF550                      # 0xF5500000
    sw $t9, 0x0($v1)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t4, 0xE600                      # 0xE6000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    sw $zero, 0x4($v1)
    sw $t4, 0x0($v1)
    lw $v1, 0x0($s0)
    lui $t6, 0x73F                       # 0x073FF200
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($s0)
    ori $t6, $t6, 0xF200
    lui $t9, 0xF300                      # 0xF3000000
    sw $t9, 0x0($v1)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t5, 0xE700                      # 0xE7000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    sw $zero, 0x4($v1)
    sw $t5, 0x0($v1)
    lw $v1, 0x0($s0)
    lui $t6, 0x8                         # 0x00080200
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($s0)
    lui $t9, 0xF540                      # 0xF5400800
    ori $t9, $t9, 0x800
    ori $t6, $t6, 0x200
    sw $t6, 0x4($v1)
    sw $t9, 0x0($v1)
    lw $v1, 0x0($s0)
    lui $t9, 0xF                         # 0x000FC0FC
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    ori $t9, $t9, 0xC0FC
    lui $t8, 0xF200                      # 0xF2000000
    sw $t8, 0x0($v1)
    sw $t9, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t7, 0xFD10                      # 0xFD100000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s0)
    sw $t7, 0x0($v1)
    lw $t8, 0x70($sp)
    lui $t6, 0xE800                      # 0xE8000000
    sw $t8, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t8, 0xF500                      # 0xF5000000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s0)
    sw $zero, 0x4($v1)
    sw $t6, 0x0($v1)
    lw $v1, 0x0($s0)
    lui $t9, 0x700                       # 0x07000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    ori $t8, $t8, 0x100
    sw $t8, 0x0($v1)
    sw $t9, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t9, 0x703                       # 0x0703C000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s0)
    sw $zero, 0x4($v1)
    sw $t4, 0x0($v1)
    lw $v1, 0x0($s0)
    ori $t9, $t9, 0xC000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    lui $t8, 0xF000                      # 0xF0000000
    sw $t8, 0x0($v1)
    sw $t9, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t8, 0x600                       # 0x06000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s0)
    sw $zero, 0x4($v1)
    sw $t5, 0x0($v1)
    lw $v1, 0x0($s0)
    nop
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    sw $t8, 0x0($v1)
    lh $t9, 0x7E($sp)
    lui $t7, %hi(board_clear_dls)
    sll $t6, $t9, 2
    addu $t7, $t7, $t6
    lw $t7, %lo(board_clear_dls)($t7)
    nop
    sw $t7, 0x4($v1)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x78

# @routine 8007C5E8 RiderDraw
# WHAT IT DOES: Draws a rider.
# HOW: The first time in a frame it makes a matrix for each part; if one cannot
#   be had the rider is not drawn. The board always, the thirteen parts of
#   the body only while the rider is not hidden, and every other frame while flicker_timer runs
#   out at either end, so that it flickers.
# Entry: the rider. Exit: bit 7 of flags, set when the matrices were made.
.section .text.RiderDraw, "ax", @progbits
.globl RiderDraw
RiderDraw:
    addiu $sp, $sp, -0x30
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    sw $s5, 0x28($sp)
    sw $s2, 0x1C($sp)
    move $s2, $a0
    sw $ra, 0x2C($sp)
    sw $s4, 0x24($sp)
    sw $s3, 0x20($sp)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    beq $t6, $zero, 3f
     move $s5, $a0
    lw $t7, 0x2FC($a0)
    lh $t9, 0x450($a0)
    ori $t8, $t7, 0x80
    sw $t8, 0x2FC($a0)
    blez $t9, 3f
     move $s3, $zero
    move $s0, $a0
    addiu $s1, $a0, 0x94
    li $s4, -0x81
1:
    jal MatrixMake
     move $a0, $s1
    bne $v0, $zero, 2f
     sw $v0, 0x530($s0)
    lw $t5, 0x2FC($s2)
    nop
    and $t6, $t5, $s4
    sw $t6, 0x2FC($s2)
2:
    lh $t7, 0x450($s5)
    addiu $s3, $s3, 0x1
    slt $at, $s3, $t7
    addiu $s0, $s0, 0x4
    bne $at, $zero, 1b
     addiu $s1, $s1, 0x20
3:
    lw $t8, 0x2FC($s2)
    nop
    andi $t9, $t8, 0x80
    beq $t9, $zero, 7f
     lw $ra, 0x2C($sp)
    lw $a0, 0x530($s2)
    lbu $a1, 0x11($s2)
    lbu $a2, 0x12($s2)
    jal BoardDraw
     nop
    lh $v0, 0x320($s2)
    nop
    beq $v0, $zero, 5f
     slti $at, $v0, 0xA5
    beq $at, $zero, 4f
     lui $t5, %hi(frames_built)
    slti $at, $v0, 0x10
    beq $at, $zero, 7f
     lw $ra, 0x2C($sp)
4:
    lh $t5, %lo(frames_built)($t5)
    nop
    andi $t6, $t5, 0x1
    bne $t6, $zero, 7f
     lw $ra, 0x2C($sp)
5:
    lw $t7, 0x2FC($s2)
    lui $a1, %hi(gfx_next)
    sll $t8, $t7, 9
    bltz $t8, 6f
     addiu $a1, $a1, %lo(gfx_next)
    lw $v1, 0x0($a1)
    lui $t5, 0xE700                      # 0xE7000000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    sw $zero, 0x4($v1)
    sw $t5, 0x0($v1)
    lw $s0, 0x0($a1)
    lui $t7, 0xBC00                      # 0xBC000806
    addiu $t6, $s0, 0x8
    sw $t6, 0x0($a1)
    ori $t7, $t7, 0x806
    sw $t7, 0x0($s0)
    lhu $t8, 0x0($s2)
    lui $s3, %hi(loaded_blocks)
    addiu $s3, $s3, %lo(loaded_blocks)
    sll $t9, $t8, 1
    addu $t5, $s3, $t9
    lh $a0, 0x1C($t5)
    jal MemoryAddress
     nop
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($s0)
    lw $s1, 0x0($a1)
    lui $t7, 0xBC00                      # 0xBC000C06
    addiu $t6, $s1, 0x8
    sw $t6, 0x0($a1)
    ori $t7, $t7, 0xC06
    sw $t7, 0x0($s1)
    lhu $t8, 0x0($s2)
    nop
    sll $t9, $t8, 1
    addu $t5, $s3, $t9
    lh $a0, 0x24($t5)
    jal MemoryAddress
     nop
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($s1)
    lw $v1, 0x0($a1)
    lui $a0, 0x102                       # 0x01020040
    addiu $t6, $v1, 0x8
    ori $a0, $a0, 0x40
    sw $t6, 0x0($a1)
    sw $a0, 0x0($v1)
    lw $t7, 0x534($s2)
    lui $a2, 0x600                       # 0x06000000
    sw $t7, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t6, %hi(rider_hips_dls)
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    sw $a2, 0x0($v1)
    lbu $t9, 0x10($s2)
    nop
    sll $t5, $t9, 2
    addu $t6, $t6, $t5
    lw $t6, %lo(rider_hips_dls)($t6)
    nop
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    sw $a0, 0x0($v1)
    lw $t8, 0x538($s2)
    lui $t7, %hi(rider_right_thigh_dls)
    sw $t8, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    sw $a2, 0x0($v1)
    lbu $t5, 0x10($s2)
    nop
    sll $t6, $t5, 2
    addu $t7, $t7, $t6
    lw $t7, %lo(rider_right_thigh_dls)($t7)
    nop
    sw $t7, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    sw $a0, 0x0($v1)
    lw $t9, 0x53C($s2)
    lui $t8, %hi(rider_right_shin_dls)
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($a1)
    sw $a2, 0x0($v1)
    lbu $t6, 0x10($s2)
    nop
    sll $t7, $t6, 2
    addu $t8, $t8, $t7
    lw $t8, %lo(rider_right_shin_dls)($t8)
    nop
    sw $t8, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    sw $a0, 0x0($v1)
    lw $t5, 0x540($s2)
    lui $t9, %hi(rider_left_thigh_dls)
    sw $t5, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    sw $a2, 0x0($v1)
    lbu $t7, 0x10($s2)
    nop
    sll $t8, $t7, 2
    addu $t9, $t9, $t8
    lw $t9, %lo(rider_left_thigh_dls)($t9)
    nop
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($a1)
    sw $a0, 0x0($v1)
    lw $t6, 0x544($s2)
    lui $t5, %hi(rider_left_shin_dls)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    sw $a2, 0x0($v1)
    lbu $t8, 0x10($s2)
    nop
    sll $t9, $t8, 2
    addu $t5, $t5, $t9
    lw $t5, %lo(rider_left_shin_dls)($t5)
    nop
    sw $t5, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    sw $a0, 0x0($v1)
    lw $t7, 0x548($s2)
    lui $t6, %hi(rider_torso_dls)
    sw $t7, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    sw $a2, 0x0($v1)
    lbu $t9, 0x10($s2)
    nop
    sll $t5, $t9, 2
    addu $t6, $t6, $t5
    lw $t6, %lo(rider_torso_dls)($t6)
    nop
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    sw $a0, 0x0($v1)
    lw $t8, 0x54C($s2)
    lui $t7, %hi(rider_head_dls)
    sw $t8, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    sw $a2, 0x0($v1)
    lbu $t5, 0x10($s2)
    nop
    sll $t6, $t5, 2
    addu $t7, $t7, $t6
    lw $t7, %lo(rider_head_dls)($t7)
    nop
    sw $t7, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    sw $a0, 0x0($v1)
    lw $t9, 0x550($s2)
    lui $t8, %hi(rider_right_arm_dls)
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($a1)
    sw $a2, 0x0($v1)
    lbu $t6, 0x10($s2)
    nop
    sll $t7, $t6, 2
    addu $t8, $t8, $t7
    lw $t8, %lo(rider_right_arm_dls)($t8)
    nop
    sw $t8, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    sw $a0, 0x0($v1)
    lw $t5, 0x554($s2)
    lui $t9, %hi(rider_right_hand_dls)
    sw $t5, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    sw $a2, 0x0($v1)
    lbu $t7, 0x10($s2)
    nop
    sll $t8, $t7, 2
    addu $t9, $t9, $t8
    lw $t9, %lo(rider_right_hand_dls)($t9)
    nop
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($a1)
    sw $a0, 0x0($v1)
    lw $t6, 0x558($s2)
    lui $t5, %hi(rider_left_arm_dls)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    sw $a2, 0x0($v1)
    lbu $t8, 0x10($s2)
    nop
    sll $t9, $t8, 2
    addu $t5, $t5, $t9
    lw $t5, %lo(rider_left_arm_dls)($t5)
    nop
    sw $t5, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    sw $a0, 0x0($v1)
    lw $t7, 0x55C($s2)
    lui $t6, %hi(rider_left_hand_dls)
    sw $t7, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    sw $a2, 0x0($v1)
    lbu $t9, 0x10($s2)
    nop
    sll $t5, $t9, 2
    addu $t6, $t6, $t5
    lw $t6, %lo(rider_left_hand_dls)($t6)
    nop
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    sw $a0, 0x0($v1)
    lw $t8, 0x560($s2)
    lui $t7, %hi(rider_right_boot_dls)
    sw $t8, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    sw $a2, 0x0($v1)
    lbu $t5, 0x10($s2)
    nop
    sll $t6, $t5, 2
    addu $t7, $t7, $t6
    lw $t7, %lo(rider_right_boot_dls)($t7)
    nop
    sw $t7, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    sw $a0, 0x0($v1)
    lw $t9, 0x564($s2)
    lui $t8, %hi(rider_left_boot_dls)
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($a1)
    sw $a2, 0x0($v1)
    lbu $t6, 0x10($s2)
    nop
    sll $t7, $t6, 2
    addu $t8, $t8, $t7
    lw $t8, %lo(rider_left_boot_dls)($t8)
    nop
    sw $t8, 0x4($v1)
6:
    lw $ra, 0x2C($sp)
7:
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    lw $s4, 0x24($sp)
    lw $s5, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8007CBC0 RiderClearDraw
# WHAT IT DOES: Draws a rider that can be seen through, fading in and out.
# HOW: As RiderDraw with the parts' other display lists; the alpha goes up
#   and down between 0x26 and 0x62 every 32 frames.
# Entry: the rider. Exit: bit 7 of flags, set when the matrices were made.
.section .text.RiderClearDraw, "ax", @progbits
.globl RiderClearDraw
RiderClearDraw:
    addiu $sp, $sp, -0x30
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    sw $s5, 0x28($sp)
    sw $s2, 0x1C($sp)
    move $s2, $a0
    sw $ra, 0x2C($sp)
    sw $s4, 0x24($sp)
    sw $s3, 0x20($sp)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    beq $t6, $zero, 3f
     move $s5, $a0
    lw $t7, 0x2FC($a0)
    lh $t9, 0x450($a0)
    ori $t8, $t7, 0x80
    sw $t8, 0x2FC($a0)
    blez $t9, 3f
     move $s3, $zero
    move $s0, $a0
    addiu $s1, $a0, 0x94
    li $s4, -0x81
1:
    jal MatrixMake
     move $a0, $s1
    bne $v0, $zero, 2f
     sw $v0, 0x530($s0)
    lw $t4, 0x2FC($s2)
    nop
    and $t5, $t4, $s4
    sw $t5, 0x2FC($s2)
2:
    lh $t6, 0x450($s5)
    addiu $s3, $s3, 0x1
    slt $at, $s3, $t6
    addiu $s0, $s0, 0x4
    bne $at, $zero, 1b
     addiu $s1, $s1, 0x20
3:
    lw $t7, 0x2FC($s2)
    lui $v0, %hi(frames_built)
    andi $t8, $t7, 0x80
    beq $t8, $zero, 5f
     lui $s0, %hi(gfx_next)
    lh $v0, %lo(frames_built)($v0)
    addiu $s0, $s0, %lo(gfx_next)
    andi $t9, $v0, 0x1F
    slti $at, $t9, 0x10
    bne $at, $zero, 4f
     move $v0, $t9
    li $t4, 0x1F
    subu $v0, $t4, $t9
4:
    lw $v1, 0x0($s0)
    sll $t5, $v0, 2
    addiu $t6, $v1, 0x8
    addiu $v0, $t5, 0x26
    sw $t6, 0x0($s0)
    andi $t8, $v0, 0xFF
    lui $t7, 0xFA00                      # 0xFA000000
    sw $t7, 0x0($v1)
    sw $t8, 0x4($v1)
    lbu $a2, 0x12($s2)
    lbu $a1, 0x11($s2)
    lw $a0, 0x530($s2)
    jal BoardClearDraw
     nop
    lw $t9, 0x2FC($s2)
    lui $s4, %hi(loaded_blocks)
    sll $t4, $t9, 9
    bltz $t4, 5f
     lui $t6, 0xE700                      # 0xE7000000
    lw $v1, 0x0($s0)
    lui $t8, 0xBC00                      # 0xBC000806
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($s0)
    sw $zero, 0x4($v1)
    sw $t6, 0x0($v1)
    lw $s1, 0x0($s0)
    ori $t8, $t8, 0x806
    addiu $t7, $s1, 0x8
    sw $t7, 0x0($s0)
    sw $t8, 0x0($s1)
    lhu $t9, 0x0($s2)
    addiu $s4, $s4, %lo(loaded_blocks)
    sll $t4, $t9, 1
    addu $t5, $s4, $t4
    lh $a0, 0x1C($t5)
    jal MemoryAddress
     nop
    sw $v0, 0x4($s1)
    lw $s3, 0x0($s0)
    lui $t7, 0xBC00                      # 0xBC000C06
    addiu $t6, $s3, 0x8
    sw $t6, 0x0($s0)
    ori $t7, $t7, 0xC06
    sw $t7, 0x0($s3)
    lhu $t8, 0x0($s2)
    nop
    sll $t9, $t8, 1
    addu $t4, $s4, $t9
    lh $a0, 0x24($t4)
    jal MemoryAddress
     nop
    sw $v0, 0x4($s3)
    lw $v1, 0x0($s0)
    lui $a0, 0x102                       # 0x01020040
    addiu $t5, $v1, 0x8
    ori $a0, $a0, 0x40
    sw $t5, 0x0($s0)
    sw $a0, 0x0($v1)
    lw $t6, 0x534($s2)
    lui $a1, 0x600                       # 0x06000000
    sw $t6, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t4, %hi(rider_hips_clear_dls)
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    sw $a1, 0x0($v1)
    lbu $t8, 0x10($s2)
    nop
    sll $t9, $t8, 2
    addu $t4, $t4, $t9
    lw $t4, %lo(rider_hips_clear_dls)($t4)
    nop
    sw $t4, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t4, %hi(rider_right_thigh_clear_dls)
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($s0)
    sw $a0, 0x0($v1)
    lw $t6, 0x538($s2)
    nop
    sw $t6, 0x4($v1)
    lw $v1, 0x0($s0)
    nop
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    sw $a1, 0x0($v1)
    lbu $t8, 0x10($s2)
    nop
    sll $t9, $t8, 2
    addu $t4, $t4, $t9
    lw $t4, %lo(rider_right_thigh_clear_dls)($t4)
    nop
    sw $t4, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t4, %hi(rider_right_shin_clear_dls)
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($s0)
    sw $a0, 0x0($v1)
    lw $t6, 0x53C($s2)
    nop
    sw $t6, 0x4($v1)
    lw $v1, 0x0($s0)
    nop
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    sw $a1, 0x0($v1)
    lbu $t8, 0x10($s2)
    nop
    sll $t9, $t8, 2
    addu $t4, $t4, $t9
    lw $t4, %lo(rider_right_shin_clear_dls)($t4)
    nop
    sw $t4, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t4, %hi(rider_left_thigh_clear_dls)
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($s0)
    sw $a0, 0x0($v1)
    lw $t6, 0x540($s2)
    nop
    sw $t6, 0x4($v1)
    lw $v1, 0x0($s0)
    nop
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    sw $a1, 0x0($v1)
    lbu $t8, 0x10($s2)
    nop
    sll $t9, $t8, 2
    addu $t4, $t4, $t9
    lw $t4, %lo(rider_left_thigh_clear_dls)($t4)
    nop
    sw $t4, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t4, %hi(rider_left_shin_clear_dls)
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($s0)
    sw $a0, 0x0($v1)
    lw $t6, 0x544($s2)
    nop
    sw $t6, 0x4($v1)
    lw $v1, 0x0($s0)
    nop
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    sw $a1, 0x0($v1)
    lbu $t8, 0x10($s2)
    nop
    sll $t9, $t8, 2
    addu $t4, $t4, $t9
    lw $t4, %lo(rider_left_shin_clear_dls)($t4)
    nop
    sw $t4, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t4, %hi(rider_torso_clear_dls)
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($s0)
    sw $a0, 0x0($v1)
    lw $t6, 0x548($s2)
    nop
    sw $t6, 0x4($v1)
    lw $v1, 0x0($s0)
    nop
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    sw $a1, 0x0($v1)
    lbu $t8, 0x10($s2)
    nop
    sll $t9, $t8, 2
    addu $t4, $t4, $t9
    lw $t4, %lo(rider_torso_clear_dls)($t4)
    nop
    sw $t4, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t4, %hi(rider_head_clear_dls)
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($s0)
    sw $a0, 0x0($v1)
    lw $t6, 0x54C($s2)
    nop
    sw $t6, 0x4($v1)
    lw $v1, 0x0($s0)
    nop
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    sw $a1, 0x0($v1)
    lbu $t8, 0x10($s2)
    nop
    sll $t9, $t8, 2
    addu $t4, $t4, $t9
    lw $t4, %lo(rider_head_clear_dls)($t4)
    nop
    sw $t4, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t4, %hi(rider_right_arm_clear_dls)
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($s0)
    sw $a0, 0x0($v1)
    lw $t6, 0x550($s2)
    nop
    sw $t6, 0x4($v1)
    lw $v1, 0x0($s0)
    nop
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    sw $a1, 0x0($v1)
    lbu $t8, 0x10($s2)
    nop
    sll $t9, $t8, 2
    addu $t4, $t4, $t9
    lw $t4, %lo(rider_right_arm_clear_dls)($t4)
    nop
    sw $t4, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t4, %hi(rider_right_hand_clear_dls)
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($s0)
    sw $a0, 0x0($v1)
    lw $t6, 0x554($s2)
    nop
    sw $t6, 0x4($v1)
    lw $v1, 0x0($s0)
    nop
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    sw $a1, 0x0($v1)
    lbu $t8, 0x10($s2)
    nop
    sll $t9, $t8, 2
    addu $t4, $t4, $t9
    lw $t4, %lo(rider_right_hand_clear_dls)($t4)
    nop
    sw $t4, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t4, %hi(rider_left_arm_clear_dls)
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($s0)
    sw $a0, 0x0($v1)
    lw $t6, 0x558($s2)
    nop
    sw $t6, 0x4($v1)
    lw $v1, 0x0($s0)
    nop
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    sw $a1, 0x0($v1)
    lbu $t8, 0x10($s2)
    nop
    sll $t9, $t8, 2
    addu $t4, $t4, $t9
    lw $t4, %lo(rider_left_arm_clear_dls)($t4)
    nop
    sw $t4, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t4, %hi(rider_left_hand_clear_dls)
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($s0)
    sw $a0, 0x0($v1)
    lw $t6, 0x55C($s2)
    nop
    sw $t6, 0x4($v1)
    lw $v1, 0x0($s0)
    nop
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    sw $a1, 0x0($v1)
    lbu $t8, 0x10($s2)
    nop
    sll $t9, $t8, 2
    addu $t4, $t4, $t9
    lw $t4, %lo(rider_left_hand_clear_dls)($t4)
    nop
    sw $t4, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t4, %hi(rider_right_boot_clear_dls)
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($s0)
    sw $a0, 0x0($v1)
    lw $t6, 0x560($s2)
    nop
    sw $t6, 0x4($v1)
    lw $v1, 0x0($s0)
    nop
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    sw $a1, 0x0($v1)
    lbu $t8, 0x10($s2)
    nop
    sll $t9, $t8, 2
    addu $t4, $t4, $t9
    lw $t4, %lo(rider_right_boot_clear_dls)($t4)
    nop
    sw $t4, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t4, %hi(rider_left_boot_clear_dls)
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($s0)
    sw $a0, 0x0($v1)
    lw $t6, 0x564($s2)
    nop
    sw $t6, 0x4($v1)
    lw $v1, 0x0($s0)
    nop
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    sw $a1, 0x0($v1)
    lbu $t8, 0x10($s2)
    nop
    sll $t9, $t8, 2
    addu $t4, $t4, $t9
    lw $t4, %lo(rider_left_boot_clear_dls)($t4)
    nop
    sw $t4, 0x4($v1)
5:
    lw $ra, 0x2C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    lw $s4, 0x24($sp)
    lw $s5, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30
