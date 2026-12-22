# The page of the guide that shows all shots and items to choose one from.

.set noreorder
.set noat
.set nomacro

# @routine 80050FF0 ItemGuideDrawWindow
# WHAT IT DOES: Draws the window with what to do, at the top of the page.
# HOW: Corners, edges and filling are 32 by 32 tiles laid 16 apart.
# Entry: the page, not used. Exit: nothing.
.section .text.ItemGuideDrawWindow, "ax", @progbits
.globl ItemGuideDrawWindow
ItemGuideDrawWindow:
    addiu $sp, $sp, -0x40
    sw $s4, 0x34($sp)
    lui $s4, %hi(loaded_blocks)
    addiu $s4, $s4, %lo(loaded_blocks)
    sw $a0, 0x40($sp)
    sw $ra, 0x3C($sp)
    lh $a0, 0x54($s4)
    sw $s5, 0x38($sp)
    sw $s3, 0x30($sp)
    sw $s2, 0x2C($sp)
    sw $s1, 0x28($sp)
    jal MemoryAddress
     sw $s0, 0x24($sp)
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    li $a0, -0x84
    li $a1, -0x64
    move $a2, $v0
    li $a3, 0x2
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    li $t8, 0x20
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    li $a0, 0x78
    li $a1, -0x64
    move $a2, $v0
    li $a3, 0x4
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    li $s3, -0x74
1:
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    sll $s1, $s3, 16
    sra $t0, $s1, 16
    sll $a0, $t0, 16
    sra $t1, $a0, 16
    li $t2, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    move $a0, $t1
    move $s1, $t0
    li $a1, -0x64
    move $a2, $v0
    li $a3, 0x3
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    sll $a0, $s1, 16
    sra $t4, $a0, 16
    li $t5, 0x20
    li $t6, 0x20
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    move $a0, $t4
    li $a1, -0x3C
    move $a2, $v0
    li $a3, 0x8
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    addiu $s3, $s3, 0x10
    slti $at, $s3, 0x7C
    bne $at, $zero, 1b
     nop
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    li $t7, 0x20
    li $t8, 0x20
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    li $a0, -0x84
    li $a1, -0x3C
    move $a2, $v0
    li $a3, 0x7
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    li $t9, 0x20
    li $t0, 0x20
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    li $a0, 0x78
    li $a1, -0x3C
    move $a2, $v0
    li $a3, 0x9
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    li $s1, -0x54
2:
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    sll $s0, $s1, 16
    sra $t1, $s0, 16
    sll $a1, $t1, 16
    sra $t2, $a1, 16
    li $t3, 0x20
    li $t4, 0x20
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    move $a1, $t2
    move $s0, $t1
    li $a0, -0x84
    move $a2, $v0
    li $a3, 0x5
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    sll $a1, $s0, 16
    sra $t5, $a1, 16
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    move $a1, $t5
    li $a0, 0x78
    move $a2, $v0
    li $a3, 0x6
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    addiu $s1, $s1, 0x10
    slti $at, $s1, -0x34
    bne $at, $zero, 2b
     nop
    li $s3, -0x74
    li $s5, 0x7C
    li $s2, -0x34
    sll $s1, $s3, 16
3:
    sra $t8, $s1, 16
    move $s1, $t8
    li $s0, -0x54
4:
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    sll $a0, $s1, 16
    sll $a1, $s0, 16
    sra $t0, $a1, 16
    sra $t9, $a0, 16
    li $t1, 0x20
    li $t2, 0x20
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    move $a0, $t9
    move $a1, $t0
    move $a2, $v0
    li $a3, 0xB
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    addiu $s0, $s0, 0x10
    bne $s0, $s2, 4b
     nop
    addiu $s3, $s3, 0x10
    bne $s3, $s5, 3b
     sll $s1, $s3, 16
    lui $a2, %hi(item_guide_text)
    li $t3, 0x100
    li $t4, 0x5
    li $t5, 0x29
    sw $t5, 0x18($sp)
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    addiu $a2, $a2, %lo(item_guide_text)
    li $a0, -0x68
    li $a1, -0x58
    jal TextDrawAlphabetColour
     move $a3, $zero
    lw $ra, 0x3C($sp)
    lw $s0, 0x24($sp)
    lw $s1, 0x28($sp)
    lw $s2, 0x2C($sp)
    lw $s3, 0x30($sp)
    lw $s4, 0x34($sp)
    lw $s5, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80051308 ItemGuideDrawItems
