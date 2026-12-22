# The players' windows on the board menu for two to four players.

.set noreorder
.set noat
.set nomacro

# @routine 80028354 PlayerWindowsDraw
# WHAT IT DOES: Draws the windows: a frame of tiles in each player's colour with
#   his number. With three players the fourth window is dim and marked as empty.
# HOW: Two wide windows for two players, else four narrow ones. The top edge,
#   the two sides and the bottom edge are laid tile by tile.
# Entry: the windows. Exit: nothing.
.section .text.PlayerWindowsDraw, "ax", @progbits
.globl PlayerWindowsDraw
PlayerWindowsDraw:
    addiu $sp, $sp, -0x88
    lui $v1, %hi(player_count)
    addiu $v1, $v1, %lo(player_count)
    lbu $t6, 0x0($v1)
    sw $fp, 0x50($sp)
    li $at, 0x2
    move $fp, $a0
    sw $ra, 0x54($sp)
    sw $s7, 0x4C($sp)
    sw $s6, 0x48($sp)
    sw $s5, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    bne $t6, $at, 1f
     sw $s0, 0x30($sp)
    li $t7, 0x2
    b 2f
     sw $t7, 0x70($sp)
1:
    li $t8, 0x4
    sw $t8, 0x70($sp)
2:
    lw $t9, 0x70($sp)
    move $v0, $zero
    blez $t9, 16f
     move $s2, $fp
    lui $s7, %hi(loaded_blocks)
    addiu $s7, $s7, %lo(loaded_blocks)
3:
    lui $v1, %hi(player_count)
    addiu $v1, $v1, %lo(player_count)
    lbu $t0, 0x0($v1)
    move $s1, $zero
    bne $v0, $t0, 4f
     li $s6, 0x100
    b 4f
     li $s6, 0xC0
4:
    bne $v0, $zero, 5f
     addiu $s5, $v0, 0x5
    b 6f
     li $s5, 0x2
5:
    andi $t1, $s5, 0xFF
    move $s5, $t1
6:
    lh $a0, 0x42($s7)
    jal MemoryAddress
     sw $v0, 0x80($sp)
    lh $a0, 0x18($s2)
    lh $a1, 0x20($s2)
    li $t2, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    sw $s5, 0x20($sp)
    sw $s6, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x22
    lui $t4, %hi(player_count)
    lbu $t4, %lo(player_count)($t4)
    li $at, 0x2
    bne $t4, $at, 7f
     li $s3, 0x3
    b 7f
     li $s3, 0xB
7:
    blez $s3, 9f
     li $s4, 0x38
8:
    lh $a0, 0x42($s7)
    jal MemoryAddress
     nop
    lh $t5, 0x18($s2)
    lh $a1, 0x20($s2)
    addu $a0, $t5, $s4
    sll $t6, $a0, 16
    li $t8, 0x20
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    sra $a0, $t6, 16
    sw $s5, 0x20($sp)
    sw $s6, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x23
    addiu $s1, $s1, 0x1
    bne $s1, $s3, 8b
     addiu $s4, $s4, 0x10
9:
    lh $a0, 0x42($s7)
    jal MemoryAddress
     nop
    lh $t0, 0x18($s2)
    lh $a1, 0x20($s2)
    addu $a0, $t0, $s4
    sll $t1, $a0, 16
    li $t3, 0x20
    li $t4, 0x20
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    sra $a0, $t1, 16
    sw $s5, 0x20($sp)
    sw $s6, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x24
    lui $t5, %hi(player_count)
    lbu $t5, %lo(player_count)($t5)
    li $at, 0x2
    bne $t5, $at, 10f
     move $s0, $zero
    b 11f
     li $s4, 0xF8
10:
    li $s4, 0x78
11:
    lh $a0, 0x42($s7)
    jal MemoryAddress
     nop
    lh $t6, 0x20($s2)
    lh $a0, 0x18($s2)
    addu $a1, $t6, $s0
    addiu $a1, $a1, 0x10
    sll $t7, $a1, 16
    li $t9, 0x20
    li $t0, 0x20
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    sra $a1, $t7, 16
    sw $s5, 0x20($sp)
    sw $s6, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x25
    lh $a0, 0x42($s7)
    jal MemoryAddress
     nop
    lh $t1, 0x18($s2)
    lh $t4, 0x20($s2)
    addu $a0, $t1, $s4
    addu $a1, $t4, $s0
    addiu $a1, $a1, 0x10
    sll $t5, $a1, 16
    sll $t2, $a0, 16
    li $t7, 0x20
    li $t8, 0x20
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    sra $a0, $t2, 16
    sra $a1, $t5, 16
    sw $s5, 0x20($sp)
    sw $s6, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x26
    addiu $s0, $s0, 0x10
    slti $at, $s0, 0x40
    bne $at, $zero, 11b
     nop
    lh $a0, 0x42($s7)
    jal MemoryAddress
     nop
    lh $a1, 0x20($s2)
    lh $a0, 0x18($s2)
    addiu $a1, $a1, 0x50
    sll $t9, $a1, 16
    li $t1, 0x20
    li $t2, 0x20
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    sra $a1, $t9, 16
    sw $s5, 0x20($sp)
    sw $s6, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x27
    lui $t3, %hi(player_count)
    lbu $t3, %lo(player_count)($t3)
    li $at, 0x2
    bne $t3, $at, 12f
     li $s3, 0x6
    b 12f
     li $s3, 0xE
