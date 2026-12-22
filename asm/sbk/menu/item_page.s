# The page of the guide that tells about one shot or item, letter by letter.

.set noreorder
.set noat
.set nomacro

# @routine 80051878 ItemPageDraw
# WHAT IT DOES: Draws the window with the text written so far, the sign that
#   there is more, the name and the icon.
# HOW: Goes through the text from its start each time and stops at the last
#   letter shown. Coming to the end or to a page's end on the way sets the
#   status and, for a page, where the next one starts. The name and the icon
#   move up as the window moves down.
# Entry: the page. Exit: its status and next_text.
.section .text.ItemPageDraw, "ax", @progbits
.globl ItemPageDraw
ItemPageDraw:
    addiu $sp, $sp, -0x70
    sw $s4, 0x38($sp)
    lui $s4, %hi(loaded_blocks)
    sw $s1, 0x2C($sp)
    move $s1, $a0
    addiu $s4, $s4, %lo(loaded_blocks)
    sw $ra, 0x3C($sp)
    lh $a0, 0x54($s4)
    sw $s3, 0x34($sp)
    sw $s2, 0x30($sp)
    jal MemoryAddress
     sw $s0, 0x28($sp)
    lw $a0, 0x18($s1)
    lw $a1, 0x1C($s1)
    addiu $a0, $a0, -0x4
    addiu $a1, $a1, 0x14
    sll $t8, $a1, 16
    sll $t6, $a0, 16
    li $t4, 0x20
    li $t5, 0x20
    sw $t5, 0x14($sp)
    sw $t4, 0x10($sp)
    sra $a0, $t6, 16
    sra $a1, $t8, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x2
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    lw $a0, 0x18($s1)
    lw $a1, 0x1C($s1)
    addiu $a0, $a0, 0xF8
    addiu $a1, $a1, 0x14
    sll $t8, $a1, 16
    sll $t6, $a0, 16
    li $t4, 0x20
    li $t5, 0x20
    sw $t5, 0x14($sp)
    sw $t4, 0x10($sp)
    sra $a0, $t6, 16
    sra $a1, $t8, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x4
    move $s0, $zero
1:
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    lw $t6, 0x18($s1)
    lw $a1, 0x1C($s1)
    addu $a0, $t6, $s0
    addiu $a0, $a0, 0xC
    addiu $a1, $a1, 0x14
    sll $t9, $a1, 16
    sll $t7, $a0, 16
    li $t6, 0x20
    li $t5, 0x20
    sw $t5, 0x10($sp)
    sw $t6, 0x14($sp)
    sra $a0, $t7, 16
    sra $a1, $t9, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x3
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    lw $t7, 0x18($s1)
    lw $a1, 0x1C($s1)
    addu $a0, $t7, $s0
    addiu $a0, $a0, 0xC
    addiu $a1, $a1, 0x4C
    sll $t4, $a1, 16
    sll $t8, $a0, 16
    li $t7, 0x20
    li $t6, 0x20
    sw $t6, 0x10($sp)
    sw $t7, 0x14($sp)
    sra $a0, $t8, 16
    sra $a1, $t4, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x8
    addiu $s0, $s0, 0x10
    slti $at, $s0, 0xF0
    bne $at, $zero, 1b
     nop
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    lw $a0, 0x18($s1)
    lw $a1, 0x1C($s1)
    addiu $a0, $a0, -0x4
    addiu $a1, $a1, 0x4C
    sll $t4, $a1, 16
    sll $t8, $a0, 16
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sra $a0, $t8, 16
    sra $a1, $t4, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x7
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    lw $a0, 0x18($s1)
    lw $a1, 0x1C($s1)
    addiu $a0, $a0, 0xF8
    addiu $a1, $a1, 0x4C
    sll $t4, $a1, 16
    sll $t8, $a0, 16
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sra $a0, $t8, 16
    sra $a1, $t4, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x9
    move $s0, $zero
