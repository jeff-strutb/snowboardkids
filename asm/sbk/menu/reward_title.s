# The reward scene's title, CONGRATULATIONS, that swings into the screen, and
# the line below it: which pass was won.

.set noreorder
.set noat
.set nomacro

# @routine 80054B98 RewardTitleDraw
# WHAT IT DOES: Draws the title, or one of the fading copies behind it.
# HOW: A square with a 216 by 16 image, turned and see-through.
# Entry: the title or the copy. Exit: nothing.
.section .text.RewardTitleDraw, "ax", @progbits
.globl RewardTitleDraw
RewardTitleDraw:
    lui $t6, %hi(view_number)
    lbu $t6, %lo(view_number)($t6)
    addiu $sp, $sp, -0xA0
    sw $s0, 0x18($sp)
    li $at, 0x2
    move $s0, $a0
    bne $t6, $at, 1f
     sw $ra, 0x1C($sp)
    lui $a0, %hi(loaded_blocks+0x44)
    lh $a0, %lo(loaded_blocks+0x44)($a0)
    jal MemoryAddress
     nop
    move $a0, $v0
    move $a1, $zero
    addiu $a2, $sp, 0x9C
    jal SpriteFind
     addiu $a3, $sp, 0x98
    lh $a1, 0x34($s0)
    jal TurnZ
     addiu $a0, $sp, 0x78
    lw $t7, 0x18($s0)
    addiu $a0, $sp, 0x78
    sw $t7, 0x8C($sp)
    lw $t8, 0x1C($s0)
    nop
    sw $t8, 0x90($sp)
    lw $t9, 0x20($s0)
    jal MatrixMake
     sw $t9, 0x94($sp)
    beq $v0, $zero, 1f
     lui $a0, %hi(gfx_next)
    addiu $a0, $a0, %lo(gfx_next)
    lw $v1, 0x0($a0)
    lui $t8, %hi(circling_ghost_setup_dl)
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a0)
    addiu $t8, $t8, %lo(circling_ghost_setup_dl)
    lui $t7, 0x600                       # 0x06000000
    sw $t7, 0x0($v1)
    sw $t8, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t6, 0xFA00                      # 0xFA000000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a0)
    sw $t6, 0x0($v1)
    lh $t7, 0x36($s0)
    li $at, -0x100
    andi $t8, $t7, 0xFF
    or $t9, $t8, $at
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t7, 0xFD48                      # 0xFD48006B
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a0)
    ori $t7, $t7, 0x6B
    sw $t7, 0x0($v1)
    lw $t8, 0x9C($sp)
    lui $t7, 0x708                       # 0x07080200
    sw $t8, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t6, 0xF548                      # 0xF5481C00
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a0)
    ori $t6, $t6, 0x1C00
    ori $t7, $t7, 0x200
    sw $t7, 0x4($v1)
    sw $t6, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $ra, 0xE600                      # 0xE6000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a0)
    sw $zero, 0x4($v1)
    sw $ra, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $t7, 0x71B                       # 0x071B0040
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a0)
    ori $t7, $t7, 0x40
    lui $t6, 0xF400                      # 0xF4000000
    sw $t6, 0x0($v1)
    sw $t7, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a0)
    sw $zero, 0x4($v1)
    sw $t9, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $t8, 0x8                         # 0x00080200
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a0)
    lui $t7, 0xF540                      # 0xF5401C00
    ori $t7, $t7, 0x1C00
    ori $t8, $t8, 0x200
    sw $t8, 0x4($v1)
    sw $t7, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $t7, 0x36                        # 0x00360040
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a0)
    ori $t7, $t7, 0x40
    lui $t6, 0xF200                      # 0xF2000000
    sw $t6, 0x0($v1)
    sw $t7, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t9, 0xFD10                      # 0xFD100000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a0)
    sw $t9, 0x0($v1)
    lw $t6, 0x98($sp)
    lui $t8, 0xE800                      # 0xE8000000
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t6, 0xF500                      # 0xF5000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a0)
    sw $zero, 0x4($v1)
    sw $t8, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $t7, 0x700                       # 0x07000000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a0)
    ori $t6, $t6, 0x100
    sw $t6, 0x0($v1)
    sw $t7, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t7, 0x703                       # 0x0703C000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a0)
    sw $zero, 0x4($v1)
    sw $ra, 0x0($v1)
    lw $v1, 0x0($a0)
    ori $t7, $t7, 0xC000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a0)
    lui $t6, 0xF000                      # 0xF0000000
    sw $t6, 0x0($v1)
    sw $t7, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a0)
    sw $zero, 0x4($v1)
    sw $t9, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $t7, 0x102                       # 0x01020040
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a0)
    ori $t7, $t7, 0x40
    sw $t7, 0x0($v1)
    sw $v0, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t9, 0x100                       # 0x01000040
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a0)
    ori $t9, $t9, 0x40
    lui $t6, %hi(billboard_mtx)
    sw $t9, 0x0($v1)
    lw $t6, %lo(billboard_mtx)($t6)
    lui $t9, %hi(reward_title_square)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a0)
    lui $t8, 0x400                       # 0x0400103F
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a0)
    ori $t8, $t8, 0x103F
    addiu $t9, $t9, %lo(reward_title_square)
    sw $t9, 0x4($v1)
    sw $t8, 0x0($v1)
    lw $v1, 0x0($a0)
    lui $t8, 0x6                         # 0x00060200
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a0)
    lui $t7, 0xB106                      # 0xB1060402
    ori $t7, $t7, 0x402
    ori $t8, $t8, 0x200
    sw $t8, 0x4($v1)
    sw $t7, 0x0($v1)
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0xA0