# WHAT IT DOES: Draws the shots in a row, the items in a row below, and the way
#   out. The chosen one glows.
# HOW: Two boxes stand behind each icon, a dark and a bright one: red with the
#   glow in green for the shots, blue for the items.
# Entry: the page. Exit: nothing.
.section .text.ItemGuideDrawItems, "ax", @progbits
.globl ItemGuideDrawItems
ItemGuideDrawItems:
    addiu $sp, $sp, -0x48
    sw $s7, 0x40($sp)
    sw $s6, 0x3C($sp)
    sw $s3, 0x30($sp)
    sw $s5, 0x38($sp)
    sw $s2, 0x2C($sp)
    sw $s1, 0x28($sp)
    lui $s3, %hi(shot_icons)
    lui $s6, %hi(lesson_shown)
    lui $s7, %hi(loaded_blocks)
    move $s5, $a0
    sw $ra, 0x44($sp)
    sw $s4, 0x34($sp)
    sw $s0, 0x24($sp)
    li $s1, -0x6E
    addiu $s7, $s7, %lo(loaded_blocks)
    addiu $s6, $s6, %lo(lesson_shown)
    addiu $s3, $s3, %lo(shot_icons)
    move $s2, $zero
1:
    lbu $t6, 0x0($s6)
    addiu $s4, $s2, 0x1
    bne $s4, $t6, 2f
     move $s0, $zero
    lw $s0, 0x18($s5)
    nop
2:
    addiu $a0, $s1, 0xA
    sll $t7, $a0, 16
    sra $t8, $t7, 16
    li $t9, 0x40
    sw $t9, 0x10($sp)
    move $a0, $t8
    li $a1, -0x16
    li $a2, 0x22
    li $a3, 0x22
    bgez $s0, 3f
     sra $t0, $s0, 2
    addiu $at, $s0, 0x3
    sra $t0, $at, 2
3:
    sw $t0, 0x14($sp)
    jal BoxFill
     sw $zero, 0x18($sp)
    addiu $a0, $s1, 0x4
    sll $t1, $a0, 16
    li $t3, 0xFF
    sw $t3, 0x10($sp)
    sra $a0, $t1, 16
    li $a1, -0x1C
    li $a2, 0x22
    li $a3, 0x22
    sw $s0, 0x14($sp)
    jal BoxFill
     sw $zero, 0x18($sp)
    lh $a0, 0x3E($s7)
    jal MemoryAddress
     nop
    addiu $a0, $s1, 0x5
    sll $t4, $a0, 16
    lbu $a3, 0x0($s3)
    sra $a0, $t4, 16
    li $a1, -0x1B
    jal SpriteDraw
     move $a2, $v0
    slti $at, $s4, 0x5
    move $s2, $s4
    addiu $s3, $s3, 0x1
    bne $at, $zero, 1b
     addiu $s1, $s1, 0x2C
    lui $s3, %hi(item_icons)
    li $s1, -0x84
    addiu $s3, $s3, %lo(item_icons)
    move $s2, $zero
    li $s4, 0x6
4:
    lbu $t7, 0x0($s6)
    addiu $t6, $s2, 0x6
    bne $t6, $t7, 5f
     move $s0, $zero
    lw $s0, 0x18($s5)
    nop
5:
    addiu $a0, $s1, 0xA
    sll $t8, $a0, 16
    sra $t9, $t8, 16
    li $t1, 0x40
    sw $t1, 0x18($sp)
    move $a0, $t9
    li $a1, 0x1E
    li $a2, 0x22
    li $a3, 0x22
    sw $zero, 0x10($sp)
    bgez $s0, 6f
     sra $t0, $s0, 2
    addiu $at, $s0, 0x3
    sra $t0, $at, 2