12:
    blez $s3, 14f
     move $s1, $zero
    move $s0, $zero
13:
    lh $a0, 0x42($s7)
    jal MemoryAddress
     nop
    lh $t4, 0x18($s2)
    lh $a1, 0x20($s2)
    addu $a0, $t4, $s0
    addiu $a0, $a0, 0x10
    addiu $a1, $a1, 0x50
    sll $t7, $a1, 16
    sll $t5, $a0, 16
    li $t9, 0x20
    li $t0, 0x20
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    sra $a0, $t5, 16
    sra $a1, $t7, 16
    sw $s5, 0x20($sp)
    sw $s6, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x28
    addiu $s1, $s1, 0x1
    bne $s1, $s3, 13b
     addiu $s0, $s0, 0x10
14:
    lh $a0, 0x42($s7)
    jal MemoryAddress
     nop
    lh $t1, 0x18($s2)
    lh $a1, 0x20($s2)
    addu $a0, $t1, $s4
    addiu $a0, $a0, -0x8
    addiu $a1, $a1, 0x50
    sll $t4, $a1, 16
    sll $t2, $a0, 16
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sra $a0, $t2, 16
    sra $a1, $t4, 16
    sw $s5, 0x20($sp)
    sw $s6, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x29
    lw $s0, 0x80($sp)
    lui $a1, %hi(D_800E0DB8)
    addiu $s0, $s0, 0x1
    move $a2, $s0
    addiu $a1, $a1, %lo(D_800E0DB8)
    jal sprintf
     addiu $a0, $sp, 0x6C
    lh $a0, 0x18($s2)
    lh $a1, 0x20($s2)
    addiu $a0, $a0, 0x34
    addiu $a1, $a1, 0x2
    sll $t0, $a1, 16
    sll $t8, $a0, 16
    sra $a0, $t8, 16
    sra $a1, $t0, 16
    sw $s6, 0x10($sp)
    addiu $a2, $sp, 0x6C
    jal AsciiTextDraw
     move $a3, $zero
    li $at, 0xC0
    bne $s6, $at, 15f
     lw $t9, 0x70($sp)
    lh $a0, 0x3E($s7)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x20($s2)
    addiu $a0, $a0, 0x2
    addiu $a1, $a1, 0x24
    sll $t4, $a1, 16
    sll $t2, $a0, 16
    li $t6, 0x20
    li $t7, 0x20
    li $t8, 0xF0
    sw $t8, 0x1C($sp)
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sra $a0, $t2, 16
    sra $a1, $t4, 16
    sw $zero, 0x20($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x90
    lw $t9, 0x70($sp)
15:
    move $v0, $s0
    addiu $s2, $s2, 0x2
    bne $s0, $t9, 3b
     sw $s0, 0x80($sp)
16:
    lw $ra, 0x54($sp)
    lw $s0, 0x30($sp)
    lw $s1, 0x34($sp)
    lw $s2, 0x38($sp)
    lw $s3, 0x3C($sp)
    lw $s4, 0x40($sp)
    lw $s5, 0x44($sp)
    lw $s6, 0x48($sp)
    lw $s7, 0x4C($sp)
    lw $fp, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0x88

# @routine 800287EC PlayerWindowsUpdate
# WHAT IT DOES: Moves the windows in along slanted lines and out the same way;
#   makes the boards and the lists when the last window stands.
# HOW: Each frame takes 0x18 steps of one dot across; a sum tells when a step down
#   is due, as in drawing a line. A window leaves when its player's menu_stage is 4. When
#   the first window is out all of them are stopped.
# Entry: the windows. Exit: nothing; menu_object_b and menu_object_c get the boards. The object
#   is not freed here.
.section .text.PlayerWindowsUpdate, "ax", @progbits
.globl PlayerWindowsUpdate
PlayerWindowsUpdate:
    addiu $sp, $sp, -0x70
    sw $fp, 0x38($sp)
    lui $fp, %hi(player_count)
    addiu $fp, $fp, %lo(player_count)
    lbu $t6, 0x0($fp)
    sw $s7, 0x34($sp)
    li $s7, 0x2
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x3C($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    bne $s7, $t6, 1f
     sw $s1, 0x1C($sp)
    b 2f
     move $s2, $s7
1:
    li $s2, 0x4
2:
    blez $s2, 21f
     move $a3, $zero
    move $t0, $s0
    li $s4, 0x18
    li $s1, 0x3
3:
    lbu $v0, 0x5A($t0)
    sll $t7, $a3, 1
    beq $v0, $zero, 4f
     addiu $s3, $a3, 0x1
    li $at, 0x1
    beq $v0, $at, 8f
     sll $t1, $a3, 2
    beq $v0, $s7, 10f
     move $a1, $zero
    li $at, 0x3
    beq $v0, $at, 19f
     addiu $s3, $a3, 0x1
    b 19f
     addiu $s3, $a3, 0x1
4:
    addu $v0, $s0, $t7
    lh $a0, 0x18($v0)
    lhu $a2, 0x42($v0)
    move $a1, $zero
5:
    lhu $t1, 0x52($v0)
    lhu $t2, 0x4A($v0)
    lh $t8, 0x30($v0)
    addu $t3, $t1, $t2
    andi $v1, $t3, 0xFFFF
    slt $at, $v1, $a2
    addu $t9, $a0, $t8
    sh $t9, 0x18($v0)
    bne $at, $zero, 6f
     sh $t3, 0x52($v0)
    lh $t4, 0x20($v0)
    lh $t5, 0x38($v0)
    subu $t7, $v1, $a2
    addu $t6, $t4, $t5
    sh $t6, 0x20($v0)
    sh $t7, 0x52($v0)
6:
    lh $a0, 0x18($v0)
    lh $t8, 0x28($v0)
    addiu $a1, $a1, 0x1
    bne $a0, $t8, 7f
     li $t9, 0x1
    bne $s2, $s3, 19f
     sb $t9, 0x5A($t0)
    lui $a0, %hi(BoardModelsInit)
    lui $s5, %hi(BoardNextModelsInit)
    lui $s6, %hi(BoardListInit)
    addiu $s6, $s6, %lo(BoardListInit)
    addiu $s5, $s5, %lo(BoardNextModelsInit)
    addiu $a0, $a0, %lo(BoardModelsInit)
    move $a1, $zero
    li $a2, 0x62
    jal ObjectMake
     sw $t0, 0x44($sp)
    lui $at, %hi(menu_object_b)
    sw $v0, %lo(menu_object_b)($at)
    move $a0, $s5
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x62
    lui $at, %hi(menu_object_c)
    sw $v0, %lo(menu_object_c)($at)
    move $a0, $s6
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x62
    lw $t0, 0x44($sp)
    b 20f
     move $a3, $s3
7:
    bne $a1, $s4, 5b
     nop
    b 19f
     addiu $s3, $a3, 0x1
8:
    subu $t1, $t1, $a3
    sll $t1, $t1, 5
    addu $t1, $t1, $a3
    sll $t1, $t1, 2
    subu $t1, $t1, $a3
    sll $t1, $t1, 2
    lui $t2, %hi(riders+0x8)
    addu $t2, $t2, $t1
    lbu $t2, %lo(riders+0x8)($t2)
    li $at, 0x4
    bne $t2, $at, 9f
     li $t3, 0x2
    sll $t4, $a3, 1
    sb $t3, 0x5A($t0)
    addu $t5, $s0, $t4
    sh $zero, 0x52($t5)
9:
    b 19f
     addiu $s3, $a3, 0x1
10:
    sll $t6, $a3, 1
    addu $v0, $s0, $t6
    lhu $a2, 0x42($v0)
    addiu $s3, $a3, 0x1
11:
    lhu $t1, 0x52($v0)
    lhu $t2, 0x4A($v0)
    lh $t7, 0x18($v0)
    lh $t8, 0x30($v0)
    addu $t3, $t1, $t2
    andi $v1, $t3, 0xFFFF
    slt $at, $v1, $a2
    subu $t9, $t7, $t8
    sh $t9, 0x18($v0)
    bne $at, $zero, 12f
     sh $t3, 0x52($v0)
    lh $t4, 0x20($v0)
    lh $t5, 0x38($v0)
    subu $t7, $v1, $a2
    subu $t6, $t4, $t5
    sh $t6, 0x20($v0)
    sh $t7, 0x52($v0)
12:
    bne $s2, $s3, 18f
     addiu $a1, $a1, 0x1
    lbu $v1, 0x0($fp)
    nop
    bne $s7, $v1, 13f
     slti $at, $v1, 0x3
    lh $t8, 0x18($s0)
    lh $t9, 0x40($s0)
    nop
    slt $at, $t8, $t9
    beq $at, $zero, 14f
     slti $at, $v1, 0x3
13:
    bne $at, $zero, 18f
     nop
    lh $t1, 0x40($s0)
    lh $t2, 0x18($s0)
    nop
    slt $at, $t1, $t2
    bne $at, $zero, 18f
     nop
14:
    blez $s2, 19f
     move $v1, $zero
    andi $a1, $s2, 0x3
    beq $a1, $zero, 16f
     move $a0, $a1
    addu $v0, $s0, $zero
15:
    addiu $v1, $v1, 0x1
    sb $s1, 0x5A($v0)
    bne $a0, $v1, 15b
     addiu $v0, $v0, 0x1
    beq $v1, $s2, 19f
16:
     addu $a0, $s2, $s0
    addu $v0, $s0, $v1
17:
    addiu $v0, $v0, 0x4
    sb $s1, 0x56($v0)
    sb $s1, 0x57($v0)
    sb $s1, 0x58($v0)
    bne $v0, $a0, 17b
     sb $s1, 0x59($v0)
    b 20f
     move $a3, $s3
18:
    bne $a1, $s4, 11b
     nop
    b 20f
     move $a3, $s3
19:
    move $a3, $s3
20:
    bne $s3, $s2, 3b
     addiu $t0, $t0, 0x1
21:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PlayerWindowsDraw)
    addiu $a1, $a1, %lo(PlayerWindowsDraw)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x3C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    lw $s7, 0x34($sp)
    lw $fp, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 80028B0C PlayerWindowsInit
# WHAT IT DOES: Starts the windows, out at the sides.
# HOW: Two windows come from the right and the left, four in pairs from both
#   sides. The slant is 0x68 down for 0x10E across, or for 0x90.
# Entry: the object. Exit: nothing.
.section .text.PlayerWindowsInit, "ax", @progbits
.globl PlayerWindowsInit
PlayerWindowsInit:
    lui $t6, %hi(player_count)
    lbu $t6, %lo(player_count)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x2
    bne $t6, $at, 1f
     sw $ra, 0x14($sp)
    li $v0, 0x1
    li $v1, -0x1
    li $a1, 0x68
    li $a2, -0x7E
    li $a3, 0x10E
    li $t1, -0xC8
    li $t2, 0x6C
    li $t7, 0xA0
    li $t8, 0x90
    li $t9, -0x18C
    sh $t7, 0x40($a0)
    sh $t8, 0x18($a0)
    sh $t1, 0x20($a0)
    sh $t9, 0x1A($a0)
    sh $t2, 0x22($a0)
    sh $a2, 0x28($a0)
    sh $a2, 0x2A($a0)
    sh $v1, 0x30($a0)
    sh $v0, 0x32($a0)
    sh $v0, 0x38($a0)
    sh $v1, 0x3A($a0)
    sh $a3, 0x42($a0)
    sh $a3, 0x44($a0)
    sh $a1, 0x4A($a0)
    b 2f
     sh $a1, 0x4C($a0)
1:
    li $v0, 0x1
    li $a1, -0x118
    sh $a1, 0x18($a0)
    sh $a1, 0x1A($a0)
    sh $v0, 0x30($a0)
    sh $v0, 0x38($a0)
    sh $v0, 0x32($a0)
    sh $v0, 0x3C($a0)
    li $v1, -0x1
    li $v0, 0x90
    li $a1, 0x68
    li $a2, 0x94
    li $a3, -0x88
    li $t0, 0x4
    li $t1, -0xC8
    li $t2, 0x6C
    li $t3, -0x128
    sh $t3, 0x40($a0)
    sh $t1, 0x20($a0)
    sh $t2, 0x22($a0)
    sh $a2, 0x1C($a0)
    sh $t1, 0x24($a0)
    sh $a2, 0x1E($a0)
    sh $t2, 0x26($a0)
    sh $a3, 0x28($a0)
    sh $a3, 0x2A($a0)
    sh $t0, 0x2C($a0)
    sh $t0, 0x2E($a0)
    sh $v1, 0x3A($a0)
    sh $v1, 0x34($a0)
    sh $v1, 0x36($a0)
    sh $v1, 0x3E($a0)
    sh $v0, 0x42($a0)
    sh $a1, 0x4A($a0)
    sh $v0, 0x44($a0)
    sh $a1, 0x4C($a0)
    sh $v0, 0x46($a0)
    sh $a1, 0x4E($a0)
    sh $v0, 0x48($a0)
    sh $a1, 0x50($a0)
2:
    lui $a1, %hi(PlayerWindowsUpdate)
    sh $zero, 0x54($a0)
    sb $zero, 0x5B($a0)
    sh $zero, 0x56($a0)
    sb $zero, 0x5C($a0)
    sh $zero, 0x58($a0)
    sb $zero, 0x5D($a0)
    sh $zero, 0x52($a0)
    sb $zero, 0x5A($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(PlayerWindowsUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