2:
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    lw $a0, 0x18($s1)
    lw $t4, 0x1C($s1)
    addiu $a0, $a0, -0x4
    sll $t8, $a0, 16
    addu $a1, $t4, $s0
    addiu $a1, $a1, 0x24
    sra $a0, $t8, 16
    li $t8, 0x20
    sll $t5, $a1, 16
    li $t7, 0x20
    sw $t7, 0x10($sp)
    sra $a1, $t5, 16
    sw $t8, 0x14($sp)
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x5
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    lw $a0, 0x18($s1)
    lw $t5, 0x1C($s1)
    addiu $a0, $a0, 0xF8
    sll $t9, $a0, 16
    addu $a1, $t5, $s0
    addiu $a1, $a1, 0x24
    sra $a0, $t9, 16
    li $t9, 0x20
    sll $t6, $a1, 16
    li $t8, 0x20
    sw $t8, 0x10($sp)
    sra $a1, $t6, 16
    sw $t9, 0x14($sp)
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x6
    addiu $s0, $s0, 0x10
    slti $at, $s0, 0x30
    bne $at, $zero, 2b
     nop
    ori $t4, $zero, 0xFFFF
    sh $t4, 0x5E($sp)
    lbu $v1, 0x2A($s1)
    move $t1, $zero
    move $t0, $zero
    move $s2, $zero
    move $t2, $zero
    li $s3, 0x7
    ori $t3, $zero, 0xFFFF
3:
    bne $t1, $v1, 4f
     sll $v0, $t0, 1
    b 10f
     move $t1, $zero
4:
    lw $t5, 0x20($s1)
    ori $at, $zero, 0xFFFB
    addu $t6, $t5, $v0
    lhu $t7, 0x0($t6)
    addiu $v0, $v0, 0x2
    andi $v1, $t7, 0xFFFF
    addiu $t0, $t0, 0x1
    beq $v1, $at, 7f
     sh $t7, 0x5C($sp)
    ori $at, $zero, 0xFFFC
    beq $v1, $at, 8f
     ori $at, $zero, 0xFFFD
    beq $v1, $at, 6f
     nop
    beq $v1, $t3, 5f
     li $t8, 0x1
    b 9f
     move $v0, $t2
5:
    lbu $v1, 0x2A($s1)
    sb $t8, 0x2B($s1)
    b 3b
     move $t1, $v1
6:
    addiu $t2, $t2, 0x10
    andi $t9, $t2, 0xFFFF
    lbu $v1, 0x2A($s1)
    move $t2, $t9
    b 3b
     move $s2, $zero
7:
    lw $t5, 0x20($s1)
    lbu $v1, 0x2A($s1)
    sll $t6, $t0, 1
    li $t4, 0x2
    addu $t7, $t5, $t6
    sb $t4, 0x2B($s1)
    sw $t7, 0x24($s1)
    b 3b
     move $t1, $v1
8:
    lw $t8, 0x20($s1)
    lbu $v1, 0x2A($s1)
    addu $t9, $t8, $v0
    lhu $s3, 0x0($t9)
    b 3b
     addiu $t0, $t0, 0x1
9:
    lw $t4, 0x18($s1)
    lw $t7, 0x1C($s1)
    addu $a0, $t4, $s2
    sll $t5, $a0, 16
    addu $a1, $t7, $v0
    addiu $a1, $a1, 0x18
    sra $a0, $t5, 16
    li $t5, 0x29
    sll $t8, $a1, 16
    li $t4, 0x100
    sw $t4, 0x10($sp)
    sra $a1, $t8, 16
    sw $t5, 0x18($sp)
    sh $t2, 0x68($sp)
    sw $t1, 0x64($sp)
    sw $t0, 0x60($sp)
    sw $s3, 0x14($sp)
    move $s0, $s2
    addiu $a2, $sp, 0x5C
    jal TextDrawAlphabetColour
     move $a3, $zero
    lw $t1, 0x64($sp)
    addiu $s2, $s0, 0x10
    lw $t0, 0x60($sp)
    lhu $t2, 0x68($sp)
    andi $t6, $s2, 0xFFFF
    lbu $v1, 0x2A($s1)
    ori $t3, $zero, 0xFFFF
    move $s2, $t6
    b 3b
     addiu $t1, $t1, 0x1