6:
    jal BoxFill
     sw $t0, 0x14($sp)
    addiu $a0, $s1, 0x4
    sll $t2, $a0, 16
    li $t4, 0xFF
    sw $t4, 0x18($sp)
    sra $a0, $t2, 16
    li $a1, 0x18
    li $a2, 0x22
    li $a3, 0x22
    sw $zero, 0x10($sp)
    jal BoxFill
     sw $s0, 0x14($sp)
    lh $a0, 0x3E($s7)
    jal MemoryAddress
     nop
    addiu $a0, $s1, 0x5
    sll $t5, $a0, 16
    lbu $a3, 0x0($s3)
    sra $a0, $t5, 16
    li $a1, 0x19
    jal SpriteDraw
     move $a2, $v0
    addiu $s2, $s2, 0x1
    addiu $s3, $s3, 0x1
    bne $s2, $s4, 4b
     addiu $s1, $s1, 0x2C
    lbu $t7, 0x0($s6)
    li $at, 0xC
    bne $t7, $at, 8f
     nop
    lw $t8, 0x18($s5)
    nop
    beq $t8, $zero, 7f
     nop
    lh $a0, 0x50($s7)
    jal MemoryAddress
     nop
    li $a0, -0x30
    li $a1, 0x4D
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x2
    lh $a0, 0x50($s7)
    jal MemoryAddress
     nop
    li $a0, -0x30
    li $a1, 0x4D
    move $a2, $v0
    jal SpriteDrawGlowing
     li $a3, 0x3
    b 9f
     lw $ra, 0x44($sp)
7:
    lh $a0, 0x50($s7)
    jal MemoryAddress
     nop
    li $t9, 0x1
    sw $t9, 0x10($sp)
    li $a0, -0x30
    li $a1, 0x4D
    move $a2, $v0
    jal SpriteDrawRecoloured
     li $a3, 0x2
    lh $a0, 0x50($s7)
    jal MemoryAddress
     nop
    li $a0, -0x30
    li $a1, 0x4D
    move $a2, $v0
    jal SpriteDrawGlowing
     li $a3, 0x3
    b 9f
     lw $ra, 0x44($sp)
8:
    lh $a0, 0x50($s7)
    jal MemoryAddress
     nop
    li $t0, 0x1
    sw $t0, 0x10($sp)
    li $a0, -0x30
    li $a1, 0x4D
    move $a2, $v0
    jal SpriteDrawRecoloured
     li $a3, 0x2
    lw $ra, 0x44($sp)
9:
    lw $s0, 0x24($sp)
    lw $s1, 0x28($sp)
    lw $s2, 0x2C($sp)
    lw $s3, 0x30($sp)
    lw $s4, 0x34($sp)
    lw $s5, 0x38($sp)
    lw $s6, 0x3C($sp)
    lw $s7, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 800515F0 ItemGuideUpdate
# WHAT IT DOES: Runs the page: moves the choice, takes it, and works out the glow.
# HOW: Four tables say where each direction leads. B goes to the way out. The
#   glow swells over 16 frames, and flickers once something is chosen.
# Entry: the page. Exit: lesson_shown the choice, menu_answer 1 when it is made.
.section .text.ItemGuideUpdate, "ax", @progbits
.globl ItemGuideUpdate
ItemGuideUpdate:
    lui $t6, %hi(screen_dark)
    lh $t6, %lo(screen_dark)($t6)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    bne $t6, $zero, 7f
     move $a3, $a0
    lui $t7, %hi(menu_answer)
    lbu $t7, %lo(menu_answer)($t7)
    lui $v1, %hi(buttons_pressed)
    bne $t7, $zero, 7f
     lui $at, 0x1                         # 0x00010800
    lw $v1, %lo(buttons_pressed)($v1)
    ori $at, $at, 0x800
    and $t8, $v1, $at
    beq $t8, $zero, 1f
     lui $at, 0x2                         # 0x00020000
    lui $v0, %hi(lesson_shown)
    lbu $v0, %lo(lesson_shown)($v0)
    lui $a2, %hi(item_guide_above)
    addu $a2, $a2, $v0
    lbu $a2, %lo(item_guide_above)($a2)
    lui $at, %hi(lesson_shown)
    beq $v0, $a2, 4f
     li $a0, 0x19
    sb $a2, %lo(lesson_shown)($at)
    li $a1, 0x32
    jal SoundPlay
     sw $a3, 0x18($sp)
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    lw $a3, 0x18($sp)
    b 5f
     andi $t2, $v1, 0xD000
