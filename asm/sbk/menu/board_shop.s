# The board shop: its entries, the list of boards to buy, and the paint box
# where a board of one's own gets another design. The objects it starts draw
# it; they and these routines talk through board_menu and its neighbours.

.set noreorder
.set noat
.set nomacro

# @routine 800097E0 ShopOpen
# WHAT IT DOES: Opens the board shop.
# HOW: Sets the narrow view and the four cameras that go round a board, loads
#   the sheets, the boards' models and textures, starts the backdrop and clears
#   what the shop's objects read. A special board won since the last visit is
#   marked as told and makes the shop greet the player with it.
# Entry: nothing. Exit: the shop runs from the next frame on.
.section .text.ShopOpen, "ax", @progbits
.globl ShopOpen
ShopOpen:
    addiu $sp, $sp, -0x40
    sw $ra, 0x24($sp)
    jal SongPlay
     li $a0, 0x3
    jal CameraResetAll
     nop
    jal ViewsReset
     nop
    lui $at, %hi(D_800E0A30)
    lwc1 $f4, %lo(D_800E0A30)($at)       # 0.666666687f
    li $t6, 0xD0
    li $t7, 0xA0
    li $t8, 0xF0
    sw $t8, 0x18($sp)
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    move $a0, $zero
    li $a1, 0xE8
    li $a2, 0x78
    li $a3, 0x90
    jal ViewOpen
     swc1 $f4, 0x1C($sp)
    lui $v0, %hi(cameras)
    lui $a3, %hi(OrbitViewRun)
    lui $a0, %hi(has_special_board)
    lui $v1, %hi(board_first_level)
    lui $a2, %hi(board_menu_left)
    addiu $a2, $a2, %lo(board_menu_left)
    addiu $v1, $v1, %lo(board_first_level)
    addiu $a0, $a0, %lo(has_special_board)
    addiu $a3, $a3, %lo(OrbitViewRun)
    addiu $v0, $v0, %lo(cameras)
    lui $a1, 0xA4                        # 0x00A40000