10:
    lbu $t7, 0x2B($s1)
    lui $t8, %hi(menu_answer)
    beq $t7, $zero, 11f
     nop
    lbu $t8, %lo(menu_answer)($t8)
    nop
    bne $t8, $zero, 11f
     nop
    lh $a0, 0x54($s4)
    jal MemoryAddress
     sw $t1, 0x64($sp)
    lw $a1, 0x1C($s1)
    lw $a0, 0x18($s1)
    lui $a3, %hi(frame_counter)
    addiu $a1, $a1, 0x48
    lh $a3, %lo(frame_counter)($a3)
    sll $t5, $a1, 16
    sra $a1, $t5, 16
    addiu $a0, $a0, 0xF4
    sll $t9, $a0, 16
    li $t5, 0x20
    li $t4, 0x20
    sra $t8, $a3, 4
    andi $a3, $t8, 0x1
    sw $t4, 0x10($sp)
    sw $t5, 0x14($sp)
    sra $a0, $t9, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    lw $t1, 0x64($sp)
    ori $t3, $zero, 0xFFFF
11:
    lui $s0, %hi(lesson_shown)
    addiu $s0, $s0, %lo(lesson_shown)
    lbu $t6, 0x0($s0)
    lui $a2, %hi(item_titles)
    sll $t7, $t6, 2
    addu $a2, $a2, $t7
    lw $a2, %lo(item_titles)($a2)
    move $a3, $zero
    lhu $t8, 0x0($a2)
    move $v0, $a2
    beq $t3, $t8, 13f
     sll $t4, $t1, 4
12:
    lhu $t9, 0x2($v0)
    addiu $t1, $t1, 0x1
    bne $t3, $t9, 12b
     addiu $v0, $v0, 0x2
    sll $t4, $t1, 4
13:
    move $t1, $t4
    bgez $t1, 14f
     sra $t5, $t1, 1
    addiu $at, $t1, 0x1
    sra $t5, $at, 1
14:
    lw $t7, 0x1C($s1)
    subu $t1, $zero, $t5
    sll $a0, $t1, 16
    li $t8, -0x48
    sra $t6, $a0, 16
    subu $a1, $t8, $t7
    move $a0, $t6
    li $t6, 0x4
    sll $t9, $a1, 16
    li $t8, 0x29
    li $t5, 0x100
    sw $t5, 0x10($sp)
    sw $t8, 0x18($sp)
    sra $a1, $t9, 16
    jal TextDrawAlphabetColour
     sw $t6, 0x14($sp)
    lbu $t7, 0x0($s0)
    nop
    slti $at, $t7, 0x6
    beq $at, $zero, 15f
     nop
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    lw $t9, 0x1C($s1)
    lbu $t8, 0x0($s0)
    li $t4, -0x30
    lui $a3, %hi(D_800D54E7)
    subu $a1, $t4, $t9
    addu $a3, $a3, $t8
    lbu $a3, %lo(D_800D54E7)($a3)
    sll $t5, $a1, 16
    sra $a1, $t5, 16
    li $a0, -0x10
    jal SpriteDraw
     move $a2, $v0
    b 16f
     lw $ra, 0x3C($sp)
15:
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    lw $t7, 0x1C($s1)
    lbu $t6, 0x0($s0)
    li $t4, -0x30
    lui $a3, %hi(shot_icons+0x2)
    subu $a1, $t4, $t7
    addu $a3, $a3, $t6
    lbu $a3, %lo(shot_icons+0x2)($a3)
    sll $t9, $a1, 16
    sra $a1, $t9, 16
    li $a0, -0x10
    jal SpriteDraw
     move $a2, $v0
    lw $ra, 0x3C($sp)
16:
    lw $s0, 0x28($sp)
    lw $s1, 0x2C($sp)
    lw $s2, 0x30($sp)
    lw $s3, 0x34($sp)
    lw $s4, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 80051E80 ItemPageLeave