1:
    ori $at, $at, 0x400
    and $t9, $v1, $at
    beq $t9, $zero, 2f
     lui $at, 0x4                         # 0x00040000
    lui $v0, %hi(lesson_shown)
    lbu $v0, %lo(lesson_shown)($v0)
    lui $a2, %hi(item_guide_below)
    addu $a2, $a2, $v0
    lbu $a2, %lo(item_guide_below)($a2)
    lui $at, %hi(lesson_shown)
    beq $v0, $a2, 4f
     li $a0, 0x19
    sb $a2, %lo(lesson_shown)($at)
    li $a1, 0x32
    jal SoundPlay
     sw $a3, 0x18($sp)
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    lw $a3, 0x18($sp)
    b 5f
     andi $t2, $v1, 0xD000
2:
    ori $at, $at, 0x100
    and $t0, $v1, $at
    beq $t0, $zero, 3f
     lui $at, 0x8                         # 0x00080000
    lui $v0, %hi(lesson_shown)
    lbu $v0, %lo(lesson_shown)($v0)
    lui $a2, %hi(item_guide_right)
    addu $a2, $a2, $v0
    lbu $a2, %lo(item_guide_right)($a2)
    lui $at, %hi(lesson_shown)
    beq $v0, $a2, 4f
     li $a0, 0x19
    sb $a2, %lo(lesson_shown)($at)
    li $a1, 0x32
    jal SoundPlay
     sw $a3, 0x18($sp)
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    lw $a3, 0x18($sp)
    b 5f
     andi $t2, $v1, 0xD000
3:
    ori $at, $at, 0x200
    and $t1, $v1, $at
    beq $t1, $zero, 4f
     lui $v0, %hi(lesson_shown)
    lbu $v0, %lo(lesson_shown)($v0)
    lui $a2, %hi(item_guide_left)
    addu $a2, $a2, $v0
    lbu $a2, %lo(item_guide_left)($a2)
    lui $at, %hi(lesson_shown)
    beq $v0, $a2, 4f
     li $a0, 0x19
    sb $a2, %lo(lesson_shown)($at)
    li $a1, 0x32
    jal SoundPlay
     sw $a3, 0x18($sp)
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    lw $a3, 0x18($sp)
    nop
4:
    andi $t2, $v1, 0xD000
5:
    beq $t2, $zero, 7f
     li $t3, 0x1
    lui $at, %hi(menu_answer)
    andi $t4, $v1, 0x4000
    beq $t4, $zero, 6f
     sb $t3, %lo(menu_answer)($at)
    li $t5, 0xC
    lui $at, %hi(lesson_shown)
    sb $t5, %lo(lesson_shown)($at)
6:
    li $a0, 0x18
    li $a1, 0x32
    jal SoundPlay
     sw $a3, 0x18($sp)
    lw $a3, 0x18($sp)
    nop
7:
    lui $t6, %hi(menu_answer)
    lbu $t6, %lo(menu_answer)($t6)
    lui $a0, %hi(front_draw_list)
    bne $t6, $zero, 9f
     addiu $a0, $a0, %lo(front_draw_list)
    lui $t7, %hi(frame_counter)
    lh $t7, %lo(frame_counter)($t7)
    li $t9, 0x10
    andi $t8, $t7, 0xF
    slti $at, $t8, 0x9
    sw $t8, 0x18($a3)
    bne $at, $zero, 8f
     move $v0, $t8
    subu $v0, $t9, $t8
    sw $v0, 0x18($a3)
8:
    sll $t1, $v0, 4
    addiu $t2, $t1, 0x7F
    b 11f
     sw $t2, 0x18($a3)
9:
    lui $t3, %hi(frame_counter)
    lh $t3, %lo(frame_counter)($t3)
    li $t5, 0xFF
    andi $t4, $t3, 0x1
    beq $t4, $zero, 10f
     nop
    b 11f
     sw $zero, 0x18($a3)
10:
    sw $t5, 0x18($a3)
11:
    lui $a1, %hi(ItemGuideDrawWindow)
    addiu $a1, $a1, %lo(ItemGuideDrawWindow)
    move $a2, $a3
    jal DrawQueueAdd
     sw $a3, 0x18($sp)
    lw $a2, 0x18($sp)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(ItemGuideDrawItems)
    addiu $a1, $a1, %lo(ItemGuideDrawItems)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80051854 ItemGuideInit
# WHAT IT DOES: Starts the page.
# HOW: It runs from the next frame on.
# Entry: the page. Exit: nothing.
.section .text.ItemGuideInit, "ax", @progbits
.globl ItemGuideInit
ItemGuideInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a1, %hi(ItemGuideUpdate)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ItemGuideUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