1:
    addiu $v1, $v1, 0x1
    sltu $at, $v1, $a2
    addiu $v0, $v0, 0xB0
    addiu $a0, $a0, 0x1
    sw $a3, -0x84($v0)
    sw $a1, -0x8C($v0)
    sb $zero, -0x1($a0)
    bne $at, $zero, 1b
     sb $zero, -0x1($v1)
    lui $t2, %hi(current_task)
    lw $t2, %lo(current_task)($t2)
    lui $at, %hi(draw_wait_length)
    sb $zero, %lo(draw_wait_length)($at)
    li $t9, 0xFF
    lui $a0, 0x5D                        # 0x005D0000
    lui $a1, 0x5D                        # 0x005D0000
    addiu $a1, $a1, -0x32C0
    addiu $a0, $a0, -0x4580
    li $a2, 0x21
    jal FileLoadPacked
     sw $t9, 0x18($t2)
    lui $a0, 0x59                        # 0x00590000
    lui $a1, 0x5A                        # 0x005A0000
    addiu $a1, $a1, -0x7590
    addiu $a0, $a0, 0x3D10
    jal FileLoadPacked
     li $a2, 0x22
    lui $a0, 0x5A                        # 0x005A0000
    lui $a1, 0x5A                        # 0x005A0000
    addiu $a1, $a1, -0x5560
    addiu $a0, $a0, -0x7590
    jal FileLoadPacked
     li $a2, 0x23
    lui $a0, 0x5A                        # 0x005A0000
    lui $a1, 0x5A                        # 0x005A0000
    addiu $a1, $a1, -0x2020
    addiu $a0, $a0, -0x5560
    jal FileLoadPacked
     li $a2, 0x24
    lui $a0, 0x5A                        # 0x005A0000
    lui $a1, 0x5C                        # 0x005C0000
    addiu $a1, $a1, 0x5320
    addiu $a0, $a0, 0x1ED0
    jal FileLoadPacked
     li $a2, 0x25
    lui $a0, 0x5A                        # 0x005A0000
    lui $a1, 0x5A                        # 0x005A0000
    addiu $a1, $a1, -0x1810
    addiu $a0, $a0, -0x2020
    jal FileLoadPacked
     li $a2, 0x26
    lui $a0, 0x5D                        # 0x005D0000
    lui $a1, 0x5E                        # 0x005E0000
    addiu $a1, $a1, -0x50D0
    addiu $a0, $a0, 0x4280
    jal FileLoadPacked
     li $a2, 0x27
    lui $t3, 0x15                        # 0x00150000
    lui $t4, 0x15                        # 0x00150000
    addiu $t4, $t4, -0x4BB0
    addiu $t3, $t3, 0x2A0
    subu $v0, $t3, $t4
    move $a0, $v0
    jal MemoryTake
     sw $v0, 0x28($sp)
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x18($v1)
    lh $a0, 0x18($v1)
    jal MemoryAddress
     nop
    lui $a0, 0x15                        # 0x00150000
    lw $a2, 0x28($sp)
    addiu $a0, $a0, -0x4BB0
    jal CartRead
     move $a1, $v0
    lui $a0, 0x1F                        # 0x001F0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, 0x1A90
    addiu $a0, $a0, -0xAD0
    jal FileLoadPacked
     li $a2, 0xD
    lui $a0, 0x1E                        # 0x001E0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, -0x3F10
    addiu $a0, $a0, 0x74E0
    jal FileLoadPacked
     li $a2, 0x1C
    jal ObjectListInit
     move $a0, $zero
    lui $a0, %hi(MenuBackgroundInit)
    addiu $a0, $a0, %lo(MenuBackgroundInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x5E
    lui $at, %hi(choice_blink)
    sb $zero, %lo(choice_blink)($at)
    lui $at, %hi(board_menu_leave_frames)
    sb $zero, %lo(board_menu_leave_frames)($at)
    lui $at, %hi(shop_color_cursor_hidden)
    lui $a0, %hi(riders)
    sb $zero, %lo(shop_color_cursor_hidden)($at)
    addiu $a0, $a0, %lo(riders)
    sb $zero, 0x8($a0)
    sb $zero, 0x6($a0)
    lui $at, %hi(menu_places)
    sb $zero, %lo(menu_places)($at)
    lui $a2, %hi(current_task)
    lui $at, %hi(menu_object_a)
    addiu $a2, $a2, %lo(current_task)
    sw $zero, %lo(menu_object_a)($at)
    lw $t5, 0x0($a2)
    lui $at, %hi(menu_cancelled)
    sw $zero, 0x1C($t5)
    sb $zero, %lo(menu_cancelled)($at)
    lui $t0, %hi(shop_welcome_said)
    lui $t1, %hi(shop_greeting_due)
    addiu $t1, $t1, %lo(shop_greeting_due)
    addiu $t0, $t0, %lo(shop_welcome_said)
    sb $zero, 0x0($t0)
    sb $zero, 0x0($t1)
    lui $at, %hi(shop_color_cursor)
    sb $zero, %lo(shop_color_cursor)($at)
    lui $at, %hi(shop_color_page)
    sb $zero, %lo(shop_color_page)($at)
    lui $at, %hi(board_design_tried)
    sh $zero, %lo(board_design_tried)($at)
    lui $at, %hi(board_level_text_on)
    sb $zero, %lo(board_level_text_on)($at)
    lui $at, %hi(board_flash_frames)
    sb $zero, %lo(board_flash_frames)($at)
    lui $at, %hi(board_menu_left)
    sb $zero, %lo(board_menu_left)($at)
    lui $at, %hi(menu_question_step)
    sh $zero, %lo(menu_question_step)($at)
    lui $at, %hi(board_scroll_step)
    sb $zero, %lo(board_scroll_step)($at)
    lui $at, %hi(menu_hold_frames)
    sh $zero, %lo(menu_hold_frames)($at)
    lw $t6, 0x0($a2)
    lui $at, %hi(screen_dark)
    lw $t7, 0x18($t6)
    lui $a2, %hi(save_records)
    li $v1, 0x1
    addiu $a2, $a2, %lo(save_records)
    move $a1, $zero
    li $a3, 0x1
    sh $t7, %lo(screen_dark)($at)
2:
    lbu $v0, 0x78D7($a2)
    addiu $a1, $a1, 0x1
    and $t8, $v0, $v1
    beq $t8, $zero, 3f
     sll $t3, $v1, 1
    sll $a0, $v1, 3
    and $t9, $v0, $a0
    bne $t9, $zero, 3f
     or $t2, $v0, $a0
    sb $a3, 0x0($t1)
    sb $a3, 0x0($t0)
    sb $t2, 0x78D7($a2)
3:
    slti $at, $a1, 0x3
    bne $at, $zero, 2b
     move $v1, $t3
    lui $v0, %hi(shop_menu_choice)
    addiu $v0, $v0, %lo(shop_menu_choice)
    lbu $t4, 0x0($v0)
    li $at, 0x2
    bne $t4, $at, 4f
     lui $a0, %hi(ShopEntriesRun)
    sb $zero, 0x0($v0)
4:
    addiu $a0, $a0, %lo(ShopEntriesRun)
    jal TaskSetStep
     move $a1, $zero
    jal ObjectsRun
     nop
    lui $at, %hi(board_menu)
    sb $zero, %lo(board_menu)($at)
    lui $at, %hi(board_menu+0x4)
    sb $zero, %lo(board_menu+0x4)($at)
    lui $at, %hi(board_menu+0x8)
    sb $zero, %lo(board_menu+0x8)($at)
    lui $at, %hi(board_menu+0xC)
    sb $zero, %lo(board_menu+0xC)($at)
    lui $at, %hi(board_menu+0x10)
    sb $zero, %lo(board_menu+0x10)($at)
    lui $at, %hi(board_menu+0x14)
    sh $zero, %lo(board_menu+0x14)($at)
    lui $at, %hi(board_menu+0x1C)
    sh $zero, %lo(board_menu+0x1C)($at)
    lui $at, %hi(board_menu+0x24)
    sb $zero, %lo(board_menu+0x24)($at)
    lui $at, %hi(board_menu+0x1)
    sb $zero, %lo(board_menu+0x1)($at)
    lui $at, %hi(board_menu+0x5)
    sb $zero, %lo(board_menu+0x5)($at)
    lui $at, %hi(board_menu+0x9)
    sb $zero, %lo(board_menu+0x9)($at)
    lui $at, %hi(board_menu+0xD)
    sb $zero, %lo(board_menu+0xD)($at)
    lui $at, %hi(board_menu+0x11)
    sb $zero, %lo(board_menu+0x11)($at)
    lui $at, %hi(board_menu+0x16)
    sh $zero, %lo(board_menu+0x16)($at)
    lui $at, %hi(board_menu+0x1E)
    sh $zero, %lo(board_menu+0x1E)($at)
    lui $at, %hi(board_menu+0x25)
    sb $zero, %lo(board_menu+0x25)($at)
    lui $at, %hi(board_menu+0x2)
    sb $zero, %lo(board_menu+0x2)($at)
    lui $at, %hi(board_menu+0x6)
    sb $zero, %lo(board_menu+0x6)($at)
    lui $at, %hi(board_menu+0xA)
    sb $zero, %lo(board_menu+0xA)($at)
    lui $at, %hi(board_menu+0xE)
    sb $zero, %lo(board_menu+0xE)($at)
    lui $at, %hi(board_menu+0x12)
    sb $zero, %lo(board_menu+0x12)($at)
    lui $at, %hi(board_menu+0x18)
    sh $zero, %lo(board_menu+0x18)($at)
    lui $at, %hi(board_menu+0x20)
    sh $zero, %lo(board_menu+0x20)($at)
    lui $at, %hi(board_menu+0x26)
    sb $zero, %lo(board_menu+0x26)($at)
    lui $at, %hi(board_menu+0x3)
    sb $zero, %lo(board_menu+0x3)($at)
    lui $at, %hi(board_menu+0x7)
    sb $zero, %lo(board_menu+0x7)($at)
    lui $at, %hi(board_menu+0xB)
    sb $zero, %lo(board_menu+0xB)($at)
    lui $at, %hi(board_menu+0xF)
    sb $zero, %lo(board_menu+0xF)($at)
    lui $at, %hi(board_menu+0x13)
    sb $zero, %lo(board_menu+0x13)($at)
    lui $at, %hi(board_menu+0x1A)
    sh $zero, %lo(board_menu+0x1A)($at)
    lui $at, %hi(board_menu+0x22)
    sh $zero, %lo(board_menu+0x22)($at)
    lui $at, %hi(board_menu+0x27)
    lui $v0, %hi(board_menu)
    addiu $v0, $v0, %lo(board_menu)
    sb $zero, %lo(board_menu+0x27)($at)
    lw $ra, 0x24($sp)
    sb $zero, 0x29($v0)
    sb $zero, 0x28($v0)
    sh $zero, 0x2A($v0)
    sh $zero, 0x2C($v0)
    sb $zero, 0x2E($v0)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80009C48 ShopEntriesRun
# WHAT IT DOES: The shop's first menu: buy, paint or leave.
# HOW: Fades in and starts the entries, with a word of welcome unless a special
#   board is told instead. An arrow moves at once, then every third frame once
#   it was held eleven. Eight frames after the pick the objects are told to
#   leave; when they have, the list or the way out follows. B leaves too.
# Entry: nothing. Exit: menu_cancelled is 1 while the player is leaving.
.section .text.ShopEntriesRun, "ax", @progbits
.globl ShopEntriesRun
ShopEntriesRun:
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t6, 0x0($v1)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $v0, 0x18($t6)
    lui $t3, %hi(choice_blink)
    beq $v0, $zero, 1f
     addiu $t3, $t3, %lo(choice_blink)
    sll $a0, $v0, 16
    sra $t7, $a0, 16
    move $a0, $t7
    li $a1, 0x24
    jal ScreenDarkStep
     move $a2, $zero
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t8, 0x0($v1)
    lui $a0, %hi(ShopMenuEntriesInit)
    sw $v0, 0x18($t8)
    lw $t9, 0x0($v1)
    addiu $a0, $a0, %lo(ShopMenuEntriesInit)
    lw $t5, 0x18($t9)
    move $a1, $zero
    bne $t5, $zero, 21f
     nop
    jal ObjectMake
     li $a2, 0x63
    lui $v1, %hi(shop_welcome_said)
    addiu $v1, $v1, %lo(shop_welcome_said)
    lbu $t6, 0x0($v1)
    li $a0, 0x44
    bne $t6, $zero, 21f
     nop
    jal SoundPlay
     li $a1, 0x32
    b 21f
     nop
1:
    lbu $v1, 0x0($t3)
    li $a2, 0x1
    bne $v1, $zero, 17f
     move $a0, $v1
    lui $t7, %hi(riders+0x8)
    lbu $t7, %lo(riders+0x8)($t7)
    lui $t4, %hi(board_menu)
    bne $t7, $zero, 16f
     addiu $t4, $t4, %lo(board_menu)
    lbu $t8, 0x28($t4)
    li $at, 0x1
    bne $t8, $at, 16f
     lui $t1, %hi(shop_menu_choice)
    lui $a0, %hi(buttons_held)
    lw $a0, %lo(buttons_held)($a0)
    lui $v1, 0x1                         # 0x00010800
    addiu $t1, $t1, %lo(shop_menu_choice)
    lbu $a2, 0x0($t1)
    ori $v1, $v1, 0x800
    and $v0, $a0, $v1
    bne $v0, $zero, 2f
     move $t2, $a2
    lui $t0, 0x2                         # 0x00020400
    ori $t0, $t0, 0x400
    and $t9, $a0, $t0
    bne $t9, $zero, 2f
     lui $a3, %hi(menu_hold_frames)
    addiu $a3, $a3, %lo(menu_hold_frames)
    sh $zero, 0x0($a3)
2:
    lui $a1, %hi(buttons_pressed)
    lw $a1, %lo(buttons_pressed)($a1)
    lui $a3, %hi(menu_hold_frames)
    lui $t0, 0x2                         # 0x00020400
    and $t5, $a1, $v1
    ori $t0, $t0, 0x400
    bne $t5, $zero, 3f
     addiu $a3, $a3, %lo(menu_hold_frames)
    beq $v0, $zero, 5f
     and $t9, $a1, $t0
    lhu $v0, 0x0($a3)
    nop
    slti $at, $v0, 0xB
    bne $at, $zero, 5f
     li $at, 0x3
    div $zero, $v0, $at
    mfhi $t6
    bne $t6, $zero, 5f
     nop
3:
    lhu $v1, 0x0($a3)
    addiu $t8, $a2, -0x1
    bne $v1, $zero, 4f
     addiu $t7, $v1, 0x1
    sh $t7, 0x0($a3)
    andi $v1, $t7, 0xFFFF
4:
    blez $a2, 8f
     nop
    sb $t8, 0x0($t1)
    b 8f
     andi $a2, $t8, 0xFF
5:
    lhu $v1, 0x0($a3)
    bne $t9, $zero, 6f
     and $t5, $a0, $t0
    beq $t5, $zero, 8f
     slti $at, $v1, 0xB
    bne $at, $zero, 8f
     move $v0, $v1
    li $at, 0x3
    div $zero, $v0, $at
    mfhi $t6
    bne $t6, $zero, 8f
     nop
6:
    bne $v1, $zero, 7f
     slti $at, $a2, 0x2
    addiu $t7, $v1, 0x1
    sh $t7, 0x0($a3)
    andi $v1, $t7, 0xFFFF
7:
    beq $at, $zero, 8f
     addiu $t8, $a2, 0x1
    sb $t8, 0x0($t1)
    andi $a2, $t8, 0xFF
8:
    beq $v1, $zero, 9f
     move $v0, $a2
    addiu $t9, $v1, 0x1
    andi $t5, $t9, 0xFFFF
    ori $at, $zero, 0xFFFF
    bne $t5, $at, 9f
     sh $t9, 0x0($a3)
    li $t6, 0xC
    sh $t6, 0x0($a3)
9:
    beq $v0, $t2, 11f
     li $a0, 0x19
    jal SoundPlay
     li $a1, 0x32
    lui $v1, %hi(shop_welcome_said)
    addiu $v1, $v1, %lo(shop_welcome_said)
    lbu $t7, 0x0($v1)
    lui $t1, %hi(shop_menu_choice)
    bne $t7, $zero, 10f
     addiu $t1, $t1, %lo(shop_menu_choice)
    li $a2, 0x1
    sb $a2, 0x0($v1)
10:
    lui $v0, %hi(shop_greeting_due)
    addiu $v0, $v0, %lo(shop_greeting_due)
    lbu $t8, 0x0($v0)
    li $at, 0x1
    bne $t8, $at, 11f
     nop
    sb $zero, 0x0($v0)
11:
    lui $a1, %hi(buttons_pressed)
    lw $a1, %lo(buttons_pressed)($a1)
    lui $t3, %hi(choice_blink)
    lui $t4, %hi(board_menu)
    andi $t9, $a1, 0x1000
    addiu $t4, $t4, %lo(board_menu)
    addiu $t3, $t3, %lo(choice_blink)
    bne $t9, $zero, 12f
     li $a2, 0x1
    andi $t5, $a1, 0x8000
    beq $t5, $zero, 15f
12:
     lui $t6, %hi(scene_signal)
    lw $t6, %lo(scene_signal)($t6)
    li $at, 0x2
    bne $t6, $at, 15f
     li $t7, 0x2
    lbu $t9, 0x0($t1)
    li $t8, 0x100
    slti $at, $t9, 0x2
    sb $a2, 0x0($t3)
    sb $t7, 0x28($t4)
    beq $at, $zero, 13f
     sh $t8, 0x2A($t4)
    lui $at, %hi(menu_cancelled)
    sb $zero, %lo(menu_cancelled)($at)
    li $a0, 0x18
    jal SoundPlay
     li $a1, 0x32
    b 14f
     nop
13:
    lui $at, %hi(menu_cancelled)
    sb $a2, %lo(menu_cancelled)($at)
    li $a0, 0x46
    jal SoundPlay
     li $a1, 0x32
14:
    lui $v1, %hi(choice_blink)
    lbu $v1, %lo(choice_blink)($v1)
    lui $t3, %hi(choice_blink)
    addiu $t3, $t3, %lo(choice_blink)
    li $a2, 0x1
    b 18f
     move $a0, $v1
15:
    lbu $v1, 0x0($t3)
    andi $t5, $a1, 0x4000
    beq $t5, $zero, 16f
     move $a0, $v1
    lui $t6, %hi(scene_signal)
    lw $t6, %lo(scene_signal)($t6)
    li $at, 0x2
    bne $t6, $at, 16f
     nop
    bne $a0, $zero, 16f
     li $t7, 0x2
    li $t8, 0x100
    sb $a2, 0x0($t3)
    sb $t7, 0x28($t4)
    sh $t8, 0x2A($t4)
    lui $at, %hi(menu_cancelled)
    sb $a2, %lo(menu_cancelled)($at)
    li $a0, 0x46
    jal SoundPlay
     li $a1, 0x32
    lui $v1, %hi(choice_blink)
    lbu $v1, %lo(choice_blink)($v1)
    lui $t3, %hi(choice_blink)
    addiu $t3, $t3, %lo(choice_blink)
    move $a0, $v1
16:
    b 18f
     li $a2, 0x1
17:
    addiu $t9, $v1, 0x1
    andi $v1, $t9, 0xFF
    move $a0, $v1
    sb $t9, 0x0($t3)
18:
    li $at, 0x8
    bne $a0, $at, 19f
     lui $t6, %hi(riders+0x8)
    lui $at, %hi(riders+0x8)
    sb $a2, %lo(riders+0x8)($at)
    addiu $t5, $v1, 0x1
    sb $t5, 0x0($t3)
19:
    lbu $t6, %lo(riders+0x8)($t6)
    li $at, 0x2
    bne $t6, $at, 21f
     lui $t7, %hi(menu_cancelled)
    sb $zero, 0x0($t3)
    lbu $t7, %lo(menu_cancelled)($t7)
    lui $a0, %hi(ShopFadeOut)
    bne $t7, $zero, 20f
     addiu $a0, $a0, %lo(ShopFadeOut)
    lui $a0, %hi(ShopListOpen)
    addiu $a0, $a0, %lo(ShopListOpen)
    jal TaskSetStep
     move $a1, $zero
    b 21f
     nop
20:
    jal TaskSetStep
     move $a1, $zero
    jal SongStop
     li $a0, 0x8
    lui $at, %hi(menu_cancelled)
    sb $zero, %lo(menu_cancelled)($at)
    lui $at, %hi(board_menu+0x2E)
    sb $zero, %lo(board_menu+0x2E)($at)
21:
    lui $at, %hi(scene_signal)
    jal ObjectsRun
     sw $zero, %lo(scene_signal)($at)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8000A048 ShopListOpen
# WHAT IT DOES: Opens the list of boards.
# HOW: The list holds the three kinds and, when the player has any special
#   board, the first of those in the fourth place; all of them go to the levels
#   of that place. The cursor goes to the kind last looked at, or to the first
#   when way_back is 1. The second test of way_back can then only be met with a
#   special board, where the board shown is the one above the cursor.
# Entry: nothing. Exit: the list runs from the next frame on.
.section .text.ShopListOpen, "ax", @progbits
.globl ShopListOpen
ShopListOpen:
    lui $at, %hi(riders+0x8)
    sb $zero, %lo(riders+0x8)($at)
    lui $at, %hi(has_special_board)
    sb $zero, %lo(has_special_board)($at)
    lui $at, %hi(choice_blink)
    addiu $sp, $sp, -0x18
    sb $zero, %lo(choice_blink)($at)
    sw $ra, 0x14($sp)
    lui $at, %hi(menu_hold_frames)
    lui $a0, %hi(BoardListInit)
    sh $zero, %lo(menu_hold_frames)($at)
    addiu $a0, $a0, %lo(BoardListInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    lui $a0, %hi(BoardLevelsInit)
    addiu $a0, $a0, %lo(BoardLevelsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x61
    lui $a3, %hi(special_board_bits)
    lbu $a3, %lo(special_board_bits)($a3)
    lui $at, %hi(board_levels_object)
    andi $t6, $a3, 0x7
    beq $t6, $zero, 1f
     sw $v0, %lo(board_levels_object)($at)
    li $t7, 0x1
    lui $at, %hi(has_special_board)
    sb $t7, %lo(has_special_board)($at)
1:
    lui $v1, %hi(board_list)
    addiu $v1, $v1, %lo(board_list)
    move $v0, $zero
2:
    sb $v0, 0x0($v1)
    addiu $v0, $v0, 0x1
    slti $at, $v0, 0x3
    bne $at, $zero, 2b
     addiu $v1, $v1, 0x1
    lui $t8, %hi(has_special_board)
    lbu $t8, %lo(has_special_board)($t8)
    li $t0, 0x1
    bne $t0, $t8, 8f
     lui $at, %hi(board_list+0x3)
    move $a2, $t0
    li $v0, 0x9
3:
    and $t9, $a3, $a2
    beq $t9, $zero, 4f
     sll $t1, $a2, 1
    lui $at, %hi(board_list+0x3)
    sb $v0, %lo(board_list+0x3)($at)
    b 5f
     li $v0, 0x9
4:
    addiu $v0, $v0, 0x1
    slti $at, $v0, 0xC
    bne $at, $zero, 3b
     move $a2, $t1
    li $v0, 0x9
5:
    lui $v1, %hi(special_boards)
    move $a0, $t0
    addiu $v1, $v1, %lo(special_boards)
    li $a1, 0xC
6:
    and $t2, $a3, $a0
    beq $t2, $zero, 7f
     sb $zero, 0x0($v1)
    sb $v0, 0x0($v1)
    addiu $v1, $v1, 0x1
7:
    addiu $v0, $v0, 0x1
    sll $t3, $a0, 1
    bne $v0, $a1, 6b
     move $a0, $t3
    b 9f
     nop
8:
    sb $zero, %lo(board_list+0x3)($at)
9:
    lui $a3, %hi(riders)
    addiu $a3, $a3, %lo(riders)
    lbu $v1, 0x6($a3)
    lui $a0, %hi(board_menu)
    slti $at, $v1, 0x9
    bne $at, $zero, 10f
     addiu $a0, $a0, %lo(board_menu)
    slti $at, $v1, 0xC
    beq $at, $zero, 10f
     lui $v0, %hi(board_menu+0x2E)
    lbu $v0, %lo(board_menu+0x2E)($v0)
    b 12f
     li $a2, 0x3
10:
    lbu $v0, 0x2E($a0)
    move $a2, $zero
    bne $t0, $v0, 11f
     li $at, 0x3
    sb $zero, 0x2E($a0)
    b 12f
     andi $v0, $zero, 0xFF
    li $at, 0x3
11:
    div $zero, $v1, $at
    mfhi $a2
    nop
    nop
12:
    lui $at, %hi(menu_places)
    bne $t0, $v0, 13f
     sb $a2, %lo(menu_places)($at)
    addiu $a2, $a2, -0x1
13:
    lui $t4, %hi(board_list)
    addu $t4, $t4, $a2
    lbu $t4, %lo(board_list)($t4)
    lui $a0, %hi(ShopListRun)
    addiu $a0, $a0, %lo(ShopListRun)
    move $a1, $zero
    jal TaskSetStep
     sb $t4, 0x6($a3)
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8000A214 ShopListRun
# WHAT IT DOES: The list of boards: choose a kind, then a level, then buy it.
# HOW: While menu_stage is 9 it waits until nothing moves, then tells the objects to
#   leave and counts board_menu_leave_frames from 15 to 27, where the shop's first menu comes
#   back. With one player the last place of the list is the way back. In the
#   levels a board that is not owned is bought when the money is enough, which
#   goes to the question in ShopBuyAsk, and otherwise the shop says why not.
#   When painting, the levels are left to ShopPaintLevelRun. At the end each
#   player's view is worked on.
#   An original mistake: once the counting has started i is not set, so the
#   player who gets the board under the cursor is whatever the stack holds.
# Entry: nothing. Exit: nothing.
.section .text.ShopListRun, "ax", @progbits
.globl ShopListRun
ShopListRun:
    lui $t6, %hi(riders+0x8)
    lbu $t6, %lo(riders+0x8)($t6)
    addiu $sp, $sp, -0x48
    li $at, 0x9
    sw $ra, 0x14($sp)
    bne $t6, $at, 12f
     move $a0, $zero
    lui $a2, %hi(player_count)
    lbu $a2, %lo(player_count)($a2)
    move $a3, $zero
    blez $a2, 4f
     lui $v1, %hi(board_list_offset)
    lui $t0, %hi(menu_question_step)
    addiu $t0, $t0, %lo(menu_question_step)
    addiu $v1, $v1, %lo(board_list_offset)
    li $t2, 0x1
1:
    lw $t7, 0x0($v1)
    sll $t8, $a3, 1
    bne $t7, $zero, 2f
     addu $t9, $t0, $t8
    lh $v0, 0x0($t9)
    nop
    beq $t2, $v0, 2f
     slti $at, $v0, 0x5
    bne $at, $zero, 3f
     nop
2:
    addiu $a0, $a0, 0x1
3:
    addiu $a3, $a3, 0x1
    slt $at, $a3, $a2
    bne $at, $zero, 1b
     addiu $v1, $v1, 0x4
4:
    bne $a0, $zero, 11f
     li $t2, 0x1
    slti $at, $a2, 0x3
    beq $at, $zero, 5f
     move $a3, $zero
    b 6f
     move $a1, $a2
5:
    li $a1, 0x4
6:
    blez $a1, 10f
     li $t9, 0xF
    andi $v1, $a1, 0x3
    beq $v1, $zero, 8f
     move $a0, $v1
    sll $t5, $a3, 2
    subu $t5, $t5, $a3
    sll $t5, $t5, 5
    addu $t5, $t5, $a3
    sll $t5, $t5, 2
    subu $t5, $t5, $a3
    lui $t6, %hi(riders)
    addiu $t6, $t6, %lo(riders)
    sll $t5, $t5, 2
    addu $v0, $t5, $t6
    li $v1, 0x3
7:
    addiu $a3, $a3, 0x1
    sb $v1, 0x8($v0)
    bne $a0, $a3, 7b
     addiu $v0, $v0, 0x60C
    beq $a3, $a1, 10f
8:
     sll $t7, $a3, 2
    subu $t7, $t7, $a3
    sll $t7, $t7, 5
    addu $t7, $t7, $a3
    sll $t7, $t7, 2
    subu $t7, $t7, $a3
    lui $t8, %hi(riders)
    addiu $t8, $t8, %lo(riders)
    sll $t7, $t7, 2
    addu $v0, $t7, $t8
    li $v1, 0x3
9:
    addiu $a3, $a3, 0x4
    sb $v1, 0x8($v0)
    sb $v1, 0x614($v0)
    sb $v1, 0xC20($v0)
    sb $v1, 0x122C($v0)
    bne $a3, $a1, 9b
     addiu $v0, $v0, 0x1830
10:
    lui $at, %hi(board_menu_leave_frames)
    sb $t9, %lo(board_menu_leave_frames)($at)
    lui $at, %hi(scene_signal)
    sw $t2, %lo(scene_signal)($at)
11:
    lui $v0, %hi(board_menu_leave_frames)
    lbu $v0, %lo(board_menu_leave_frames)($v0)
    b 69f
     sw $a3, 0x44($sp)
12:
    lui $v1, %hi(board_menu_leave_frames)
    lbu $v1, %lo(board_menu_leave_frames)($v1)
    nop
    bne $v1, $zero, 68f
     lui $a0, %hi(menu_question_step)
    lh $a0, %lo(menu_question_step)($a0)
    move $a3, $zero
    bne $a0, $zero, 40f
     li $at, 0x9
    lui $t5, %hi(board_menu)
    lbu $t5, %lo(board_menu)($t5)
    li $t2, 0x1
    bne $t2, $t5, 39f
     lui $t6, %hi(riders+0x8)
    lbu $t6, %lo(riders+0x8)($t6)
    lui $t7, %hi(board_scroll_step)
    bne $t6, $zero, 39f
     nop
    lbu $t7, %lo(board_scroll_step)($t7)
    lui $t9, %hi(riders+0x5)
    andi $t8, $t7, 0x1
    bne $t8, $zero, 39f
     lui $t7, %hi(player_count)
    lbu $t9, %lo(riders+0x5)($t9)
    li $at, 0x5
    beq $t9, $at, 13f
     lui $a1, 0x1                         # 0x00010000
    lui $t5, %hi(has_special_board)
    lbu $t5, %lo(has_special_board)($t5)
    nop
    beq $t5, $zero, 13f
     nop
    lui $t6, %hi(shop_menu_choice)
    lbu $t6, %lo(shop_menu_choice)($t6)
    li $t1, 0x4
    bne $t2, $t6, 14f
     nop
13:
    b 14f
     li $t1, 0x3
14:
    lbu $t7, %lo(player_count)($t7)
    sb $t1, 0x32($sp)
    slti $at, $t7, 0x2
    bne $at, $zero, 15f
     ori $a1, $a1, 0x800
    addiu $t1, $t1, -0x1
    andi $t8, $t1, 0xFF
    move $t1, $t8
15:
    lui $v1, %hi(buttons_held)
    lw $v1, %lo(buttons_held)($v1)
    lui $a2, %hi(menu_places)
    lb $a2, %lo(menu_places)($a2)
    and $v0, $v1, $a1
    bne $v0, $zero, 16f
     sb $a2, 0x31($sp)
    lui $t3, 0x2                         # 0x00020400
    ori $t3, $t3, 0x400
    and $t9, $v1, $t3
    bne $t9, $zero, 16f
     lui $t0, %hi(menu_hold_frames)
    addiu $t0, $t0, %lo(menu_hold_frames)
    sh $zero, 0x0($t0)
16:
    lui $a0, %hi(buttons_pressed)
    lw $a0, %lo(buttons_pressed)($a0)
    lui $t0, %hi(menu_hold_frames)
    lui $t3, 0x2                         # 0x00020400
    and $t5, $a0, $a1
    ori $t3, $t3, 0x400
    bne $t5, $zero, 17f
     addiu $t0, $t0, %lo(menu_hold_frames)
    beq $v0, $zero, 20f
     nop
    lhu $v0, 0x0($t0)
    nop
    slti $at, $v0, 0x9
    bne $at, $zero, 20f
     nop
17:
    lhu $v0, 0x0($t0)
    lui $at, %hi(menu_places)
    bne $v0, $zero, 18f
     li $a0, 0x19
    addiu $t6, $v0, 0x1
    sh $t6, 0x0($t0)
18:
    lui $v0, %hi(menu_places)
    lb $v0, %lo(menu_places)($v0)
    nop
    blez $v0, 19f
     nop
    addiu $t7, $v0, -0x1
    sb $t7, %lo(menu_places)($at)
    li $a1, 0x32
    sw $a3, 0x44($sp)
    jal SoundPlay
     sb $t1, 0x33($sp)
    lui $t0, %hi(menu_hold_frames)
    lw $a3, 0x44($sp)
    lbu $t1, 0x33($sp)
    addiu $t0, $t0, %lo(menu_hold_frames)
    li $t2, 0x1
19:
    b 24f
     lhu $v0, 0x0($t0)
20:
    and $t8, $a0, $t3
    bne $t8, $zero, 21f
     nop
    and $t9, $v1, $t3
    beq $t9, $zero, 23f
     nop
    lhu $v0, 0x0($t0)
    nop
    slti $at, $v0, 0x9
    bne $at, $zero, 23f
     nop
21:
    lhu $v0, 0x0($t0)
    li $a0, 0x19
    bne $v0, $zero, 22f
     nop
    addiu $t5, $v0, 0x1
    sh $t5, 0x0($t0)
22:
    lui $v0, %hi(menu_places)
    lb $v0, %lo(menu_places)($v0)
    nop
    slt $at, $v0, $t1
    beq $at, $zero, 23f
     nop
    addiu $t6, $v0, 0x1
    lui $at, %hi(menu_places)
    sb $t6, %lo(menu_places)($at)
    li $a1, 0x32
    sw $a3, 0x44($sp)
    jal SoundPlay
     sb $t1, 0x33($sp)
    lui $t0, %hi(menu_hold_frames)
    lw $a3, 0x44($sp)
    lbu $t1, 0x33($sp)
    addiu $t0, $t0, %lo(menu_hold_frames)
    li $t2, 0x1
23:
    lhu $v0, 0x0($t0)
24:
    lui $a2, %hi(menu_places)
    lb $a2, %lo(menu_places)($a2)
    beq $v0, $zero, 25f
     lui $t3, %hi(riders)
    addiu $t7, $v0, 0x1
    andi $t8, $t7, 0xFFFF
    ori $at, $zero, 0xFFFF
    bne $t8, $at, 25f
     sh $t7, 0x0($t0)
    li $t9, 0xA
    sh $t9, 0x0($t0)
25:
    lbu $v1, 0x32($sp)
    lbu $v0, 0x31($sp)
    beq $v1, $a2, 27f
     addiu $t3, $t3, %lo(riders)
    beq $v1, $v0, 27f
     nop
    beq $v0, $a2, 27f
     nop
    lui $t5, %hi(board_scroll_step)
    lbu $t5, %lo(board_scroll_step)($t5)
    lui $at, %hi(board_scroll_step)
    addiu $t6, $t5, 0x1
    sb $t6, %lo(board_scroll_step)($at)
    slt $at, $v0, $a2
    beq $at, $zero, 26f
     nop
    lui $t7, 0xFF80                      # 0xFF800000
    lui $at, %hi(board_list_offset)
    b 27f
     sw $t7, %lo(board_list_offset)($at)
26:
    lui $t8, 0x80                        # 0x00800000
    lui $at, %hi(board_list_offset)
    sw $t8, %lo(board_list_offset)($at)
27:
    bne $v1, $a2, 28f
     lui $t6, %hi(board_list_offset)
    lui $v0, %hi(board_list_offset+0xF)
    addu $v0, $v0, $v1
    li $t9, 0x2
    lui $at, %hi(board_menu+0x2E)
    lbu $v0, %lo(board_list_offset+0xF)($v0)
    sb $t9, %lo(board_menu+0x2E)($at)
    lui $at, %hi(riders+0x6)
    b 29f
     sb $v0, %lo(riders+0x6)($at)
28:
    lui $v0, %hi(board_list)
    addu $v0, $v0, $a2
    lui $at, %hi(board_menu+0x2E)
    lbu $v0, %lo(board_list)($v0)
    sb $zero, %lo(board_menu+0x2E)($at)
    lui $at, %hi(riders+0x6)
    sb $v0, %lo(riders+0x6)($at)
29:
    lbu $v0, 0x6($t3)
    lui $a0, %hi(board_colors)
    slti $at, $v0, 0x9
    bne $at, $zero, 30f
     move $v1, $v0
    b 34f
     sb $zero, 0x7($t3)
30:
    addu $a0, $a0, $v0
    lb $a0, %lo(board_colors)($a0)
    li $at, -0x1
    bne $a0, $at, 33f
     li $a2, 0x3
    div $zero, $v1, $a2
    bne $a2, $zero, 31f
     nop
    break 7
31:
    li $at, -0x1
    bne $a2, $at, 32f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 32f
     nop
    break 6
32:
    mfhi $t5
    sb $t5, 0x7($t3)
    b 34f
     nop
33:
    sb $a0, 0x7($t3)
34:
    lw $t6, %lo(board_list_offset)($t6)
    lui $t4, %hi(buttons_pressed)
    bne $t6, $zero, 37f
     nop
    lw $t4, %lo(buttons_pressed)($t4)
    sll $a0, $t2, 16
    andi $t7, $t4, 0x1000
    bne $t7, $zero, 35f
     andi $t8, $t4, 0x8000
    beq $t8, $zero, 37f
35:
     sra $t9, $a0, 16
    move $a0, $t9
    li $a1, 0x32
    sw $a3, 0x44($sp)
    jal SoundPlay
     sb $t1, 0x33($sp)
    lui $t5, %hi(player_count)
    lbu $t5, %lo(player_count)($t5)
    lw $a3, 0x44($sp)
    lui $t0, %hi(menu_hold_frames)
    lbu $t1, 0x33($sp)
    li $t2, 0x1
    bne $t2, $t5, 36f
     addiu $t0, $t0, %lo(menu_hold_frames)
    lui $t6, %hi(menu_places)
    lb $t6, %lo(menu_places)($t6)
    li $a0, 0x9
    bne $t1, $t6, 36f
     lui $at, %hi(riders+0x8)
    sb $a0, %lo(riders+0x8)($at)
    lui $at, %hi(scene_signal)
    b 39f
     sw $t2, %lo(scene_signal)($at)
36:
    lui $v0, %hi(board_flash_frames)
    addiu $v0, $v0, %lo(board_flash_frames)
    li $t7, 0x1
    sb $t7, 0x0($v0)
    li $t8, 0x9
    lui $at, %hi(menu_question_step)
    sh $t8, %lo(menu_question_step)($at)
    sh $zero, 0x0($t0)
    lui $t5, %hi(shop_menu_choice)
    lbu $t5, %lo(shop_menu_choice)($t5)
    lui $at, %hi(riders+0x8)
    li $t9, 0x1
    bne $t5, $zero, 39f
     sb $t9, %lo(riders+0x8)($at)
    lui $a0, %hi(ShopPriceInit)
    addiu $a0, $a0, %lo(ShopPriceInit)
    move $a1, $zero
    li $a2, 0x62
    jal ObjectMake
     sw $a3, 0x44($sp)
    lw $a3, 0x44($sp)
    b 39f
     li $t2, 0x1
37:
    lui $t4, %hi(buttons_pressed)
    lw $t4, %lo(buttons_pressed)($t4)
    sll $a0, $t2, 16
    andi $t6, $t4, 0x4000
    beq $t6, $zero, 39f
     sra $t7, $a0, 16
    move $a0, $t7
    li $a1, 0x32
    jal SoundPlay
     sw $a3, 0x44($sp)
    lui $t0, %hi(menu_hold_frames)
    addiu $t0, $t0, %lo(menu_hold_frames)
    sh $zero, 0x0($t0)
    lui $a2, %hi(player_count)
    lbu $a2, %lo(player_count)($a2)
    lw $a3, 0x44($sp)
    blez $a2, 39f
     li $t2, 0x1
    sll $t9, $a2, 2
    subu $t9, $t9, $a2
    sll $t9, $t9, 5
    addu $t9, $t9, $a2
    sll $t9, $t9, 2
    subu $t9, $t9, $a2
    lui $t8, %hi(riders)
    addiu $v0, $t8, %lo(riders)
    sll $t9, $t9, 2
    addu $v1, $t9, $v0
    li $a0, 0x9
38:
    addiu $v0, $v0, 0x60C
    sltu $at, $v0, $v1
    bne $at, $zero, 38b
     sb $a0, -0x604($v0)
39:
    lui $t5, %hi(riders+0x8)
    lbu $t5, %lo(riders+0x8)($t5)
    lui $t6, %hi(shop_menu_choice)
    bne $t2, $t5, 65f
     nop
    lbu $t6, %lo(shop_menu_choice)($t6)
    lui $a0, %hi(ShopPaintLevelRun)
    bne $t2, $t6, 65f
     addiu $a0, $a0, %lo(ShopPaintLevelRun)
    move $a1, $zero
    jal TaskSetStep
     sw $a3, 0x44($sp)
    lui $t7, %hi(current_task)
    lw $t7, %lo(current_task)($t7)
    lw $a3, 0x44($sp)
    b 65f
     sw $zero, 0x20($t7)
40:
    bne $a0, $at, 41f
     lui $t1, %hi(menu_question_step)
    lui $v0, %hi(board_flash_frames)
    addiu $v0, $v0, %lo(board_flash_frames)
    lbu $t9, 0x0($v0)
    nop
    addiu $t8, $t9, 0x1
    b 42f
     sb $t8, 0x0($v0)
41:
    lui $v0, %hi(board_flash_frames)
    addiu $v0, $v0, %lo(board_flash_frames)
    sb $zero, 0x0($v0)
42:
    lh $t1, %lo(menu_question_step)($t1)
    nop
    slti $at, $t1, 0x2
    bne $at, $zero, 65f
     slti $at, $t1, 0x5
    beq $at, $zero, 65f
     lui $a1, 0x1                         # 0x00010800
    lui $v1, %hi(buttons_held)
    lw $v1, %lo(buttons_held)($v1)
    ori $a1, $a1, 0x800
    and $t5, $v1, $a1
    bne $t5, $zero, 43f
     lui $t4, %hi(buttons_pressed)
    lui $t3, 0x2                         # 0x00020400
    ori $t3, $t3, 0x400
    and $t6, $v1, $t3
    bne $t6, $zero, 43f
     nop
    lui $t0, %hi(menu_hold_frames)
    addiu $t0, $t0, %lo(menu_hold_frames)
    sh $zero, 0x0($t0)
43:
    lw $t4, %lo(buttons_pressed)($t4)
    lui $t3, 0x2                         # 0x00020400
    and $t7, $t4, $a1
    bne $t7, $zero, 44f
     ori $t3, $t3, 0x400
    lui $a2, %hi(buttons_held)
    lw $a2, %lo(buttons_held)($a2)
    lui $v1, %hi(menu_hold_frames)
    and $t9, $a2, $a1
    beq $t9, $zero, 47f
     nop
    lhu $v1, %lo(menu_hold_frames)($v1)
    nop
    slti $at, $v1, 0x9
    bne $at, $zero, 47f
     move $v0, $v1
    andi $t8, $v1, 0x1
    beq $t8, $zero, 47f
44:
     lui $v1, %hi(menu_hold_frames)
    lhu $v1, %lo(menu_hold_frames)($v1)
    lui $at, %hi(menu_hold_frames)
    bne $v1, $zero, 45f
     addiu $t7, $t1, -0x1
    addiu $v1, $v1, 0x1
    andi $t5, $v1, 0xFFFF
    move $v1, $t5
45:
    sh $v1, %lo(menu_hold_frames)($at)
    slti $at, $t1, 0x3
    bne $at, $zero, 46f
     nop
    lui $at, %hi(menu_question_step)
    sh $t7, %lo(menu_question_step)($at)
    li $a0, 0x19
    li $a1, 0x32
    jal SoundPlay
     sw $a3, 0x44($sp)
    lui $a0, %hi(menu_question_step)
    lui $t4, %hi(buttons_pressed)
    lui $at, %hi(board_menu+0x2C)
    lw $a3, 0x44($sp)
    lw $t4, %lo(buttons_pressed)($t4)
    lh $a0, %lo(menu_question_step)($a0)
    sh $zero, %lo(board_menu+0x2C)($at)
46:
    b 50f
     nop
47:
    lui $v1, %hi(menu_hold_frames)
    lhu $v1, %lo(menu_hold_frames)($v1)
    and $t9, $t4, $t3
    bne $t9, $zero, 48f
     lui $t7, %hi(board_menu+0x24)
    and $t8, $a2, $t3
    beq $t8, $zero, 50f
     nop
    slti $at, $v1, 0x9
    bne $at, $zero, 50f
     move $v0, $v1
    andi $t5, $v1, 0x1
    beq $t5, $zero, 50f
     nop
48:
    bne $v1, $zero, 49f
     lui $at, %hi(menu_hold_frames)
    addiu $v1, $v1, 0x1
    andi $t6, $v1, 0xFFFF
    move $v1, $t6
49:
    lbu $t7, %lo(board_menu+0x24)($t7)
    sh $v1, %lo(menu_hold_frames)($at)
    addiu $t9, $t7, 0x1
    slt $at, $t1, $t9
    beq $at, $zero, 50f
     addiu $t5, $t1, 0x1
    lui $at, %hi(menu_question_step)
    sh $t5, %lo(menu_question_step)($at)
    li $a0, 0x19
    li $a1, 0x32
    jal SoundPlay
     sw $a3, 0x44($sp)
    lui $a0, %hi(menu_question_step)
    lui $t4, %hi(buttons_pressed)
    lui $at, %hi(board_menu+0x2C)
    lw $a3, 0x44($sp)
    lw $t4, %lo(buttons_pressed)($t4)
    lh $a0, %lo(menu_question_step)($a0)
    sh $zero, %lo(board_menu+0x2C)($at)
50:
    lui $v1, %hi(menu_hold_frames)
    lhu $v1, %lo(menu_hold_frames)($v1)
    lui $t7, %hi(has_special_board)
    beq $v1, $zero, 51f
     li $a1, 0x32
    addiu $v1, $v1, 0x1
    andi $t6, $v1, 0xFFFF
    lui $at, %hi(menu_hold_frames)
    sh $t6, %lo(menu_hold_frames)($at)
    ori $at, $zero, 0xFFFF
    bne $t6, $at, 51f
     move $v1, $t6
    li $v1, 0xA
    lui $at, %hi(menu_hold_frames)
    sh $v1, %lo(menu_hold_frames)($at)
51:
    lbu $t7, %lo(has_special_board)($t7)
    li $t2, 0x1
    bne $t2, $t7, 52f
     li $a2, 0x3
    lui $t9, %hi(menu_places)
    lb $t9, %lo(menu_places)($t9)
    li $a2, 0x3
    bne $a2, $t9, 52f
     li $a2, 0x3
    lui $t8, %hi(board_list+0xE)
    addu $t8, $t8, $a0
    lbu $t8, %lo(board_list+0xE)($t8)
    lui $at, %hi(riders+0x6)
    b 55f
     sb $t8, %lo(riders+0x6)($at)
    li $a2, 0x3
52:
    multu $a0, $a2
    lui $t6, %hi(riders+0x6)
    lbu $t6, %lo(riders+0x6)($t6)
    mflo $t5
    nop
    nop
    div $zero, $t6, $a2
    bne $a2, $zero, 53f
     nop
    break 7
53:
    li $at, -0x1
    bne $a2, $at, 54f
     lui $at, 0x8000                      # 0x80000000
    bne $t6, $at, 54f
     nop
    break 6
54:
    lui $at, %hi(riders+0x6)
    mfhi $t7
    addu $t9, $t5, $t7
    addiu $t8, $t9, -0x6
    sb $t8, %lo(riders+0x6)($at)
55:
    andi $t6, $t4, 0x4000
    beq $t6, $zero, 56f
     andi $t9, $t4, 0x8000
    li $a0, 0x18
    jal SoundPlay
     sw $a3, 0x44($sp)
    lui $a2, %hi(menu_places)
    lb $a2, %lo(menu_places)($a2)
    lui $v0, %hi(board_list)
    lui $at, %hi(board_menu+0x2C)
    addu $v0, $v0, $a2
    lbu $v0, %lo(board_list)($v0)
    sh $zero, %lo(board_menu+0x2C)($at)
    lui $at, %hi(riders+0x6)
    lui $t1, %hi(menu_question_step)
    sb $v0, %lo(riders+0x6)($at)
    lh $t1, %lo(menu_question_step)($t1)
    lui $at, %hi(menu_hold_frames)
    sh $zero, %lo(menu_hold_frames)($at)
    lw $a3, 0x44($sp)
    lui $at, %hi(menu_question_step)
    addiu $t7, $t1, 0x3
    b 65f
     sh $t7, %lo(menu_question_step)($at)
56:
    bne $t9, $zero, 57f
     andi $t8, $t4, 0x1000
    beq $t8, $zero, 65f
57:
     lui $v0, %hi(riders+0x6)
    lbu $v0, %lo(riders+0x6)($v0)
    lui $t6, %hi(board_colors)
    addu $t6, $t6, $v0
    lb $t6, %lo(board_colors)($t6)
    li $at, -0x1
    bne $t6, $at, 64f
     lui $t7, %hi(board_menu+0x2C)
    sll $t7, $v0, 2
    lui $t9, %hi(board_prices)
    addu $t9, $t9, $t7
    lui $t5, %hi(riders+0xC)
    lw $t5, %lo(riders+0xC)($t5)
    lw $t9, %lo(board_prices)($t9)
    li $a0, 0x49
    sltu $at, $t5, $t9
    bne $at, $zero, 63f
     lui $t8, %hi(board_menu+0x2C)
    li $a1, 0x32
    jal SoundPlay
     sw $a3, 0x44($sp)
    lui $t8, %hi(has_special_board)
    lbu $t8, %lo(has_special_board)($t8)
    lw $a3, 0x44($sp)
    li $t2, 0x1
    bne $t2, $t8, 58f
     li $a2, 0x3
    lui $t6, %hi(menu_places)
    lb $t6, %lo(menu_places)($t6)
    nop
    bne $a2, $t6, 58f
     nop
    lui $t7, %hi(menu_question_step)
    lh $t7, %lo(menu_question_step)($t7)
    lui $v0, %hi(board_list+0xE)
    addu $v0, $v0, $t7
    lbu $v0, %lo(board_list+0xE)($v0)
    b 61f
     nop
58:
    lui $t1, %hi(menu_question_step)
    lh $t1, %lo(menu_question_step)($t1)
    lui $v0, %hi(riders+0x6)
    multu $t1, $a2
    lbu $v0, %lo(riders+0x6)($v0)
    mflo $t5
    nop
    nop
    div $zero, $v0, $a2
    bne $a2, $zero, 59f
     nop
    break 7
59:
    li $at, -0x1
    bne $a2, $at, 60f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 60f
     nop
    break 6
60:
    mfhi $t9
    addu $v0, $t5, $t9
    addiu $v0, $v0, -0x6
    andi $t8, $v0, 0xFF
    move $v0, $t8
61:
    lui $t6, %hi(board_colors)
    addu $t6, $t6, $v0
    lb $t6, %lo(board_colors)($t6)
    lui $at, %hi(riders+0x7)
    lui $t7, %hi(board_scroll_step)
    lbu $t7, %lo(board_scroll_step)($t7)
    sb $t6, %lo(riders+0x7)($at)
    lui $at, %hi(riders+0x6)
    bne $t7, $zero, 62f
     sb $v0, %lo(riders+0x6)($at)
    lui $at, %hi(board_menu+0x14)
    sh $zero, %lo(board_menu+0x14)($at)
    lui $at, %hi(board_menu+0x4)
    li $t5, 0x7
    b 65f
     sb $t5, %lo(board_menu+0x4)($at)
62:
    lui $at, %hi(board_menu+0x1C)
    sh $zero, %lo(board_menu+0x1C)($at)
    lui $at, %hi(board_menu+0x8)
    li $t9, 0x7
    b 65f
     sb $t9, %lo(board_menu+0x8)($at)
63:
    lhu $t8, %lo(board_menu+0x2C)($t8)
    li $a0, 0x47
    bne $t8, $zero, 65f
     li $a1, 0x32
    jal SoundPlay
     sw $a3, 0x44($sp)
    lw $a3, 0x44($sp)
    li $t6, 0x1
    lui $at, %hi(board_menu+0x2C)
    b 65f
     sh $t6, %lo(board_menu+0x2C)($at)
64:
    lhu $t7, %lo(board_menu+0x2C)($t7)
    li $t5, 0x2
    bne $t7, $zero, 65f
     lui $at, %hi(board_menu+0x2C)
    sh $t5, %lo(board_menu+0x2C)($at)
65:
    lui $t9, %hi(board_menu+0x4)
    lbu $t9, %lo(board_menu+0x4)($t9)
    li $v0, 0x7
    beq $v0, $t9, 66f
     lui $t8, %hi(board_menu+0x8)
    lbu $t8, %lo(board_menu+0x8)($t8)
    nop
    bne $v0, $t8, 67f
66:
     lui $t6, %hi(current_task)
    lw $t6, %lo(current_task)($t6)
    lui $a0, %hi(ShopBuyAsk)
    sw $zero, 0x1C($t6)
    sw $a3, 0x44($sp)
    addiu $a0, $a0, %lo(ShopBuyAsk)
    jal TaskSetStep
     move $a1, $zero
    lui $a0, %hi(ShopConfirmInit)
    addiu $a0, $a0, %lo(ShopConfirmInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lw $a3, 0x44($sp)
    nop
67:
    lui $v0, %hi(board_menu_leave_frames)
    lbu $v0, %lo(board_menu_leave_frames)($v0)
    b 69f
     sw $a3, 0x44($sp)
68:
    addiu $t7, $v1, 0x1
    lui $at, %hi(board_menu_leave_frames)
    sb $t7, %lo(board_menu_leave_frames)($at)
    lui $v0, %hi(board_menu_leave_frames)
    lbu $v0, %lo(board_menu_leave_frames)($v0)
    nop
    slti $at, $v0, 0x22
    bne $at, $zero, 69f
     lui $at, %hi(board_menu_leave_frames)
    sb $zero, %lo(board_menu_leave_frames)($at)
    move $v0, $zero
69:
    lw $a3, 0x44($sp)
    li $at, 0x1B
    bne $v0, $at, 71f
     li $t2, 0x1
    sll $t9, $a3, 2
    subu $t9, $t9, $a3
    sll $t9, $t9, 5
    addu $t9, $t9, $a3
    lui $t5, %hi(current_task)
    sll $t9, $t9, 2
    lw $t5, %lo(current_task)($t5)
    subu $t9, $t9, $a3
    lui $t8, %hi(riders)
    addiu $t8, $t8, %lo(riders)
    sll $t9, $t9, 2
    lui $at, %hi(riders+0x8)
    addu $v0, $t9, $t8
    lui $a0, %hi(ShopEntriesRun)
    sw $t2, 0x18($t5)
    sb $zero, %lo(riders+0x8)($at)
    sw $v0, 0x18($sp)
    addiu $a0, $a0, %lo(ShopEntriesRun)
    jal TaskSetStep
     move $a1, $zero
    lui $t6, %hi(menu_places)
    lb $t6, %lo(menu_places)($t6)
    lui $t7, %hi(board_list)
    addu $t7, $t7, $t6
    lw $v0, 0x18($sp)
    lbu $t7, %lo(board_list)($t7)
    lui $t5, %hi(scene_signal)
    sb $t7, 0x6($v0)
    lw $t5, %lo(scene_signal)($t5)
    li $t2, 0x1
    bne $t2, $t5, 70f
     lui $v0, %hi(board_menu)
    lui $at, %hi(riders+0x6)
    sb $zero, %lo(riders+0x6)($at)
70:
    lui $at, %hi(scene_signal)
    sw $zero, %lo(scene_signal)($at)
    lui $at, %hi(board_menu_leave_frames)
    sb $zero, %lo(board_menu_leave_frames)($at)
    lui $at, %hi(menu_question_step)
    sh $zero, %lo(menu_question_step)($at)
    lui $at, %hi(board_scroll_step)
    sb $zero, %lo(board_scroll_step)($at)
    lui $at, %hi(board_menu)
    sb $zero, %lo(board_menu)($at)
    lui $at, %hi(board_menu+0x4)
    sb $zero, %lo(board_menu+0x4)($at)
    lui $at, %hi(board_menu+0x8)
    sb $zero, %lo(board_menu+0x8)($at)
    lui $at, %hi(board_menu+0xC)
    sb $zero, %lo(board_menu+0xC)($at)
    lui $at, %hi(board_menu+0x10)
    sb $zero, %lo(board_menu+0x10)($at)
    lui $at, %hi(board_menu+0x14)
    sh $zero, %lo(board_menu+0x14)($at)
    lui $at, %hi(board_menu+0x1C)
    sh $zero, %lo(board_menu+0x1C)($at)
    lui $at, %hi(board_menu+0x24)
    sb $zero, %lo(board_menu+0x24)($at)
    lui $at, %hi(board_menu+0x1)
    sb $zero, %lo(board_menu+0x1)($at)
    lui $at, %hi(board_menu+0x5)
    sb $zero, %lo(board_menu+0x5)($at)
    lui $at, %hi(board_menu+0x9)
    sb $zero, %lo(board_menu+0x9)($at)
    lui $at, %hi(board_menu+0xD)
    sb $zero, %lo(board_menu+0xD)($at)
    lui $at, %hi(board_menu+0x11)
    sb $zero, %lo(board_menu+0x11)($at)
    lui $at, %hi(board_menu+0x16)
    sh $zero, %lo(board_menu+0x16)($at)
    lui $at, %hi(board_menu+0x1E)
    sh $zero, %lo(board_menu+0x1E)($at)
    lui $at, %hi(board_menu+0x25)
    sb $zero, %lo(board_menu+0x25)($at)
    lui $at, %hi(board_menu+0x2)
    sb $zero, %lo(board_menu+0x2)($at)
    lui $at, %hi(board_menu+0x6)
    sb $zero, %lo(board_menu+0x6)($at)
    lui $at, %hi(board_menu+0xA)
    sb $zero, %lo(board_menu+0xA)($at)
    lui $at, %hi(board_menu+0xE)
    sb $zero, %lo(board_menu+0xE)($at)
    lui $at, %hi(board_menu+0x12)
    sb $zero, %lo(board_menu+0x12)($at)
    lui $at, %hi(board_menu+0x18)
    sh $zero, %lo(board_menu+0x18)($at)
    lui $at, %hi(board_menu+0x20)
    sh $zero, %lo(board_menu+0x20)($at)
    lui $at, %hi(board_menu+0x26)
    sb $zero, %lo(board_menu+0x26)($at)
    lui $at, %hi(board_menu+0x3)
    sb $zero, %lo(board_menu+0x3)($at)
    lui $at, %hi(board_menu+0x7)
    sb $zero, %lo(board_menu+0x7)($at)
    lui $at, %hi(board_menu+0xB)
    sb $zero, %lo(board_menu+0xB)($at)
    lui $at, %hi(board_menu+0xF)
    sb $zero, %lo(board_menu+0xF)($at)
    lui $at, %hi(board_menu+0x13)
    sb $zero, %lo(board_menu+0x13)($at)
    lui $at, %hi(board_menu+0x1A)
    sh $zero, %lo(board_menu+0x1A)($at)
    lui $at, %hi(board_menu+0x22)
    sh $zero, %lo(board_menu+0x22)($at)
    lui $at, %hi(board_menu+0x27)
    sb $zero, %lo(board_menu+0x27)($at)
    addiu $v0, $v0, %lo(board_menu)
    sb $zero, 0x29($v0)
    sb $zero, 0x28($v0)
    sh $zero, 0x2A($v0)
    sh $zero, 0x2C($v0)
    sb $zero, 0x2E($v0)
71:
    lui $t9, %hi(player_count)
    lbu $t9, %lo(player_count)($t9)
    move $a3, $zero
    blez $t9, 73f
     lui $v0, %hi(cameras)
    addiu $v0, $v0, %lo(cameras)
72:
    lui $v1, %hi(view_now)
    addiu $v1, $v1, %lo(view_now)
    sw $v0, 0x0($v1)
    sw $v0, 0x18($sp)
    sw $a3, 0x44($sp)
    lw $t9, 0x2C($v0)
    nop
    jalr $t9
     nop
    lw $a3, 0x44($sp)
    lui $t6, %hi(player_count)
    lbu $t6, %lo(player_count)($t6)
    lw $v0, 0x18($sp)
    addiu $a3, $a3, 0x1
    slt $at, $a3, $t6
    bne $at, $zero, 72b
     addiu $v0, $v0, 0xB0
73:
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x48
    jr $ra
     nop

# @routine 8000AFE8 ShopBuyAsk
# WHAT IT DOES: The question whether to buy the board.
# HOW: The scene's count is the answer under the cursor, 0 yes and 1 no. Yes
#   adds two; the window then does the buying and adds two more when it is
#   through, and the list is left. No and B go back to the list.
# Entry: nothing. Exit: scene_signal is 1 once an answer is given.
.section .text.ShopBuyAsk, "ax", @progbits
.globl ShopBuyAsk
ShopBuyAsk:
    addiu $sp, $sp, -0x28
    sw $s1, 0x18($sp)
    lui $s1, %hi(current_task)
    addiu $s1, $s1, %lo(current_task)
    lw $a2, 0x0($s1)
    sw $ra, 0x24($sp)
    sw $s3, 0x20($sp)
    sw $s2, 0x1C($sp)
    sw $s0, 0x14($sp)
    lw $v0, 0x1C($a2)
    lui $v1, %hi(buttons_pressed)
    slti $at, $v0, 0x2
    beq $at, $zero, 10f
     slti $at, $v0, 0x4
    lw $v1, %lo(buttons_pressed)($v1)
    lui $at, 0x1                         # 0x00010800
    ori $at, $at, 0x800
    and $t6, $v1, $at
    beq $t6, $zero, 1f
     lui $at, 0x2                         # 0x00020000
    beq $v0, $zero, 1f
     addiu $t7, $v0, -0x1
    sw $t7, 0x1C($a2)
    li $a0, 0x19
    jal SoundPlay
     li $a1, 0x32
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    b 3f
     andi $t0, $v1, 0x8000
1:
    ori $at, $at, 0x400
    and $t8, $v1, $at
    beq $t8, $zero, 2f
     li $s0, 0x1
    beq $s0, $v0, 2f
     addiu $t9, $v0, 0x1
    sw $t9, 0x1C($a2)
    li $a0, 0x19
    jal SoundPlay
     li $a1, 0x32
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    nop
2:
    andi $t0, $v1, 0x8000
3:
    beq $t0, $zero, 7f
     li $s0, 0x1
    lui $at, %hi(scene_signal)
    sw $s0, %lo(scene_signal)($at)
    lw $t1, 0x0($s1)
    li $a1, 0x32
    lw $t2, 0x1C($t1)
    li $a0, 0x45
    bne $s0, $t2, 6f
     nop
    jal SoundPlay
     li $a0, 0x18
    lui $t3, %hi(board_scroll_step)
    lbu $t3, %lo(board_scroll_step)($t3)
    lui $a0, %hi(ShopListRun)
    bne $t3, $zero, 4f
     addiu $a0, $a0, %lo(ShopListRun)
    li $t4, 0x1
    lui $at, %hi(board_menu+0x4)
    b 5f
     sb $t4, %lo(board_menu+0x4)($at)
4:
    li $t5, 0x1
    lui $at, %hi(board_menu+0x8)
    sb $t5, %lo(board_menu+0x8)($at)
5:
    jal TaskSetStep
     move $a1, $zero
    b 11f
     nop
6:
    jal SoundPlay
     li $a1, 0x32
    lw $a2, 0x0($s1)
    nop
    lw $t6, 0x1C($a2)
    nop
    addiu $t7, $t6, 0x2
    b 11f
     sw $t7, 0x1C($a2)
7:
    andi $t8, $v1, 0x4000
    beq $t8, $zero, 11f
     lui $at, %hi(scene_signal)
    sw $s0, %lo(scene_signal)($at)
    li $a0, 0x18
    jal SoundPlay
     li $a1, 0x32
    lui $t9, %hi(board_scroll_step)
    lbu $t9, %lo(board_scroll_step)($t9)
    lui $a0, %hi(ShopListRun)
    bne $t9, $zero, 8f
     addiu $a0, $a0, %lo(ShopListRun)
    li $t0, 0x1
    lui $at, %hi(board_menu+0x4)
    b 9f
     sb $t0, %lo(board_menu+0x4)($at)
8:
    li $t1, 0x1
    lui $at, %hi(board_menu+0x8)
    sb $t1, %lo(board_menu+0x8)($at)
9:
    jal TaskSetStep
     move $a1, $zero
    b 11f
     nop
    slti $at, $v0, 0x4
10:
    bne $at, $zero, 11f
     li $t2, 0x9
    sw $zero, 0x1C($a2)
    lui $at, %hi(riders+0x8)
    lui $a0, %hi(ShopListRun)
    sb $t2, %lo(riders+0x8)($at)
    addiu $a0, $a0, %lo(ShopListRun)
    jal TaskSetStep
     move $a1, $zero
11:
    lui $s3, %hi(player_count)
    addiu $s3, $s3, %lo(player_count)
    lbu $t3, 0x0($s3)
    move $s0, $zero
    blez $t3, 13f
     lui $s1, %hi(cameras)
    lui $s2, %hi(view_now)
    addiu $s2, $s2, %lo(view_now)
    addiu $s1, $s1, %lo(cameras)
12:
    sw $s1, 0x0($s2)
    lw $t9, 0x2C($s1)
    nop
    jalr $t9
     nop
    lbu $t5, 0x0($s3)
    addiu $s0, $s0, 0x1
    slt $at, $s0, $t5
    bne $at, $zero, 12b
     addiu $s1, $s1, 0xB0
13:
    jal ObjectsRun
     nop
    lw $ra, 0x24($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8000B220 ShopPaintLevelRun
# WHAT IT DOES: Chooses the level of a kind of board to paint.
# HOW: Moves as in ShopListRun. A picks the board and brings the paint box in,
#   B closes the levels; when they are closed the list goes on.
# Entry: nothing. Exit: nothing.
.section .text.ShopPaintLevelRun, "ax", @progbits
.globl ShopPaintLevelRun
ShopPaintLevelRun:
    lui $v0, %hi(menu_question_step)
    lh $v0, %lo(menu_question_step)($v0)
    addiu $sp, $sp, -0x28
    li $at, 0x9
    sw $ra, 0x1C($sp)
    sw $s1, 0x18($sp)
    bne $v0, $at, 1f
     sw $s0, 0x14($sp)
    lui $v1, %hi(board_flash_frames)
    addiu $v1, $v1, %lo(board_flash_frames)
    lbu $t6, 0x0($v1)
    nop
    addiu $t7, $t6, 0x1
    b 2f
     sb $t7, 0x0($v1)
1:
    lui $v1, %hi(board_flash_frames)
    addiu $v1, $v1, %lo(board_flash_frames)
    sb $zero, 0x0($v1)
2:
    lui $a2, %hi(menu_question_step)
    lh $a2, %lo(menu_question_step)($a2)
    nop
    slti $at, $a2, 0x2
    bne $at, $zero, 22f
     slti $at, $a2, 0x5
    beq $at, $zero, 22f
     lui $v1, %hi(buttons_held)
    lw $v1, %lo(buttons_held)($v1)
    lui $a1, 0x1                         # 0x00010800
    ori $a1, $a1, 0x800
    and $v0, $v1, $a1
    bne $v0, $zero, 3f
     lui $a0, %hi(menu_hold_frames)
    lui $a3, 0x2                         # 0x00020400
    ori $a3, $a3, 0x400
    and $t8, $v1, $a3
    bne $t8, $zero, 3f
     lui $at, %hi(menu_hold_frames)
    sh $zero, %lo(menu_hold_frames)($at)
3:
    lui $t0, %hi(buttons_pressed)
    lw $t0, %lo(buttons_pressed)($t0)
    lhu $a0, %lo(menu_hold_frames)($a0)
    lui $a3, 0x2                         # 0x00020400
    and $t9, $t0, $a1
    bne $t9, $zero, 4f
     ori $a3, $a3, 0x400
    beq $v0, $zero, 7f
     slti $at, $a0, 0x9
    bne $at, $zero, 7f
     move $v0, $a0
    andi $t1, $v0, 0x1
    beq $t1, $zero, 8f
     and $t5, $t0, $a3
4:
    bne $a0, $zero, 5f
     lui $at, %hi(menu_hold_frames)
    addiu $a0, $a0, 0x1
    andi $t2, $a0, 0xFFFF
    move $a0, $t2
5:
    sh $a0, %lo(menu_hold_frames)($at)
    slti $at, $a2, 0x3
    bne $at, $zero, 6f
     li $a0, 0x19
    addiu $t4, $a2, -0x1
    lui $at, %hi(menu_question_step)
    sh $t4, %lo(menu_question_step)($at)
    jal SoundPlay
     li $a1, 0x32
    lui $t0, %hi(buttons_pressed)
    lw $t0, %lo(buttons_pressed)($t0)
    nop
6:
    lui $a2, %hi(menu_question_step)
    lh $a2, %lo(menu_question_step)($a2)
    b 11f
     nop
7:
    and $t5, $t0, $a3
8:
    bne $t5, $zero, 9f
     lui $at, %hi(menu_hold_frames)
    and $t6, $v1, $a3
    beq $t6, $zero, 11f
     sh $a0, %lo(menu_hold_frames)($at)
    lui $at, %hi(menu_hold_frames)
    sh $a0, %lo(menu_hold_frames)($at)
    slti $at, $a0, 0x9
    bne $at, $zero, 11f
     nop
    lui $at, %hi(menu_hold_frames)
    andi $t7, $a0, 0x1
    beq $t7, $zero, 11f
     sh $a0, %lo(menu_hold_frames)($at)
9:
    bne $a0, $zero, 10f
     lui $at, %hi(menu_hold_frames)
    addiu $a0, $a0, 0x1
    andi $t8, $a0, 0xFFFF
    move $a0, $t8
10:
    lui $t9, %hi(board_menu+0x24)
    lbu $t9, %lo(board_menu+0x24)($t9)
    sh $a0, %lo(menu_hold_frames)($at)
    addiu $t1, $t9, 0x1
    slt $at, $a2, $t1
    beq $at, $zero, 11f
     li $a0, 0x19
    addiu $t3, $a2, 0x1
    lui $at, %hi(menu_question_step)
    sh $t3, %lo(menu_question_step)($at)
    jal SoundPlay
     li $a1, 0x32
    lui $t0, %hi(buttons_pressed)
    lui $a2, %hi(menu_question_step)
    lh $a2, %lo(menu_question_step)($a2)
    lw $t0, %lo(buttons_pressed)($t0)
    nop
11:
    lui $a0, %hi(menu_hold_frames)
    lhu $a0, %lo(menu_hold_frames)($a0)
    li $s0, 0x3
    beq $a0, $zero, 12f
     andi $t3, $t0, 0x8000
    addiu $a0, $a0, 0x1
    andi $t4, $a0, 0xFFFF
    lui $at, %hi(menu_hold_frames)
    sh $t4, %lo(menu_hold_frames)($at)
    ori $at, $zero, 0xFFFF
    bne $t4, $at, 12f
     move $a0, $t4
    li $a0, 0xA
    lui $at, %hi(menu_hold_frames)
    sh $a0, %lo(menu_hold_frames)($at)
12:
    multu $a2, $s0
    lui $v0, %hi(riders+0x6)
    lbu $v0, %lo(riders+0x6)($v0)
    andi $t8, $t0, 0x4000
    li $a0, 0x18
    mflo $t5
    nop
    nop
    div $zero, $v0, $s0
    bne $s0, $zero, 13f
     nop
    break 7
13:
    li $at, -0x1
    bne $s0, $at, 14f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 14f
     nop
    break 6
14:
    lui $at, %hi(riders+0x6)
    mfhi $t6
    addu $v0, $t5, $t6
    addiu $v0, $v0, -0x6
    andi $t7, $v0, 0xFF
    sb $t7, %lo(riders+0x6)($at)
    lui $at, %hi(menu_question_step)
    move $v0, $t7
    beq $t8, $zero, 17f
     sh $a2, %lo(menu_question_step)($at)
    jal SoundPlay
     li $a1, 0x32
    lui $v0, %hi(riders+0x6)
    lbu $v0, %lo(riders+0x6)($v0)
    lui $a2, %hi(menu_question_step)
    div $zero, $v0, $s0
    lh $a2, %lo(menu_question_step)($a2)
    move $a0, $zero
    addiu $a2, $a2, 0x3
    sll $t9, $a2, 16
    sra $t1, $t9, 16
    move $a2, $t1
    bne $s0, $zero, 15f
     nop
    break 7
15:
    li $at, -0x1
    bne $s0, $at, 16f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 16f
     nop
    break 6
16:
    lui $at, %hi(riders+0x6)
    mfhi $v0
    andi $t2, $v0, 0xFF
    sb $t2, %lo(riders+0x6)($at)
    lui $at, %hi(menu_hold_frames)
    sh $a0, %lo(menu_hold_frames)($at)
    lui $at, %hi(menu_question_step)
    sh $a2, %lo(menu_question_step)($at)
    b 23f
     move $v0, $t2
17:
    bne $t3, $zero, 18f
     andi $t4, $t0, 0x1000
    beq $t4, $zero, 23f
18:
     li $a0, 0x18
    jal SoundPlay
     li $a1, 0x32
    lui $a2, %hi(menu_question_step)
    lh $a2, %lo(menu_question_step)($a2)
    lui $v0, %hi(riders+0x6)
    multu $a2, $s0
    lbu $v0, %lo(riders+0x6)($v0)
    lui $t8, %hi(board_colors)
    lui $t9, %hi(board_scroll_step)
    lbu $t9, %lo(board_scroll_step)($t9)
    li $t1, 0x7
    li $t2, 0x7
    mflo $t5
    nop
    nop
    div $zero, $v0, $s0
    bne $s0, $zero, 19f
     nop
    break 7
19:
    li $at, -0x1
    bne $s0, $at, 20f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 20f
     nop
    break 6
20:
    lui $at, %hi(riders+0x7)
    mfhi $t6
    addu $v0, $t5, $t6
    addiu $v0, $v0, -0x6
    andi $t7, $v0, 0xFF
    addu $t8, $t8, $t7
    lb $t8, %lo(board_colors)($t8)
    move $v0, $t7
    sb $t8, %lo(riders+0x7)($at)
    lui $at, %hi(riders+0x6)
    bne $t9, $zero, 21f
     sb $t7, %lo(riders+0x6)($at)
    lui $at, %hi(board_menu+0x14)
    sh $zero, %lo(board_menu+0x14)($at)
    lui $at, %hi(board_menu+0x4)
    b 23f
     sb $t1, %lo(board_menu+0x4)($at)
21:
    lui $at, %hi(board_menu+0x1C)
    sh $zero, %lo(board_menu+0x1C)($at)
    lui $at, %hi(board_menu+0x8)
    b 23f
     sb $t2, %lo(board_menu+0x8)($at)
22:
    bne $v0, $zero, 23f
     lui $a0, %hi(ShopListRun)
    addiu $a0, $a0, %lo(ShopListRun)
    jal TaskSetStep
     move $a1, $zero
23:
    lui $v1, %hi(board_menu)
    addiu $v1, $v1, %lo(board_menu)
    lbu $t3, 0x4($v1)
    li $v0, 0x7
    beq $v0, $t3, 24f
     li $t5, 0x1
    lbu $t4, 0x8($v1)
    nop
    bne $v0, $t4, 25f
24:
     lui $t6, %hi(current_task)
    lw $t6, %lo(current_task)($t6)
    lui $a0, %hi(ShopPaintOpen)
    addiu $a0, $a0, %lo(ShopPaintOpen)
    move $a1, $zero
    jal TaskSetStep
     sw $t5, 0x20($t6)
25:
    lui $t7, %hi(player_count)
    lbu $t7, %lo(player_count)($t7)
    move $v0, $zero
    blez $t7, 27f
     lui $s0, %hi(cameras)
    lui $s1, %hi(view_now)
    addiu $s1, $s1, %lo(view_now)
    addiu $s0, $s0, %lo(cameras)
26:
    sw $s0, 0x0($s1)
    sw $v0, 0x24($sp)
    lw $t9, 0x2C($s0)
    nop
    jalr $t9
     nop
    lw $v0, 0x24($sp)
    lui $t1, %hi(player_count)
    lbu $t1, %lo(player_count)($t1)
    addiu $v0, $v0, 0x1
    slt $at, $v0, $t1
    bne $at, $zero, 26b
     addiu $s0, $s0, 0xB0
27:
    jal ObjectsRun
     nop
    lw $ra, 0x1C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8000B690 ShopPaintOpen
# WHAT IT DOES: Opens the paint box once the list has made room for it.
# HOW: Waits for step 2. The cursor starts on the board's own design: its page
#   and place are the design's number divided by seven.
# Entry: nothing. Exit: nothing.
.section .text.ShopPaintOpen, "ax", @progbits
.globl ShopPaintOpen
ShopPaintOpen:
    addiu $sp, $sp, -0x28
    lui $t6, %hi(current_task)
    lw $t6, %lo(current_task)($t6)
    sw $ra, 0x24($sp)
    sw $s3, 0x20($sp)
    sw $s2, 0x1C($sp)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    lw $t7, 0x20($t6)
    li $at, 0x2
    bne $t7, $at, 3f
     lui $a0, %hi(ShopColorListInit)
    addiu $a0, $a0, %lo(ShopColorListInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    lui $t8, %hi(riders+0x6)
    lbu $t8, %lo(riders+0x6)($t8)
    lui $v0, %hi(board_colors)
    addu $v0, $v0, $t8
    lb $v0, %lo(board_colors)($v0)
    li $v1, 0x7
    div $zero, $v0, $v1
    lui $a0, %hi(ShopPaintRun)
    bne $v1, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $v1, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 2f
     nop
    break 6
2:
    lui $at, %hi(shop_color_cursor)
    addiu $a0, $a0, %lo(ShopPaintRun)
    move $a1, $zero
    mfhi $t9
    sb $t9, %lo(shop_color_cursor)($at)
    lui $at, %hi(shop_color_page)
    mflo $t0
    sb $t0, %lo(shop_color_page)($at)
    lui $at, %hi(menu_hold_frames)
    sh $zero, %lo(menu_hold_frames)($at)
    lui $at, %hi(menu_cancelled)
    jal TaskSetStep
     sb $zero, %lo(menu_cancelled)($at)
3:
    lui $s3, %hi(player_count)
    addiu $s3, $s3, %lo(player_count)
    lbu $t1, 0x0($s3)
    move $s0, $zero
    blez $t1, 5f
     lui $s1, %hi(cameras)
    lui $s2, %hi(view_now)
    addiu $s2, $s2, %lo(view_now)
    addiu $s1, $s1, %lo(cameras)
4:
    sw $s1, 0x0($s2)
    lw $t9, 0x2C($s1)
    nop
    jalr $t9
     nop
    lbu $t3, 0x0($s3)
    addiu $s0, $s0, 0x1
    slt $at, $s0, $t3
    bne $at, $zero, 4b
     addiu $s1, $s1, 0xB0
5:
    jal ObjectsRun
     nop
    lw $ra, 0x24($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8000B7B8 ShopPaintRun
# WHAT IT DOES: The paint box: seven designs, the other page, back, and out.
# HOW: Moves as the shop's first menu does. menu_cancelled makes a button stand for
#   an entry: left turns the page and B goes back. A or start on a design
#   paints the board with it.
# Entry: nothing. Exit: nothing.
.section .text.ShopPaintRun, "ax", @progbits
.globl ShopPaintRun
ShopPaintRun:
    lui $t6, %hi(shop_color_list_state)
    lbu $t6, %lo(shop_color_list_state)($t6)
    addiu $sp, $sp, -0x28
    slti $at, $t6, 0x2
    sw $ra, 0x1C($sp)
    sw $s1, 0x18($sp)
    bne $at, $zero, 22f
     sw $s0, 0x14($sp)
    lui $s1, %hi(shop_color_cursor)
    lui $a0, %hi(buttons_held)
    lw $a0, %lo(buttons_held)($a0)
    addiu $s1, $s1, %lo(shop_color_cursor)
    lui $v1, 0x1                         # 0x00010800
    lbu $a1, 0x0($s1)
    ori $v1, $v1, 0x800
    and $v0, $a0, $v1
    bne $v0, $zero, 1f
     move $t1, $a1
    lui $t0, 0x2                         # 0x00020400
    ori $t0, $t0, 0x400
    and $t7, $a0, $t0
    bne $t7, $zero, 1f
     lui $a3, %hi(menu_hold_frames)
    addiu $a3, $a3, %lo(menu_hold_frames)
    sh $zero, 0x0($a3)
1:
    lui $a2, %hi(buttons_pressed)
    lw $a2, %lo(buttons_pressed)($a2)
    lui $a3, %hi(menu_hold_frames)
    lui $t0, 0x2                         # 0x00020400
    and $t8, $a2, $v1
    ori $t0, $t0, 0x400
    bne $t8, $zero, 2f
     addiu $a3, $a3, %lo(menu_hold_frames)
    beq $v0, $zero, 4f
     and $t4, $a2, $t0
    lhu $v0, 0x0($a3)
    nop
    slti $at, $v0, 0xB
    bne $at, $zero, 4f
     li $at, 0x3
    div $zero, $v0, $at
    mfhi $t9
    bne $t9, $zero, 4f
     nop
2:
    lhu $v1, 0x0($a3)
    addiu $t3, $a1, -0x1
    bne $v1, $zero, 3f
     addiu $t2, $v1, 0x1
    sh $t2, 0x0($a3)
    andi $v1, $t2, 0xFFFF
3:
    blez $a1, 9f
     nop
    sb $t3, 0x0($s1)
    b 9f
     andi $a1, $t3, 0xFF
4:
    lhu $v1, 0x0($a3)
    bne $t4, $zero, 5f
     and $t5, $a0, $t0
    beq $t5, $zero, 7f
     slti $at, $v1, 0xB
    bne $at, $zero, 7f
     move $v0, $v1
    li $at, 0x3
    div $zero, $v0, $at
    mfhi $t6
    bne $t6, $zero, 8f
     lui $at, 0x8                         # 0x00080000
5:
    bne $v1, $zero, 6f
     slti $at, $a1, 0x9
    addiu $t7, $v1, 0x1
    sh $t7, 0x0($a3)
    andi $v1, $t7, 0xFFFF
6:
    beq $at, $zero, 9f
     addiu $t8, $a1, 0x1
    sb $t8, 0x0($s1)
    b 9f
     andi $a1, $t8, 0xFF
7:
    lui $at, 0x8                         # 0x00080200
8:
    ori $at, $at, 0x200
    and $t9, $a2, $at
    beq $t9, $zero, 9f
     lui $s0, %hi(menu_cancelled)
    addiu $s0, $s0, %lo(menu_cancelled)
    li $t2, 0x1
    sb $t2, 0x0($s0)
9:
    lui $s0, %hi(menu_cancelled)
    addiu $s0, $s0, %lo(menu_cancelled)
    beq $v1, $zero, 10f
     move $a0, $a1
    addiu $t3, $v1, 0x1
    andi $t4, $t3, 0xFFFF
    ori $at, $zero, 0xFFFF
    bne $t4, $at, 10f
     sh $t3, 0x0($a3)
    li $t5, 0xC
    sh $t5, 0x0($a3)
10:
    beq $a0, $t1, 11f
     li $a1, 0x32
    jal SoundPlay
     li $a0, 0x19
    lui $a2, %hi(buttons_pressed)
    lw $a2, %lo(buttons_pressed)($a2)
    nop
11:
    andi $t6, $a2, 0x4000
    beq $t6, $zero, 12f
     andi $t8, $a2, 0x8000
    li $t7, 0x2
    sb $t7, 0x0($s0)
12:
    bne $t8, $zero, 13f
     andi $t9, $a2, 0x1000
    bne $t9, $zero, 13f
     nop
    lbu $t2, 0x0($s0)
    nop
    beq $t2, $zero, 22f
     nop
13:
    lbu $a0, 0x0($s1)
    li $a1, 0x32
    slti $at, $a0, 0x7
    beq $at, $zero, 14f
     nop
    lbu $v0, 0x0($s0)
    nop
    beq $v0, $zero, 15f
     li $at, 0x7
14:
    jal SoundPlay
     li $a0, 0x18
    lui $a0, %hi(shop_color_cursor)
    lbu $a0, %lo(shop_color_cursor)($a0)
    lbu $v0, 0x0($s0)
    nop
    li $at, 0x7
15:
    beq $a0, $at, 16f
     li $at, 0x1
    bne $v0, $at, 18f
16:
     li $at, 0x2
    beq $v0, $at, 18f
     li $t3, 0x3
    lui $at, %hi(shop_color_list_state)
    sb $t3, %lo(shop_color_list_state)($at)
    li $at, 0x1
    bne $v0, $at, 17f
     lui $a0, %hi(ShopPaintTurnPage)
    li $t4, 0x1
    lui $at, %hi(shop_color_cursor_hidden)
    sb $t4, %lo(shop_color_cursor_hidden)($at)
17:
    sb $zero, 0x0($s0)
    addiu $a0, $a0, %lo(ShopPaintTurnPage)
    jal TaskSetStep
     move $a1, $zero
    b 22f
     nop
18:
    li $at, 0x8
    beq $a0, $at, 19f
     move $a1, $zero
    li $at, 0x2
    bne $v0, $at, 20f
     nop
19:
    lui $a0, %hi(ShopPaintBack)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ShopPaintBack)
    sb $zero, 0x0($s0)
    lui $t6, %hi(current_task)
    lw $t6, %lo(current_task)($t6)
    li $t5, 0x3
    b 22f
     sw $t5, 0x20($t6)
20:
    li $s0, 0x9
    bne $s0, $a0, 21f
     lui $a0, %hi(ShopPaintLeave)
    addiu $a0, $a0, %lo(ShopPaintLeave)
    jal TaskSetStep
     move $a1, $zero
    lui $t7, %hi(current_task)
    lw $t7, %lo(current_task)($t7)
    b 22f
     sw $s0, 0x20($t7)
21:
    lui $a0, %hi(ShopPaintBoard)
    addiu $a0, $a0, %lo(ShopPaintBoard)
    jal TaskSetStep
     move $a1, $zero
22:
    lui $t8, %hi(player_count)
    lbu $t8, %lo(player_count)($t8)
    move $v0, $zero
    blez $t8, 24f
     lui $s0, %hi(cameras)
    lui $s1, %hi(view_now)
    addiu $s1, $s1, %lo(view_now)
    addiu $s0, $s0, %lo(cameras)
23:
    sw $s0, 0x0($s1)
    sw $v0, 0x24($sp)
    lw $t9, 0x2C($s0)
    nop
    jalr $t9
     nop
    lw $v0, 0x24($sp)
    lui $t2, %hi(player_count)
    lbu $t2, %lo(player_count)($t2)
    addiu $v0, $v0, 0x1
    slt $at, $v0, $t2
    bne $at, $zero, 23b
     addiu $s0, $s0, 0xB0
24:
    jal ObjectsRun
     nop
    lw $ra, 0x1C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8000BAFC ShopPaintTurnPage
# WHAT IT DOES: Waits until the paint box has turned its page.
# HOW: The paint box sets its state back to open; the cursor then shows again.
# Entry: nothing. Exit: nothing.
.section .text.ShopPaintTurnPage, "ax", @progbits
.globl ShopPaintTurnPage
ShopPaintTurnPage:
    addiu $sp, $sp, -0x28
    lui $t6, %hi(shop_color_list_state)
    lbu $t6, %lo(shop_color_list_state)($t6)
    li $at, 0x2
    sw $ra, 0x24($sp)
    sw $s3, 0x20($sp)
    sw $s2, 0x1C($sp)
    sw $s1, 0x18($sp)
    bne $t6, $at, 1f
     sw $s0, 0x14($sp)
    lui $at, %hi(menu_hold_frames)
    sh $zero, %lo(menu_hold_frames)($at)
    lui $at, %hi(shop_color_cursor_hidden)
    lui $a0, %hi(ShopPaintRun)
    sb $zero, %lo(shop_color_cursor_hidden)($at)
    addiu $a0, $a0, %lo(ShopPaintRun)
    jal TaskSetStep
     move $a1, $zero
1:
    lui $s3, %hi(player_count)
    addiu $s3, $s3, %lo(player_count)
    lbu $t7, 0x0($s3)
    move $s0, $zero
    blez $t7, 3f
     lui $s1, %hi(cameras)
    lui $s2, %hi(view_now)
    addiu $s2, $s2, %lo(view_now)
    addiu $s1, $s1, %lo(cameras)
2:
    sw $s1, 0x0($s2)
    lw $t9, 0x2C($s1)
    nop
    jalr $t9
     nop
    lbu $t0, 0x0($s3)
    addiu $s0, $s0, 0x1
    slt $at, $s0, $t0
    bne $at, $zero, 2b
     addiu $s1, $s1, 0xB0
3:
    jal ObjectsRun
     nop
    lw $ra, 0x24($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8000BBB4 ShopPaintBack
# WHAT IT DOES: Goes back from the paint box to the levels.
# HOW: Waits for step 5, which the paint box sets when it is gone, and lets the
#   board in the window turn again.
# Entry: nothing. Exit: nothing.
.section .text.ShopPaintBack, "ax", @progbits
.globl ShopPaintBack
ShopPaintBack:
    addiu $sp, $sp, -0x28
    lui $v0, %hi(current_task)
    lw $v0, %lo(current_task)($v0)
    sw $ra, 0x24($sp)
    sw $s3, 0x20($sp)
    sw $s2, 0x1C($sp)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    lw $t6, 0x20($v0)
    li $at, 0x5
    bne $t6, $at, 3f
     lui $t7, %hi(board_scroll_step)
    lbu $t7, %lo(board_scroll_step)($t7)
    lui $at, %hi(menu_hold_frames)
    bne $t7, $zero, 1f
     lui $a0, %hi(ShopPaintLevelRun)
    lui $v1, %hi(board_menu)
    addiu $v1, $v1, %lo(board_menu)
    li $t8, 0x1
    b 2f
     sb $t8, 0x4($v1)
1:
    lui $v1, %hi(board_menu)
    addiu $v1, $v1, %lo(board_menu)
    li $t9, 0x1
    sb $t9, 0x8($v1)
2:
    sb $zero, 0x29($v1)
    sw $zero, 0x20($v0)
    sh $zero, %lo(menu_hold_frames)($at)
    addiu $a0, $a0, %lo(ShopPaintLevelRun)
    jal TaskSetStep
     move $a1, $zero
3:
    lui $s3, %hi(player_count)
    addiu $s3, $s3, %lo(player_count)
    lbu $t0, 0x0($s3)
    move $s0, $zero
    blez $t0, 5f
     lui $s1, %hi(cameras)
    lui $s2, %hi(view_now)
    addiu $s2, $s2, %lo(view_now)
    addiu $s1, $s1, %lo(cameras)
4:
    sw $s1, 0x0($s2)
    lw $t9, 0x2C($s1)
    nop
    jalr $t9
     nop
    lbu $t2, 0x0($s3)
    addiu $s0, $s0, 0x1
    slt $at, $s0, $t2
    bne $at, $zero, 4b
     addiu $s1, $s1, 0xB0
5:
    jal ObjectsRun
     nop
    lw $ra, 0x24($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8000BCA0 ShopPaintLeave
# WHAT IT DOES: Goes from the paint box to the shop's first menu.
# HOW: Waits for step 11, then clears what the list and its objects use.
# Entry: nothing. Exit: nothing.
.section .text.ShopPaintLeave, "ax", @progbits
.globl ShopPaintLeave
ShopPaintLeave:
    addiu $sp, $sp, -0x28
    sw $s0, 0x14($sp)
    lui $s0, %hi(current_task)
    addiu $s0, $s0, %lo(current_task)
    lw $t6, 0x0($s0)
    sw $ra, 0x24($sp)
    sw $s3, 0x20($sp)
    sw $s2, 0x1C($sp)
    sw $s1, 0x18($sp)
    lw $t7, 0x20($t6)
    li $at, 0xB
    bne $t7, $at, 1f
     lui $a0, %hi(ShopEntriesRun)
    addiu $a0, $a0, %lo(ShopEntriesRun)
    jal TaskSetStep
     move $a1, $zero
    lw $t9, 0x0($s0)
    li $t8, 0x1
    sw $t8, 0x18($t9)
    lw $t0, 0x0($s0)
    lui $v0, %hi(riders)
    sw $zero, 0x1C($t0)
    lw $t1, 0x0($s0)
    addiu $v0, $v0, %lo(riders)
    sw $zero, 0x20($t1)
    lbu $t2, 0x6($v0)
    li $at, 0x3
    div $zero, $t2, $at
    sb $zero, 0x8($v0)
    lui $at, %hi(menu_question_step)
    mfhi $t3
    sb $t3, 0x6($v0)
    sh $zero, %lo(menu_question_step)($at)
    lui $at, %hi(board_scroll_step)
    sb $zero, %lo(board_scroll_step)($at)
    lui $at, %hi(menu_hold_frames)
    sh $zero, %lo(menu_hold_frames)($at)
    lui $at, %hi(board_menu)
    sb $zero, %lo(board_menu)($at)
    lui $at, %hi(board_menu+0x4)
    sb $zero, %lo(board_menu+0x4)($at)
    lui $at, %hi(board_menu+0x8)
    sb $zero, %lo(board_menu+0x8)($at)
    lui $at, %hi(board_menu+0xC)
    sb $zero, %lo(board_menu+0xC)($at)
    lui $at, %hi(board_menu+0x10)
    sb $zero, %lo(board_menu+0x10)($at)
    lui $at, %hi(board_menu+0x14)
    sh $zero, %lo(board_menu+0x14)($at)
    lui $at, %hi(board_menu+0x1C)
    sh $zero, %lo(board_menu+0x1C)($at)
    lui $at, %hi(board_menu+0x24)
    sb $zero, %lo(board_menu+0x24)($at)
    lui $at, %hi(board_menu+0x1)
    sb $zero, %lo(board_menu+0x1)($at)
    lui $at, %hi(board_menu+0x5)
    sb $zero, %lo(board_menu+0x5)($at)
    lui $at, %hi(board_menu+0x9)
    sb $zero, %lo(board_menu+0x9)($at)
    lui $at, %hi(board_menu+0xD)
    sb $zero, %lo(board_menu+0xD)($at)
    lui $at, %hi(board_menu+0x11)
    sb $zero, %lo(board_menu+0x11)($at)
    lui $at, %hi(board_menu+0x16)
    sh $zero, %lo(board_menu+0x16)($at)
    lui $at, %hi(board_menu+0x1E)
    sh $zero, %lo(board_menu+0x1E)($at)
    lui $at, %hi(board_menu+0x25)
    sb $zero, %lo(board_menu+0x25)($at)
    lui $at, %hi(board_menu+0x2)
    sb $zero, %lo(board_menu+0x2)($at)
    lui $at, %hi(board_menu+0x6)
    sb $zero, %lo(board_menu+0x6)($at)
    lui $at, %hi(board_menu+0xA)
    sb $zero, %lo(board_menu+0xA)($at)
    lui $at, %hi(board_menu+0xE)
    sb $zero, %lo(board_menu+0xE)($at)
    lui $at, %hi(board_menu+0x12)
    sb $zero, %lo(board_menu+0x12)($at)
    lui $at, %hi(board_menu+0x18)
    sh $zero, %lo(board_menu+0x18)($at)
    lui $at, %hi(board_menu+0x20)
    sh $zero, %lo(board_menu+0x20)($at)
    lui $at, %hi(board_menu+0x26)
    sb $zero, %lo(board_menu+0x26)($at)
    lui $at, %hi(board_menu+0x3)
    sb $zero, %lo(board_menu+0x3)($at)
    lui $at, %hi(board_menu+0x7)
    sb $zero, %lo(board_menu+0x7)($at)
    lui $at, %hi(board_menu+0xB)
    sb $zero, %lo(board_menu+0xB)($at)
    lui $at, %hi(board_menu+0xF)
    sb $zero, %lo(board_menu+0xF)($at)
    lui $at, %hi(board_menu+0x13)
    sb $zero, %lo(board_menu+0x13)($at)
    lui $at, %hi(board_menu+0x1A)
    sh $zero, %lo(board_menu+0x1A)($at)
    lui $at, %hi(board_menu+0x22)
    sh $zero, %lo(board_menu+0x22)($at)
    lui $at, %hi(board_menu+0x27)
    lui $v0, %hi(board_menu)
    addiu $v0, $v0, %lo(board_menu)
    sb $zero, %lo(board_menu+0x27)($at)
    sb $zero, 0x28($v0)
    sh $zero, 0x2A($v0)
    sb $zero, 0x29($v0)
    sh $zero, 0x2C($v0)
    sb $zero, 0x2E($v0)
1:
    lui $s3, %hi(player_count)
    addiu $s3, $s3, %lo(player_count)
    lbu $t4, 0x0($s3)
    move $s0, $zero
    blez $t4, 3f
     lui $s1, %hi(cameras)
    lui $s2, %hi(view_now)
    addiu $s2, $s2, %lo(view_now)
    addiu $s1, $s1, %lo(cameras)
2:
    sw $s1, 0x0($s2)
    lw $t9, 0x2C($s1)
    nop
    jalr $t9
     nop
    lbu $t6, 0x0($s3)
    addiu $s0, $s0, 0x1
    slt $at, $s0, $t6
    bne $at, $zero, 2b
     addiu $s1, $s1, 0xB0
3:
    jal ObjectsRun
     nop
    lw $ra, 0x24($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8000BEC0 ShopPaintBoard
# WHAT IT DOES: Paints the board with the design under the cursor.
# HOW: Opens a second view over the first that shows the board in its old
#   design (board_design_tried), stores the new one, and starts the sparks. While the
#   second view closes, the new design is seen from the edges in.
# Entry: nothing. Exit: the save holds the new design.
.section .text.ShopPaintBoard, "ax", @progbits
.globl ShopPaintBoard
ShopPaintBoard:
    addiu $sp, $sp, -0x38
    lui $v0, %hi(paint_view_height)
    addiu $v0, $v0, %lo(paint_view_height)
    li $t6, 0x78
    sh $t6, 0x0($v0)
    lui $at, %hi(D_800E0A34)
    lwc1 $f4, %lo(D_800E0A34)($at)       # 0.666666687f
    lh $t7, 0x0($v0)
    sw $ra, 0x34($sp)
    li $t8, 0xA0
    li $t9, 0xF0
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    sw $s0, 0x28($sp)
    sw $t9, 0x18($sp)
    sw $t8, 0x14($sp)
    li $a0, 0x1
    li $a1, 0xE8
    li $a2, 0x78
    li $a3, 0x90
    swc1 $f4, 0x1C($sp)
    jal ViewOpen
     sw $t7, 0x10($sp)
    jal ViewMark
     li $a0, 0x1
    lui $t4, %hi(shop_color_page)
    lbu $t4, %lo(shop_color_page)($t4)
    lui $t0, %hi(riders+0x6)
    lbu $t0, %lo(riders+0x6)($t0)
    lui $t1, %hi(save_records)
    lui $t7, %hi(shop_color_cursor)
    lbu $t7, %lo(shop_color_cursor)($t7)
    addiu $t1, $t1, %lo(save_records)
    sll $t5, $t4, 3
    subu $t5, $t5, $t4
    addu $v0, $t0, $t1
    lb $t2, 0x3F($v0)
    sll $t6, $t5, 1
    sll $t8, $t7, 1
    addu $t9, $t6, $t8
    lui $t0, %hi(shop_page_colors)
    lui $at, %hi(board_design_tried)
    addu $t0, $t0, $t9
    addiu $t3, $t2, 0x1
    lhu $t0, %lo(shop_page_colors)($t0)
    sh $t3, %lo(board_design_tried)($at)
    lui $at, %hi(shop_color_list_state)
    li $t1, 0x6
    lui $a0, %hi(ShopColorSparksInit)
    sb $t0, 0x3F($v0)
    sb $t1, %lo(shop_color_list_state)($at)
    addiu $a0, $a0, %lo(ShopColorSparksInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(ShopPaintReveal)
    addiu $a0, $a0, %lo(ShopPaintReveal)
    jal TaskSetStep
     move $a1, $zero
    lui $s0, %hi(cameras)
    lui $s2, %hi(cameras+0x160)
    lui $s1, %hi(view_now)
    addiu $s1, $s1, %lo(view_now)
    addiu $s2, $s2, %lo(cameras+0x160)
    addiu $s0, $s0, %lo(cameras)
1:
    sw $s0, 0x0($s1)
    lw $t9, 0x2C($s0)
    nop
    jalr $t9
     nop
    addiu $s0, $s0, 0xB0
    bne $s0, $s2, 1b
     nop
    jal ObjectsRun
     nop
    li $a0, 0x17
    jal SoundPlay
     li $a1, 0x32
    lw $ra, 0x34($sp)
    lw $s0, 0x28($sp)
    lw $s1, 0x2C($sp)
    lw $s2, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8000C010 ShopPaintReveal
# WHAT IT DOES: Closes the second view over the board that is being painted.
# HOW: Four dots a frame; at none the view goes and the paint box is open again.
# Entry: nothing. Exit: nothing.
.section .text.ShopPaintReveal, "ax", @progbits
.globl ShopPaintReveal
ShopPaintReveal:
    addiu $sp, $sp, -0x38
    sw $s0, 0x28($sp)
    lui $s0, %hi(paint_view_height)
    addiu $s0, $s0, %lo(paint_view_height)
    lh $t6, 0x0($s0)
    sw $ra, 0x34($sp)
    addiu $t7, $t6, -0x4
    sh $t7, 0x0($s0)
    lh $v0, 0x0($s0)
    sw $s2, 0x30($sp)
    bgez $v0, 1f
     sw $s1, 0x2C($sp)
    sh $zero, 0x0($s0)
    lh $v0, 0x0($s0)
    nop
1:
    lui $at, %hi(D_800E0A38)
    lwc1 $f4, %lo(D_800E0A38)($at)       # 0.666666687f
    li $t8, 0xA0
    li $t9, 0xF0
    sw $t9, 0x18($sp)
    sw $t8, 0x14($sp)
    li $a0, 0x1
    li $a1, 0xE8
    li $a2, 0x78
    li $a3, 0x90
    sw $v0, 0x10($sp)
    jal ViewOpen
     swc1 $f4, 0x1C($sp)
    lh $t0, 0x0($s0)
    nop
    bne $t0, $zero, 2f
     nop
    jal ViewClose
     li $a0, 0x1
    lui $a0, %hi(ShopPaintRun)
    addiu $a0, $a0, %lo(ShopPaintRun)
    jal TaskSetStep
     move $a1, $zero
    li $t1, 0x2
    lui $at, %hi(shop_color_list_state)
    sb $t1, %lo(shop_color_list_state)($at)
    lui $at, %hi(board_design_tried)
    sh $zero, %lo(board_design_tried)($at)
2:
    lui $s0, %hi(cameras)
    lui $s2, %hi(cameras+0x160)
    lui $s1, %hi(view_now)
    addiu $s1, $s1, %lo(view_now)
    addiu $s2, $s2, %lo(cameras+0x160)
    addiu $s0, $s0, %lo(cameras)
3:
    sw $s0, 0x0($s1)
    lw $t9, 0x2C($s0)
    nop
    jalr $t9
     nop
    addiu $s0, $s0, 0xB0
    bne $s0, $s2, 3b
     nop
    jal ObjectsRun
     nop
    lw $ra, 0x34($sp)
    lw $s0, 0x28($sp)
    lw $s1, 0x2C($sp)
    lw $s2, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8000C114 ShopFadeOut
# WHAT IT DOES: Fades the shop out and ends it.
# HOW: When the screen is black it asks for the drawing to stop, waits until it
#   has and frees what was loaded. A player who then owns all nine boards gets
#   the third special board.
# Entry: nothing. Exit: scene_signal is 0.
.section .text.ShopFadeOut, "ax", @progbits
.globl ShopFadeOut
ShopFadeOut:
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t6, 0x0($v1)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $v0, 0x18($t6)
    li $at, 0xFF
    beq $v0, $at, 2f
     lui $t2, %hi(frames_free)
    sll $a0, $v0, 16
    sra $t7, $a0, 16
    move $a0, $t7
    li $a1, 0x24
    jal ScreenDarkStep
     li $a2, 0x1
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t8, 0x0($v1)
    li $at, 0xFF
    sw $v0, 0x18($t8)
    lw $t9, 0x0($v1)
    li $t1, 0x1
    lw $t0, 0x18($t9)
    nop
    bne $t0, $at, 1f
     lui $at, %hi(drawing_off)
    b 9f
     sb $t1, %lo(drawing_off)($at)
1:
    jal ObjectsRun
     nop
    b 10f
     lw $ra, 0x14($sp)
2:
    lbu $t2, %lo(frames_free)($t2)
    li $at, 0x2
    bne $t2, $at, 10f
     lw $ra, 0x14($sp)
    jal DataSlotsFreeScene
     nop
    lui $at, %hi(drawing_off)
    sb $zero, %lo(drawing_off)($at)
    lui $at, %hi(draw_wait_length)
    sb $zero, %lo(draw_wait_length)($at)
    lui $at, %hi(scene_signal)
    sw $zero, %lo(scene_signal)($at)
    jal TaskResume
     li $a0, 0x2
    jal TaskEnd
     li $a0, 0x4
    lui $t3, %hi(board_colors)
    lb $t3, %lo(board_colors)($t3)
    li $a0, -0x1
    bne $a0, $t3, 3f
     move $v1, $zero
    li $v1, 0x1
3:
    lui $v0, %hi(save_records+0x1)
    lui $a1, %hi(save_records+0x9)
    addiu $a1, $a1, %lo(save_records+0x9)
    addiu $v0, $v0, %lo(save_records+0x1)
4:
    lb $t4, 0x3F($v0)
    nop
    bne $a0, $t4, 5f
     nop
    addiu $v1, $v1, 0x1
5:
    lb $t5, 0x40($v0)
    nop
    bne $a0, $t5, 6f
     nop
    addiu $v1, $v1, 0x1
6:
    lb $t6, 0x41($v0)
    nop
    bne $a0, $t6, 7f
     nop
    addiu $v1, $v1, 0x1
7:
    lb $t7, 0x42($v0)
    addiu $v0, $v0, 0x4
    bne $a0, $t7, 8f
     nop
    addiu $v1, $v1, 0x1
8:
    bne $v0, $a1, 4b
     nop
    bne $v1, $zero, 9f
     lui $v0, %hi(save_records)
    addiu $v0, $v0, %lo(save_records)
    lbu $t8, 0x78D7($v0)
    nop
    ori $t9, $t8, 0x4
    sb $t9, 0x78D7($v0)
9:
    lw $ra, 0x14($sp)
10:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