# @routine 80054E70 RewardTitleCopyUpdate
# WHAT IT DOES: Runs a copy the title left behind until it has faded.
# HOW: 0x20 less alpha each frame.
# Entry: the copy. Exit: nothing.
.section .text.RewardTitleCopyUpdate, "ax", @progbits
.globl RewardTitleCopyUpdate
RewardTitleCopyUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $t6, 0x36($a0)
    lui $a1, %hi(RewardTitleDraw)
    addiu $t7, $t6, -0x20
    sh $t7, 0x36($a0)
    lh $t8, 0x36($a0)
    move $a2, $a0
    bne $t8, $zero, 1f
     addiu $a1, $a1, %lo(RewardTitleDraw)
    jal ObjectFree
     nop
    b 2f
     lw $ra, 0x14($sp)
1:
    lui $a0, %hi(scene_draw_list_5)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_5)
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80054EC4 RewardTitleSwing
# WHAT IT DOES: Swings the title into place, leaving a copy each frame. When it
#   is there a flat picture that shines takes its place.
# HOW: Height and turn follow sines of the time, depth grows evenly. It is not
#   tested whether there was room for the copy: with a full pool its fields
#   are written at address 0 and on.
# Entry: the title. Exit: nothing.
.section .text.RewardTitleSwing, "ax", @progbits
.globl RewardTitleSwing
RewardTitleSwing:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    lw $a0, 0x30($a0)
    nop
    addiu $a0, $a0, 0x400
    sll $t6, $a0, 16
    jal Sine
     sra $a0, $t6, 16
    li $a0, -0x1
    lui $a1, 0xFFC0                      # 0xFFC00000
    move $a3, $v0
    jal __ll_mul
     sra $a2, $v0, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $a3, 0x30($s0)
    lui $at, 0x70                        # 0x00700000
    addu $t9, $v1, $at
    sw $t9, 0x1C($s0)
    li $a0, -0x1
    lui $a1, 0xFF61                      # 0xFF610000
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x400
    lui $at, 0xEC                        # 0x00EC0000
    addu $t3, $v1, $at
    lh $a0, 0x32($s0)
    jal Sine
     sw $t3, 0x20($s0)
    li $a0, 0x0
    li $a1, 0x5000
    move $a3, $v0
    jal __ll_mul
     sra $a2, $v0, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t6, 0x30($s0)
    sh $v1, 0x34($s0)
    slti $at, $t6, 0x3F0
    beq $at, $zero, 1f
     lui $a0, %hi(RewardTitleShineUpdate)
    lui $a0, %hi(RewardTitleCopyUpdate)
    addiu $a0, $a0, %lo(RewardTitleCopyUpdate)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x65
    lw $at, 0x18($s0)
    li $t0, 0xC0
    sw $at, 0x18($v0)
    lw $t8, 0x1C($s0)
    lui $a0, %hi(scene_draw_list_5)
    sw $t8, 0x1C($v0)
    lw $at, 0x20($s0)
    addiu $a0, $a0, %lo(scene_draw_list_5)
    sw $at, 0x20($v0)
    lh $t9, 0x34($s0)
    sh $t0, 0x36($v0)
    sh $t9, 0x34($v0)
    lw $t1, 0x30($s0)
    lui $a1, %hi(RewardTitleDraw)
    addiu $t2, $t1, 0x10
    b 2f
     sw $t2, 0x30($s0)
1:
    addiu $a0, $a0, %lo(RewardTitleShineUpdate)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    jal ObjectFree
     move $a0, $s0
    b 3f
     lw $ra, 0x1C($sp)
2:
    addiu $a1, $a1, %lo(RewardTitleDraw)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
3:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005502C RewardTitleInit
# WHAT IT DOES: Starts the title.
# HOW: Sets where its swing begins.
# Entry: the title. Exit: nothing.
.section .text.RewardTitleInit, "ax", @progbits
.globl RewardTitleInit
RewardTitleInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0xFF
    lui $t7, 0x30                        # 0x00300000
    lui $t8, 0xEC                        # 0x00EC0000
    lui $a1, %hi(RewardTitleSwing)
    sh $t6, 0x36($a0)
    sw $zero, 0x30($a0)
    sw $zero, 0x18($a0)
    sw $t7, 0x1C($a0)
    sw $t8, 0x20($a0)
    sh $zero, 0x34($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(RewardTitleSwing)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80055074 RewardTitleShineDraw
# WHAT IT DOES: Draws the title in its place, shining.
# HOW: The shine runs through it by palettes.
# Entry: the shine. Exit: nothing.
.section .text.RewardTitleShineDraw, "ax", @progbits
.globl RewardTitleShineDraw
RewardTitleShineDraw:
    lui $t6, %hi(view_number)
    lbu $t6, %lo(view_number)($t6)
    addiu $sp, $sp, -0x20
    li $at, 0x2
    sw $ra, 0x1C($sp)
    bne $t6, $at, 1f
     sw $a0, 0x20($sp)
    lui $a0, %hi(loaded_blocks+0x44)
    lh $a0, %lo(loaded_blocks+0x44)($a0)
    jal MemoryAddress
     nop
    lw $t7, 0x20($sp)
    lui $t0, %hi(title_shine_palettes)
    lh $t8, 0x1A($t7)
    li $a0, -0x6C
    sll $t9, $t8, 1
    addu $t0, $t0, $t9
    lh $t0, %lo(title_shine_palettes)($t0)
    li $a1, -0x48
    move $a2, $v0
    move $a3, $zero
    jal SpriteDrawRecoloured
     sw $t0, 0x10($sp)
1:
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 800550E0 RewardTitleShineUpdate
# WHAT IT DOES: Runs the shine: about once a second, ten frames long.
# HOW: Counts to 60 and starts again.
# Entry: the shine. Exit: nothing.
.section .text.RewardTitleShineUpdate, "ax", @progbits
.globl RewardTitleShineUpdate
RewardTitleShineUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $t6, 0x18($a0)
    lui $a1, %hi(RewardTitleShineDraw)
    addiu $t7, $t6, 0x1
    sh $t7, 0x18($a0)
    lh $v0, 0x18($a0)
    move $a2, $a0
    slti $at, $v0, 0x3D
    bne $at, $zero, 1f
     addiu $a1, $a1, %lo(RewardTitleShineDraw)
    sh $zero, 0x18($a0)
    lh $v0, 0x18($a0)
    nop
1:
    slti $at, $v0, 0xA
    beq $at, $zero, 2f
     lui $a0, %hi(view_front_draw_list)
    b 3f
     sh $v0, 0x1A($a2)
2:
    sh $zero, 0x1A($a2)
3:
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(view_front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80055148 RewardLineDraw
# WHAT IT DOES: Draws the line below the title: a beginning all three share and
#   an end of its own.
# HOW: Each is placed so that the whole stands in the middle. The end changes
#   its palette every frame.
# Entry: the line. Exit: nothing.
.section .text.RewardLineDraw, "ax", @progbits
.globl RewardLineDraw
RewardLineDraw:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    lui $s0, %hi(gfx_next)
    addiu $s0, $s0, %lo(gfx_next)
    lw $v0, 0x0($s0)
    sw $ra, 0x24($sp)
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($s0)
    lui $t7, 0xE700                      # 0xE7000000
    sw $t7, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t9, 0xFC11                      # 0xFC119623
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($s0)
    lui $t1, 0xFF2F                      # 0xFF2FFFFF
    ori $t1, $t1, 0xFFFF
    ori $t9, $t9, 0x9623
    sw $t9, 0x0($v0)
    sw $t1, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t3, 0xB900                      # 0xB900031D
    addiu $t2, $v0, 0x8
    sw $t2, 0x0($s0)
    lui $t4, 0x50                        # 0x00504240
    ori $t4, $t4, 0x4240
    ori $t3, $t3, 0x31D
    sw $t3, 0x0($v0)
    sw $t4, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t6, 0xFA00                      # 0xFA000000
    addiu $t5, $v0, 0x8
    sw $t5, 0x0($s0)
    sw $t6, 0x0($v0)
    lh $t7, 0x1A($a0)
    li $at, -0x100
    andi $t8, $t7, 0xFF
    or $t9, $t8, $at
    sw $t9, 0x4($v0)
    lhu $t0, 0x10($a0)
    li $at, 0x1
    beq $t0, $zero, 1f
     lui $a0, %hi(loaded_blocks+0x44)
    beq $t0, $at, 2f
     lui $a0, %hi(loaded_blocks+0x44)
    li $at, 0x2
    beq $t0, $at, 3f
     lui $a0, %hi(loaded_blocks+0x44)
    b 4f
     lw $v0, 0x0($s0)
1:
    lh $a0, %lo(loaded_blocks+0x44)($a0)
    jal MemoryAddress
     nop
    li $a0, -0x8C
    li $a1, 0x38
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x1
    lui $a0, %hi(loaded_blocks+0x44)
    lh $a0, %lo(loaded_blocks+0x44)($a0)
    jal MemoryAddress
     nop
    lui $t1, %hi(frame_counter)
    lh $t1, %lo(frame_counter)($t1)
    lui $t4, %hi(reward_line_palettes)
    andi $t2, $t1, 0x3
    sll $t3, $t2, 1
    addu $t4, $t4, $t3
    lh $t4, %lo(reward_line_palettes)($t4)
    li $a0, -0x10
    li $a1, 0x38
    move $a2, $v0
    li $a3, 0x2
    jal SpriteDrawRecoloured
     sw $t4, 0x10($sp)
    b 4f
     lw $v0, 0x0($s0)
2:
    lh $a0, %lo(loaded_blocks+0x44)($a0)
    jal MemoryAddress
     nop
    li $a0, -0x89
    li $a1, 0x38
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x1
    lui $a0, %hi(loaded_blocks+0x44)
    lh $a0, %lo(loaded_blocks+0x44)($a0)
    jal MemoryAddress
     nop
    lui $t5, %hi(frame_counter)
    lh $t5, %lo(frame_counter)($t5)
    lui $t8, %hi(reward_line_palettes)
    andi $t6, $t5, 0x3
    sll $t7, $t6, 1
    addu $t8, $t8, $t7
    lh $t8, %lo(reward_line_palettes)($t8)
    li $a0, -0xD
    li $a1, 0x38
    move $a2, $v0
    li $a3, 0x3
    jal SpriteDrawRecoloured
     sw $t8, 0x10($sp)
    b 4f
     lw $v0, 0x0($s0)
3:
    lh $a0, %lo(loaded_blocks+0x44)($a0)
    jal MemoryAddress
     nop
    li $a0, -0x7E
    li $a1, 0x38
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x1
    lui $a0, %hi(loaded_blocks+0x44)
    lh $a0, %lo(loaded_blocks+0x44)($a0)
    jal MemoryAddress
     nop
    lui $t9, %hi(frame_counter)
    lh $t9, %lo(frame_counter)($t9)
    lui $t3, %hi(reward_line_palettes)
    andi $t1, $t9, 0x3
    sll $t2, $t1, 1
    addu $t3, $t3, $t2
    lh $t3, %lo(reward_line_palettes)($t3)
    li $a0, -0x2
    li $a1, 0x38
    move $a2, $v0
    li $a3, 0x4
    jal SpriteDrawRecoloured
     sw $t3, 0x10($sp)
    lw $v0, 0x0($s0)
4:
    lui $t6, %hi(flat_dl)
    addiu $t4, $v0, 0x8
    sw $t4, 0x0($s0)
    addiu $t6, $t6, %lo(flat_dl)
    lui $t5, 0x600                       # 0x06000000
    sw $t5, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8005537C RewardLineUpdate
# WHAT IT DOES: Runs the line: it waits, then fades in and stays.
# HOW: 0x20 more alpha each frame up to 0xFF.
# Entry: the line. Exit: nothing.
.section .text.RewardLineUpdate, "ax", @progbits
.globl RewardLineUpdate
RewardLineUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $v0, 0x18($a0)
    move $a2, $a0
    beq $v0, $zero, 1f
     lui $a1, %hi(RewardLineDraw)
    addiu $t6, $v0, -0x1
    b 3f
     sh $t6, 0x18($a0)
1:
    lh $t7, 0x1A($a2)
    lui $a0, %hi(front_draw_list)
    addiu $t8, $t7, 0x20
    sh $t8, 0x1A($a2)
    lh $t9, 0x1A($a2)
    li $t0, 0xFF
    slti $at, $t9, 0x100
    bne $at, $zero, 2f
     addiu $a0, $a0, %lo(front_draw_list)
    sh $t0, 0x1A($a2)
2:
    jal DrawQueueAdd
     addiu $a1, $a1, %lo(RewardLineDraw)
3:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800553E0 RewardLineInit
# WHAT IT DOES: Starts the line.
# HOW: 80 frames before it shows.
# Entry: the line. Exit: nothing.
.section .text.RewardLineInit, "ax", @progbits
.globl RewardLineInit
RewardLineInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x50
    lui $a1, %hi(RewardLineUpdate)
    sh $t6, 0x18($a0)
    sh $zero, 0x1A($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(RewardLineUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