# WHAT IT DOES: Moves the page off the screen after it was read, then frees it.
# HOW: 0x10 down each frame.
# Entry: the page. Exit: nothing.
.section .text.ItemPageLeave, "ax", @progbits
.globl ItemPageLeave
ItemPageLeave:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $t6, 0x1C($a0)
    move $a2, $a0
    addiu $t7, $t6, 0x10
    slti $at, $t7, 0x79
    bne $at, $zero, 1f
     sw $t7, 0x1C($a0)
    jal ObjectFree
     nop
    b 2f
     lw $ra, 0x14($sp)
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(ItemPageDraw)
    addiu $a1, $a1, %lo(ItemPageDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80051ED4 ItemPageUpdate
# WHAT IT DOES: Runs the page: one letter more every fifth frame, and what A or
#   Start does.
# HOW: While it is being written they show all of it at once; at a page's end
#   they turn to the next, at the text's end they close it.
# Entry: the page. Exit: menu_answer 1 when it was read to its end.
.section .text.ItemPageUpdate, "ax", @progbits
.globl ItemPageUpdate
ItemPageUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $v0, 0x28($a0)
    move $a2, $a0
    bne $v0, $zero, 2f
     lui $t1, %hi(buttons_pressed)
    lbu $t6, 0x2B($a0)
    li $t9, 0x4
    bne $t6, $zero, 1f
     nop
    lbu $t7, 0x2A($a0)
    nop
    addiu $t8, $t7, 0x1
    sb $t8, 0x2A($a0)
1:
    b 3f
     sh $t9, 0x28($a2)
2:
    addiu $t0, $v0, -0x1
    sh $t0, 0x28($a2)
3:
    lw $t1, %lo(buttons_pressed)($t1)
    nop
    andi $t2, $t1, 0x9000
    beq $t2, $zero, 9f
     nop
    lbu $v0, 0x2B($a2)
    li $at, 0x1
    beq $v0, $zero, 4f
     li $t3, 0xE7
    beq $v0, $at, 5f
     li $t4, 0x1
    li $at, 0x2
    beq $v0, $at, 6f
     nop
    b 8f
     li $a0, 0x18
4:
    b 7f
     sb $t3, 0x2A($a2)
5:
    lui $at, %hi(menu_answer)
    lui $a1, %hi(ItemPageLeave)
    sb $t4, %lo(menu_answer)($at)
    addiu $a1, $a1, %lo(ItemPageLeave)
    move $a0, $a2
    jal ObjectSetUpdate
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    b 8f
     li $a0, 0x18
6:
    lw $t5, 0x24($a2)
    sb $zero, 0x2A($a2)
    sb $zero, 0x2B($a2)
    sh $zero, 0x28($a2)
    sw $t5, 0x20($a2)
7:
    li $a0, 0x18
8:
    li $a1, 0x32
    jal SoundPlay
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    nop
9:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(ItemPageDraw)
    addiu $a1, $a1, %lo(ItemPageDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80051FDC ItemPageInit
# WHAT IT DOES: Starts the page of the shot or item that was chosen.
# HOW: Takes its text by lesson_shown.
# Entry: the page, its work cleared. Exit: nothing.
.section .text.ItemPageInit, "ax", @progbits
.globl ItemPageInit
ItemPageInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x80
    li $t7, 0x4
    sw $t6, 0x18($a0)
    sw $t7, 0x1C($a0)
    sb $zero, 0x2B($a0)
    sh $zero, 0x28($a0)
    lui $t8, %hi(lesson_shown)
    lbu $t8, %lo(lesson_shown)($t8)
    lui $t0, %hi(item_descriptions)
    sll $t9, $t8, 2
    addu $t0, $t0, $t9
    lw $t0, %lo(item_descriptions)($t0)
    lui $a1, %hi(ItemPageUpdate)
    addiu $a1, $a1, %lo(ItemPageUpdate)
    jal ObjectSetUpdate
     sw $t0, 0x20($a0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
