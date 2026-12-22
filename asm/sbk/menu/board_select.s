# The screen where the players choose their boards for a game.

.set noreorder
.set noat
.set nomacro

# @routine 80006F30 BoardSelectSetup
# WHAT IT DOES: Sets up the screen where the players choose their boards.
# HOW: Gives each player a window by how many there are, loads the pictures
#   and lists what each may take: the columns of common boards he owns one
#   of, and a fourth column when he owns a special one. Then turns the board
#   each had last time into a place on that list. For a special board with the
#   way back marked the place is one too low; that of rider 5 may so become
#   -1, which reads the entry before his list.
# Entry: nothing. Exit: nothing; the next frame runs BoardSelectRun.
.section .text.BoardSelectSetup, "ax", @progbits
.globl BoardSelectSetup
BoardSelectSetup:
    addiu $sp, $sp, -0xA8
    lui $t6, %hi(menu_mode)
    lbu $t6, %lo(menu_mode)($t6)
    sw $ra, 0x4C($sp)
    li $ra, 0x1
    sw $fp, 0x48($sp)
    sw $s7, 0x44($sp)
    sw $s6, 0x40($sp)
    sw $s5, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s3, 0x34($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    bne $ra, $t6, 1f
     sw $s0, 0x28($sp)
    jal SongPlay
     li $a0, 0x2
1:
    jal CameraResetAll
     nop
    jal ViewsReset
     nop
    lui $s3, %hi(player_count)
    addiu $s3, $s3, %lo(player_count)
    lbu $v0, 0x0($s3)
    li $ra, 0x1
    beq $v0, $ra, 2f
     li $at, 0x2
    beq $v0, $at, 3f
     move $a0, $zero
    li $t5, 0x3
    beq $v0, $t5, 4f
     li $at, 0x4
    beq $v0, $at, 4f
     nop
    lw $t3, 0x98($sp)
    b 5f
     nop
2:
    lui $at, %hi(D_800E09B0)
    lwc1 $f4, %lo(D_800E09B0)($at)       # 0.666666687f
    li $t7, 0xD0
    li $t8, 0xA0
    li $t9, 0xF0
    sw $t9, 0x18($sp)
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    move $a0, $zero
    li $a1, 0xE8
    li $a2, 0x78
    li $a3, 0x90
    jal ViewOpen
     swc1 $f4, 0x1C($sp)
    b 5f
     lui $t3, 0xA4                        # 0x00A40000
3:
    lui $at, %hi(D_800E09B4)
    lwc1 $f6, %lo(D_800E09B4)($at)       # 1.4482758f
    li $t6, 0x54
    li $t7, 0xA8
    li $t8, 0x74
    sw $t8, 0x18($sp)
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    li $a1, 0xE4
    li $a2, 0x4A
    li $a3, 0x84
    jal ViewOpen
     swc1 $f6, 0x1C($sp)
    lui $at, %hi(D_800E09B8)
    lwc1 $f8, %lo(D_800E09B8)($at)       # 1.4482758f
    li $t9, 0x54
    li $t6, 0xA8
    li $t7, 0x74
    li $a0, 0x1
    sw $t7, 0x18($sp)
    sw $t6, 0x14($sp)
    sw $t9, 0x10($sp)
    li $a1, 0xE4
    li $a2, 0xAE
    li $a3, 0x84
    jal ViewOpen
     swc1 $f8, 0x1C($sp)
    lui $t3, 0x89                        # 0x00894000
    b 5f
     ori $t3, $t3, 0x4000
4:
    lui $at, %hi(D_800E09BC)
    lwc1 $f10, %lo(D_800E09BC)($at)      # 1.33333337f
    li $t8, 0x40
    li $t9, 0x60
    li $t6, 0x60
    sw $t6, 0x18($sp)
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    move $a0, $zero
    li $a1, 0x78
    li $a2, 0x44
    li $a3, 0x44
    jal ViewOpen
     swc1 $f10, 0x1C($sp)
    lui $at, %hi(D_800E09C0)
    lwc1 $f16, %lo(D_800E09C0)($at)      # 1.33333337f
    li $t7, 0x40
    li $t8, 0x60
    li $t9, 0x60
    li $a0, 0x1
    sw $t9, 0x18($sp)
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    li $a1, 0x78
    li $a2, 0xA8
    li $a3, 0x44
    jal ViewOpen
     swc1 $f16, 0x1C($sp)
    lui $at, %hi(D_800E09C4)
    lwc1 $f18, %lo(D_800E09C4)($at)      # 1.33333337f
    li $t6, 0x40
    li $t7, 0x60
    li $t8, 0x60
    sw $t8, 0x18($sp)
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    li $a0, 0x2
    li $a1, 0x104
    li $a2, 0x44
    li $a3, 0x44
    jal ViewOpen
     swc1 $f18, 0x1C($sp)
    lui $at, %hi(D_800E09C8)
    lwc1 $f4, %lo(D_800E09C8)($at)       # 1.33333337f
    li $t9, 0x40
    li $t6, 0x60
    li $t7, 0x60
    li $a0, 0x3
    sw $t7, 0x18($sp)
    sw $t6, 0x14($sp)
    sw $t9, 0x10($sp)
    li $a1, 0x104
    li $a2, 0xA8
    li $a3, 0x44
    jal ViewOpen
     swc1 $f4, 0x1C($sp)
    lui $t3, 0x89                        # 0x00894000
    ori $t3, $t3, 0x4000
5:
    lui $v0, %hi(OrbitViewRun)
    addiu $v0, $v0, %lo(OrbitViewRun)
    lui $at, %hi(cameras+0x2C)
    sw $v0, %lo(cameras+0x2C)($at)
    lui $at, %hi(cameras+0x24)
    sw $t3, %lo(cameras+0x24)($at)
    lui $at, %hi(has_special_board)
    sb $zero, %lo(has_special_board)($at)
    lui $at, %hi(board_first_level)
    sb $zero, %lo(board_first_level)($at)
    lui $at, %hi(cameras+0xDC)
    sw $v0, %lo(cameras+0xDC)($at)
    lui $at, %hi(cameras+0xD4)
    sw $t3, %lo(cameras+0xD4)($at)
    lui $at, %hi(has_special_board+0x1)
    sb $zero, %lo(has_special_board+0x1)($at)
    lui $at, %hi(board_first_level+0x1)
    sb $zero, %lo(board_first_level+0x1)($at)
    lui $at, %hi(cameras+0x18C)
    sw $v0, %lo(cameras+0x18C)($at)
    lui $at, %hi(cameras+0x184)
    sw $t3, %lo(cameras+0x184)($at)
    lui $at, %hi(has_special_board+0x2)
    sb $zero, %lo(has_special_board+0x2)($at)
    lui $at, %hi(board_first_level+0x2)
    sb $zero, %lo(board_first_level+0x2)($at)
    lui $at, %hi(cameras+0x23C)
    sw $v0, %lo(cameras+0x23C)($at)
    lui $at, %hi(cameras+0x234)
    sw $t3, %lo(cameras+0x234)($at)
    lui $at, %hi(has_special_board+0x3)
    sb $zero, %lo(has_special_board+0x3)($at)
    lui $at, %hi(board_first_level+0x3)
    sb $zero, %lo(board_first_level+0x3)($at)
    lui $at, %hi(draw_wait_length)
    sb $zero, %lo(draw_wait_length)($at)
    lui $at, %hi(rider_menu_files_loaded)
    sb $zero, %lo(rider_menu_files_loaded)($at)
    lui $at, %hi(board_level_text_on)
    sb $zero, %lo(board_level_text_on)($at)
    lui $s1, %hi(current_task)
    lui $at, %hi(board_menu_left)
    addiu $s1, $s1, %lo(current_task)
    sb $zero, %lo(board_menu_left)($at)
    lw $t9, 0x0($s1)
    li $t8, 0xFF
    sw $t8, 0x18($t9)
    lw $t6, 0x0($s1)
    lui $at, %hi(screen_dark)
    lw $t7, 0x18($t6)
    lui $a0, 0x5D                        # 0x005D0000
    lui $a1, 0x5D                        # 0x005D0000
    addiu $a1, $a1, -0x32C0
    addiu $a0, $a0, -0x4580
    li $a2, 0x21
    jal FileLoadPacked
     sh $t7, %lo(screen_dark)($at)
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
    lui $s2, 0x15                        # 0x00150000
    lui $t8, 0x15                        # 0x00150000
    addiu $s2, $s2, -0x4BB0
    addiu $t8, $t8, 0x2A0
    subu $s0, $t8, $s2
    jal MemoryTake
     move $a0, $s0
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x18($v1)
    lh $a0, 0x18($v1)
    jal MemoryAddress
     nop
    move $a0, $s2
    move $a1, $v0
    jal CartRead
     move $a2, $s0
    lui $a0, 0x1F                        # 0x001F0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, 0x1A90
    addiu $a0, $a0, -0xAD0
    jal FileLoadPacked
     li $a2, 0xD
    lui $a0, 0x24                        # 0x00240000
    lui $a1, 0x25                        # 0x00250000
    addiu $a1, $a1, -0x3720
    addiu $a0, $a0, 0x5A80
    jal FileLoadPacked
     li $a2, 0x1F
    jal ObjectListInit
     move $a0, $zero
    lui $a0, %hi(MenuBackgroundInit)
    addiu $a0, $a0, %lo(MenuBackgroundInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    lui $at, %hi(board_menu_leave_frames)
    sb $zero, %lo(board_menu_leave_frames)($at)
    lui $at, %hi(menu_object_a)
    sw $zero, %lo(menu_object_a)($at)
    lui $at, %hi(menu_object_b)
    sw $zero, %lo(menu_object_b)($at)
    lui $at, %hi(menu_object_c)
    sw $zero, %lo(menu_object_c)($at)
    lui $at, %hi(scene_signal)
    sw $zero, %lo(scene_signal)($at)
    lui $at, %hi(board_design_tried)
    sh $zero, %lo(board_design_tried)($at)
    lui $at, %hi(shop_menu_choice)
    sb $zero, %lo(shop_menu_choice)($at)
    lw $t9, 0x0($s1)
    lui $a0, %hi(BoardSelectRun)
    sw $zero, 0x1C($t9)
    lw $t6, 0x0($s1)
    addiu $a0, $a0, %lo(BoardSelectRun)
    move $a1, $zero
    jal TaskSetStep
     sw $zero, 0x20($t6)
    lui $v0, %hi(riders)
    lui $v1, %hi(frame_counter)
    li $t5, 0x3
    li $ra, 0x1
    addiu $v1, $v1, %lo(frame_counter)
    addiu $v0, $v0, %lo(riders)
6:
    addiu $v0, $v0, 0x60C
    sltu $at, $v0, $v1
    bne $at, $zero, 6b
     sb $zero, -0x604($v0)
    lbu $t7, 0x0($s3)
    move $t3, $zero
    blez $t7, 23f
     sw $t7, 0x88($sp)
    lui $t9, %hi(board_list)
    addiu $t9, $t9, %lo(board_list)
    lui $s2, %hi(board_flash_frames)
    lui $t4, %hi(board_special_owned)
    lui $s3, %hi(board_scroll_step)
    lui $s4, %hi(menu_question_step)
    lui $s5, %hi(menu_hold_frames)
    lui $s6, %hi(board_list_unread_offset)
    lui $s7, %hi(board_list_offset)
    lui $a3, %hi(save_records)
    lui $fp, %hi(board_column_owned)
    lui $s1, %hi(has_special_board)
    addiu $s1, $s1, %lo(has_special_board)
    addiu $fp, $fp, %lo(board_column_owned)
    addiu $a3, $a3, %lo(save_records)
    addiu $s7, $s7, %lo(board_list_offset)
    addiu $s6, $s6, %lo(board_list_unread_offset)
    addiu $s5, $s5, %lo(menu_hold_frames)
    addiu $s4, $s4, %lo(menu_question_step)
    addiu $s3, $s3, %lo(board_scroll_step)
    addiu $t4, $t4, %lo(board_special_owned)
    addiu $s2, $s2, %lo(board_flash_frames)
    sw $t9, 0x50($sp)
    move $s0, $zero
    li $t2, 0xC
    li $t1, -0x3
    li $t0, -0x1
7:
    sb $zero, 0x0($s2)
    sb $zero, 0x0($t4)
    sb $zero, 0x0($s3)
    sh $zero, 0x0($s4)
    sh $zero, 0x0($s5)
    sw $zero, 0x0($s6)
    sw $zero, 0x0($s7)
    move $a1, $zero
    move $a2, $fp
8:
    move $v1, $zero
    move $a0, $zero
    addu $v0, $a3, $a1
9:
    lb $t6, 0x3F($v0)
    addiu $a0, $a0, 0x1
    slti $at, $a0, 0x3
    addiu $v0, $v0, 0x3
    bne $at, $zero, 9b
     addu $v1, $v1, $t6
    beq $v1, $t1, 10f
     addiu $a1, $a1, 0x1
    b 11f
     sb $ra, 0x0($a2)
10:
    sb $zero, 0x0($a2)
11:
    slti $at, $a1, 0x3
    bne $at, $zero, 8b
     addiu $a2, $a2, 0x1
    move $a0, $zero
    li $a1, 0x9
    addiu $v0, $a3, 0x9
12:
    lb $t7, 0x3F($v0)
    addiu $a1, $a1, 0x1
    slti $at, $a1, 0xC
    addiu $v0, $v0, 0x1
    bne $at, $zero, 12b
     addu $a0, $a0, $t7
    slti $at, $a0, -0x2
    bne $at, $zero, 13f
     addiu $s2, $s2, 0x1
    li $t8, 0x4
    sb $t8, 0x0($t4)
13:
    lbu $t9, 0x0($t4)
    li $at, 0x4
    bne $t9, $at, 14f
     addiu $t4, $t4, 0x1
    li $t6, 0x1
    sb $t6, 0x0($s1)
14:
    lw $v0, 0x50($sp)
    move $a1, $zero
15:
    sb $a1, 0x0($v0)
    addiu $a1, $a1, 0x1
    slti $at, $a1, 0x3
    bne $at, $zero, 15b
     addiu $v0, $v0, 0x1
    lbu $t7, 0x0($s1)
    addiu $s3, $s3, 0x1
    bne $ra, $t7, 21f
     addiu $s4, $s4, 0x2
    sll $t8, $t3, 2
    lui $t9, %hi(special_boards)
    addiu $t9, $t9, %lo(special_boards)
    subu $t8, $t8, $t3
    addu $a2, $t8, $t9
    li $a1, 0x9
    addiu $v0, $a3, 0x9
16:
    lb $t6, 0x3F($v0)
    nop
    beq $t0, $t6, 17f
     lui $at, %hi(board_list+0x3)
    addu $at, $at, $s0
    sb $a1, %lo(board_list+0x3)($at)
    b 18f
     li $a1, 0x9
17:
    addiu $a1, $a1, 0x1
    slti $at, $a1, 0xC
    bne $at, $zero, 16b
     addiu $v0, $v0, 0x1
    li $a1, 0x9
18:
    move $a0, $zero
    addiu $v0, $a3, 0x9
    move $v1, $a2
19:
    lb $t7, 0x3F($v0)
    sb $zero, 0x0($v1)
    beq $t0, $t7, 20f
     nop
    sb $a1, 0x0($v1)
    addiu $v1, $v1, 0x1
20:
    addiu $a1, $a1, 0x1
    bne $a1, $t2, 19b
     addiu $v0, $v0, 0x1
    b 22f
     lw $t8, 0x50($sp)
21:
    lui $at, %hi(board_list+0x3)
    addu $at, $at, $s0
    sb $zero, %lo(board_list+0x3)($at)
    lw $t8, 0x50($sp)
22:
    lw $t6, 0x88($sp)
    addiu $t3, $t3, 0x1
    addiu $t9, $t8, 0x4
    slt $at, $t3, $t6
    sw $t9, 0x50($sp)
    addiu $s5, $s5, 0x2
    addiu $s0, $s0, 0x4
    addiu $s6, $s6, 0x4
    addiu $s7, $s7, 0x4
    addiu $a3, $a3, 0x78F8
    addiu $fp, $fp, 0x3
    bne $at, $zero, 7b
     addiu $s1, $s1, 0x1
23:
    lw $t7, 0x88($sp)
    move $a1, $zero
    blez $t7, 41f
     lui $t0, %hi(riders)
    lui $t8, %hi(board_menu)
    addiu $t8, $t8, %lo(board_menu)
    lui $t3, %hi(menu_places)
    lui $t4, %hi(board_list)
    lui $s1, %hi(board_menu)
    lui $t1, %hi(board_first_level)
    addiu $t1, $t1, %lo(board_first_level)
    addiu $s1, $s1, %lo(board_menu)
    addiu $t4, $t4, %lo(board_list)
    addiu $t3, $t3, %lo(menu_places)
    move $a3, $t8
    move $t2, $t8
    addiu $t0, $t0, %lo(riders)
    li $s0, 0x5
24:
    lbu $a2, 0x6($t0)
    nop
    slti $at, $a2, 0x9
    bne $at, $zero, 26f
     nop
    slti $at, $a2, 0xC
    beq $at, $zero, 26f
     nop
    lbu $v1, 0x5($t0)
    move $a0, $t5
    bne $s0, $v1, 25f
     nop
    b 25f
     move $a0, $zero
25:
    lbu $v0, 0x2E($s1)
    b 30f
     nop
26:
    lbu $v0, 0x2E($s1)
    nop
    bne $ra, $v0, 27f
     nop
    lbu $v1, 0x5($t0)
    move $a0, $zero
    sb $zero, 0x2E($s1)
    b 30f
     andi $v0, $zero, 0xFF
27:
    div $zero, $a2, $t5
    lbu $v1, 0x5($t0)
    bne $t5, $zero, 28f
     nop
    break 7
28:
    li $at, -0x1
    bne $t5, $at, 29f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 29f
     nop
    break 6
29:
    mfhi $a0
    nop
    nop
30:
    bne $ra, $v0, 31f
     sb $a0, 0x0($t3)
    addiu $a0, $a0, -0x1
31:
    bne $s0, $v1, 32f
     addiu $t3, $t3, 0x1
    addu $t9, $t1, $a1
    b 39f
     sb $zero, 0x0($t9)
32:
    slti $at, $a2, 0x9
    beq $at, $zero, 35f
     nop
    div $zero, $a2, $t5
    addu $t7, $t1, $a1
    bne $t5, $zero, 33f
     nop
    break 7
33:
    li $at, -0x1
    bne $t5, $at, 34f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 34f
     nop
    break 6
34:
    mflo $t6
    sb $t6, 0x0($t7)
    b 40f
     addu $t9, $t4, $a0
35:
    slti $at, $a2, 0xC
    bne $at, $zero, 36f
     slti $at, $a2, 0x9
    addu $t8, $t1, $a1
    sb $zero, 0x0($t8)
    slti $at, $a2, 0x9
36:
    bne $at, $zero, 39f
     slti $at, $a2, 0xC
    beq $at, $zero, 39f
     move $v0, $zero
    sll $t9, $a1, 2
    lui $t6, %hi(special_boards)
    addiu $t6, $t6, %lo(special_boards)
    subu $t9, $t9, $a1
    addu $v1, $t9, $t6
37:
    lbu $t7, 0x0($v1)
    nop
    bne $t7, $a2, 38f
     nop
    addu $t8, $t1, $a1
    b 39f
     sb $v0, 0x0($t8)
38:
    addiu $v0, $v0, 0x1
    bne $v0, $t5, 37b
     addiu $v1, $v1, 0x1
39:
    addu $t9, $t4, $a0
40:
    lbu $t6, 0x0($t9)
    lw $t7, 0x88($sp)
    sb $zero, 0x0($a3)
    sb $zero, 0x4($a3)
    sb $zero, 0x8($a3)
    sb $zero, 0xC($a3)
    sb $zero, 0x10($a3)
    addiu $a1, $a1, 0x1
    sh $zero, 0x14($t2)
    sh $zero, 0x1C($t2)
    slt $at, $a1, $t7
    addiu $t4, $t4, 0x4
    addiu $t0, $t0, 0x60C
    addiu $a3, $a3, 0x1
    addiu $t2, $t2, 0x2
    sb $zero, 0x23($a3)
    bne $at, $zero, 24b
     sb $t6, -0x606($t0)
41:
    lui $s1, %hi(board_menu)
    addiu $s1, $s1, %lo(board_menu)
    lw $ra, 0x4C($sp)
    sb $zero, 0x28($s1)
    sh $zero, 0x2A($s1)
    sh $zero, 0x2C($s1)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    lw $s2, 0x30($sp)
    lw $s3, 0x34($sp)
    lw $s4, 0x38($sp)
    lw $s5, 0x3C($sp)
    lw $s6, 0x40($sp)
    lw $s7, 0x44($sp)
    lw $fp, 0x48($sp)
    jr $ra
     addiu $sp, $sp, 0xA8

# @routine 80007840 BoardSelectRun
# WHAT IT DOES: Runs the choosing of boards.
# HOW: First a player moves along the columns, and the list moves with him;
#   A or START opens the three levels of the board. There up and down choose the
#   level, A or START takes it and B closes it again. B in the list leaves the
#   screen for all, and so does its last place, which only one player alone
#   can reach. All ready, or all left and the lists still, starts a count, and
#   at 25 the screen ends. At the end each view is worked on in turn.
# Entry: nothing. Exit: nothing; each rider's chosen_board the board and chosen_design its
#   design, scene_signal 1 on the way back.
.section .text.BoardSelectRun, "ax", @progbits
.globl BoardSelectRun
BoardSelectRun:
    addiu $sp, $sp, -0xB0
    sw $s0, 0x18($sp)
    lui $s0, %hi(current_task)
    addiu $s0, $s0, %lo(current_task)
    lw $t6, 0x0($s0)
    sw $ra, 0x3C($sp)
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    lw $v0, 0x18($t6)
    move $a2, $zero
    beq $v0, $zero, 4f
     lui $a0, %hi(player_count)
    sll $a0, $v0, 16
    sra $t7, $a0, 16
    move $a0, $t7
    li $a1, 0x24
    jal ScreenDarkStep
     move $a2, $zero
    lw $t8, 0x0($s0)
    lui $t5, %hi(player_count)
    sw $v0, 0x18($t8)
    lw $t9, 0x0($s0)
    nop
    lw $t4, 0x18($t9)
    nop
    bne $t4, $zero, 3f
     nop
    lbu $t5, %lo(player_count)($t5)
    li $s7, 0x1
    bne $s7, $t5, 1f
     lui $a0, %hi(PlayerWindowsInit)
    lui $a0, %hi(BoardListInit)
    addiu $a0, $a0, %lo(BoardListInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    b 2f
     nop
1:
    addiu $a0, $a0, %lo(PlayerWindowsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x62
    lui $a0, %hi(BoardDoneSignsInit)
    addiu $a0, $a0, %lo(BoardDoneSignsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
2:
    lui $a0, %hi(BoardLevelsInit)
    addiu $a0, $a0, %lo(BoardLevelsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x61
    lui $at, %hi(board_levels_object)
    sw $v0, %lo(board_levels_object)($at)
3:
    lui $v0, %hi(board_menu_leave_frames)
    lbu $v0, %lo(board_menu_leave_frames)($v0)
    b 77f
     li $at, 0x19
4:
    lbu $a0, %lo(player_count)($a0)
    move $v1, $zero
    blez $a0, 7f
     lui $t6, %hi(riders)
    sll $t7, $a0, 2
    subu $t7, $t7, $a0
    sll $t7, $t7, 5
    addu $t7, $t7, $a0
    sll $t7, $t7, 2
    subu $t7, $t7, $a0
    sll $t7, $t7, 2
    addiu $v0, $t6, %lo(riders)
    addu $a1, $t7, $v0
    li $a3, 0x9
5:
    lbu $t8, 0x8($v0)
    addiu $v0, $v0, 0x60C
    bne $a3, $t8, 6f
     sltu $at, $v0, $a1
    addiu $v1, $v1, 0x1
    andi $t9, $v1, 0xFF
    move $v1, $t9
6:
    bne $at, $zero, 5b
     nop
7:
    bne $a0, $v1, 19f
     li $a3, 0x9
    blez $a0, 11f
     move $s2, $zero
    lui $t2, %hi(board_list_offset)
    lui $v0, %hi(menu_question_step)
    addiu $v0, $v0, %lo(menu_question_step)
    addiu $t2, $t2, %lo(board_list_offset)
    li $s7, 0x1
8:
    lw $t4, 0x0($t2)
    sll $t5, $s2, 1
    bne $t4, $zero, 9f
     addu $t7, $v0, $t5
    lh $v1, 0x0($t7)
    nop
    beq $s7, $v1, 9f
     nop
    beq $a3, $v1, 9f
     slti $at, $v1, 0x5
    bne $at, $zero, 10f
     nop
9:
    addiu $a2, $a2, 0x1
10:
    addiu $s2, $s2, 0x1
    slt $at, $s2, $a0
    bne $at, $zero, 8b
     addiu $t2, $t2, 0x4
    move $s2, $zero
11:
    bne $a2, $zero, 18f
     li $s7, 0x1
    slti $at, $a0, 0x3
    beq $at, $zero, 12f
     li $t7, 0xF
    b 13f
     move $v1, $a0
12:
    li $v1, 0x4
13:
    blez $v1, 17f
     lui $at, %hi(board_menu_leave_frames)
    andi $a0, $v1, 0x3
    beq $a0, $zero, 15f
     move $v0, $a0
    sll $t6, $s2, 2
    subu $t6, $t6, $s2
    sll $t6, $t6, 5
    addu $t6, $t6, $s2
    sll $t6, $t6, 2
    subu $t6, $t6, $s2
    lui $t8, %hi(riders)
    addiu $t8, $t8, %lo(riders)
    sll $t6, $t6, 2
    addu $s1, $t6, $t8
    li $fp, 0x3
14:
    addiu $s2, $s2, 0x1
    sb $fp, 0x8($s1)
    bne $v0, $s2, 14b
     addiu $s1, $s1, 0x60C
    beq $s2, $v1, 17f
15:
     sll $t9, $s2, 2
    sll $t5, $v1, 2
    subu $t5, $t5, $v1
    subu $t9, $t9, $s2
    sll $t9, $t9, 5
    sll $t5, $t5, 5
    addu $t5, $t5, $v1
    addu $t9, $t9, $s2
    sll $t9, $t9, 2
    sll $t5, $t5, 2
    lui $t4, %hi(riders)
    addiu $t4, $t4, %lo(riders)
    subu $t5, $t5, $v1
    subu $t9, $t9, $s2
    sll $t9, $t9, 2
    sll $t5, $t5, 2
    addu $v0, $t5, $t4
    addu $s1, $t9, $t4
    li $fp, 0x3
16:
    addiu $s1, $s1, 0x1830
    sb $fp, -0x1828($s1)
    sb $fp, -0x121C($s1)
    sb $fp, -0xC10($s1)
    bne $s1, $v0, 16b
     sb $fp, -0x604($s1)
17:
    sb $t7, %lo(board_menu_leave_frames)($at)
    lui $at, %hi(scene_signal)
    sw $s7, %lo(scene_signal)($at)
18:
    lui $v0, %hi(board_menu_leave_frames)
    lbu $v0, %lo(board_menu_leave_frames)($v0)
    b 77f
     li $at, 0x19
19:
    lui $a1, %hi(board_menu_leave_frames)
    addiu $a1, $a1, %lo(board_menu_leave_frames)
    lbu $v1, 0x0($a1)
    nop
    bne $v1, $zero, 75f
     move $v0, $v1
    blez $a0, 76f
     move $s2, $zero
    lui $s5, %hi(menu_question_step)
    lui $s1, %hi(riders)
    addiu $s1, $s1, %lo(riders)
    addiu $s5, $s5, %lo(menu_question_step)
    sw $zero, 0x6C($sp)
    sw $a2, 0xA0($sp)
    li $fp, 0x3
    li $s7, 0x1
    li $s6, 0x1
20:
    lh $v1, 0x0($s5)
    lui $t7, %hi(board_flash_frames)
    bne $v1, $zero, 45f
     addiu $t7, $t7, %lo(board_flash_frames)
    lui $t6, %hi(board_menu)
    addu $t6, $t6, $s2
    lbu $t6, %lo(board_menu)($t6)
    nop
    bne $s7, $t6, 69f
     nop
    lbu $t8, 0x8($s1)
    lui $t9, %hi(board_scroll_step)
    bne $t8, $zero, 69f
     addiu $t9, $t9, %lo(board_scroll_step)
    addu $s4, $s2, $t9
    lbu $t5, 0x0($s4)
    lui $t7, %hi(board_menu_left)
    andi $t4, $t5, 0x1
    bne $t4, $zero, 69f
     nop
    lbu $t7, %lo(board_menu_left)($t7)
    sll $v0, $s2, 2
    bne $s7, $t7, 21f
     lui $t8, %hi(board_list_offset)
    li $t6, 0x9
    b 69f
     sb $t6, 0x8($s1)
21:
    lui $t9, %hi(menu_places)
    lui $t5, %hi(buttons_held)
    addiu $t5, $t5, %lo(buttons_held)
    addiu $t9, $t9, %lo(menu_places)
    addu $s3, $s2, $t9
    addu $v1, $v0, $t5
    addiu $t8, $t8, %lo(board_list_offset)
    lbu $t5, 0x5($s1)
    lw $t4, 0x6C($sp)
    addu $t2, $v0, $t8
    lui $t9, %hi(board_list)
    lui $t7, %hi(menu_hold_frames)
    lui $t6, %hi(buttons_pressed)
    addiu $t6, $t6, %lo(buttons_pressed)
    addiu $t7, $t7, %lo(menu_hold_frames)
    addiu $t9, $t9, %lo(board_list)
    sll $t8, $s2, 2
    li $at, 0x5
    addu $t3, $t8, $t9
    addu $t0, $v0, $t6
    beq $t5, $at, 22f
     addu $s0, $t4, $t7
    lui $t4, %hi(has_special_board)
    addu $t4, $t4, $s2
    lbu $t4, %lo(has_special_board)($t4)
    li $t1, 0x4
    bne $t4, $zero, 23f
     nop
22:
    b 23f
     andi $t1, $fp, 0xFF
23:
    slti $at, $a0, 0x2
    bne $at, $zero, 24f
     sb $t1, 0x96($sp)
    addiu $t1, $t1, -0x1
    andi $t7, $t1, 0xFF
    move $t1, $t7
24:
    lw $a1, 0x0($v1)
    lui $at, 0x1                         # 0x00010800
    lb $a2, 0x0($s3)
    ori $at, $at, 0x800
    and $a0, $a1, $at
    bne $a0, $zero, 25f
     sb $a2, 0x95($sp)
    lui $at, 0x2                         # 0x00020400
    ori $at, $at, 0x400
    and $t6, $a1, $at
    bne $t6, $zero, 25f
     nop
    sh $zero, 0x0($s0)
25:
    lw $a3, 0x0($t0)
    lui $at, 0x1                         # 0x00010800
    ori $at, $at, 0x800
    and $t8, $a3, $at
    bne $t8, $zero, 26f
     nop
    beq $a0, $zero, 28f
     lui $at, 0x2                         # 0x00020000
    lhu $v0, 0x0($s0)
    nop
    slti $at, $v0, 0x9
    bne $at, $zero, 28f
     lui $at, 0x2                         # 0x00020000
26:
    lhu $v0, 0x0($s0)
    addiu $t5, $a2, -0x1
    bne $v0, $zero, 27f
     addiu $t9, $v0, 0x1
    sh $t9, 0x0($s0)
27:
    blez $a2, 31f
     li $a0, 0x19
    lui $t4, %hi(board_first_level)
    addiu $t4, $t4, %lo(board_first_level)
    addu $t7, $s2, $t4
    sb $t5, 0x0($s3)
    sw $t7, 0x58($sp)
    li $a1, 0x32
    sw $t0, 0x48($sp)
    sb $t1, 0x97($sp)
    sw $t2, 0x70($sp)
    jal SoundPlay
     sw $t3, 0x44($sp)
    lw $t6, 0x58($sp)
    lw $t0, 0x48($sp)
    lbu $t1, 0x97($sp)
    lw $t2, 0x70($sp)
    lw $t3, 0x44($sp)
    sb $zero, 0x0($t6)
    lb $a2, 0x0($s3)
    lw $a3, 0x0($t0)
    b 32f
     lhu $v0, 0x0($s0)
    lui $at, 0x2                         # 0x00020400
28:
    ori $at, $at, 0x400
    and $t8, $a3, $at
    bne $t8, $zero, 29f
     lui $at, 0x2                         # 0x00020400
    ori $at, $at, 0x400
    and $t9, $a1, $at
    beq $t9, $zero, 31f
     nop
    lhu $v0, 0x0($s0)
    nop
    slti $at, $v0, 0x9
    bne $at, $zero, 31f
     nop
29:
    lhu $v0, 0x0($s0)
    slt $at, $a2, $t1
    bne $v0, $zero, 30f
     addiu $t5, $v0, 0x1
    sh $t5, 0x0($s0)
30:
    beq $at, $zero, 31f
     addiu $t4, $a2, 0x1
    lui $t7, %hi(board_first_level)
    addiu $t7, $t7, %lo(board_first_level)
    addu $t6, $s2, $t7
    sb $t4, 0x0($s3)
    sw $t6, 0x58($sp)
    li $a0, 0x19
    li $a1, 0x32
    sw $t0, 0x48($sp)
    sb $t1, 0x97($sp)
    sw $t2, 0x70($sp)
    jal SoundPlay
     sw $t3, 0x44($sp)
    lw $t8, 0x58($sp)
    lw $t0, 0x48($sp)
    lbu $t1, 0x97($sp)
    lw $t2, 0x70($sp)
    lw $t3, 0x44($sp)
    sb $zero, 0x0($t8)
    lb $a2, 0x0($s3)
    lw $a3, 0x0($t0)
    nop
31:
    lhu $v0, 0x0($s0)
32:
    ori $at, $zero, 0xFFFF
    beq $v0, $zero, 33f
     addiu $t9, $v0, 0x1
    andi $t5, $t9, 0xFFFF
    bne $t5, $at, 33f
     sh $t9, 0x0($s0)
    li $t4, 0xA
    sh $t4, 0x0($s0)
33:
    lbu $v1, 0x96($sp)
    lbu $v0, 0x95($sp)
    beq $v1, $a2, 35f
     addu $t5, $t3, $v1
    beq $v1, $v0, 35f
     nop
    beq $v0, $a2, 35f
     nop
    lbu $t7, 0x0($s4)
    slt $at, $v0, $a2
    addiu $t6, $t7, 0x1
    beq $at, $zero, 34f
     sb $t6, 0x0($s4)
    lui $t8, 0xFF80                      # 0xFF800000
    b 35f
     sw $t8, 0x0($t2)
34:
    lui $t9, 0x80                        # 0x00800000
    sw $t9, 0x0($t2)
35:
    bne $v1, $a2, 36f
     addu $t7, $t3, $a2
    lbu $t4, -0x1($t5)
    lui $at, %hi(board_menu+0x2E)
    sb $t4, 0x6($s1)
    b 37f
     sb $s6, %lo(board_menu+0x2E)($at)
36:
    lbu $t6, 0x0($t7)
    lui $at, %hi(board_menu+0x2E)
    sb $t6, 0x6($s1)
    sb $zero, %lo(board_menu+0x2E)($at)
37:
    lw $t8, 0x0($t2)
    andi $t9, $a3, 0x1000
    bne $t8, $zero, 44f
     andi $t5, $a3, 0x4000
    bne $t9, $zero, 38f
     andi $t5, $a3, 0x8000
    beq $t5, $zero, 43f
38:
     lui $t4, %hi(player_count)
    lbu $t4, %lo(player_count)($t4)
    lui $t7, %hi(menu_places)
    bne $s7, $t4, 39f
     nop
    lb $t7, %lo(menu_places)($t7)
    li $a0, 0x18
    bne $t1, $t7, 39f
     nop
    jal SoundPlay
     li $a1, 0x32
    li $t6, 0x9
    lui $at, %hi(riders+0x8)
    sb $t6, %lo(riders+0x8)($at)
    lui $at, %hi(board_menu_left)
    sb $s6, %lo(board_menu_left)($at)
    lui $at, %hi(scene_signal)
    b 69f
     sw $s7, %lo(scene_signal)($at)
39:
    lbu $v0, 0x6($s1)
    li $a0, 0x18
    slti $at, $v0, 0x9
    beq $at, $zero, 40f
     li $a1, 0x32
    slti $at, $v0, 0x9
    beq $at, $zero, 69f
     sll $t8, $s2, 2
    subu $t8, $t8, $s2
    addu $t9, $t8, $a2
    lui $t5, %hi(board_column_owned)
    addu $t5, $t5, $t9
    lb $t5, %lo(board_column_owned)($t5)
    nop
    beq $t5, $zero, 69f
40:
     lui $t4, %hi(board_flash_frames)
    addiu $t4, $t4, %lo(board_flash_frames)
    addu $a2, $s2, $t4
    jal SoundPlay
     sw $a2, 0x78($sp)
    lbu $t7, 0x5($s1)
    lw $a2, 0x78($sp)
    li $at, 0x5
    bne $t7, $at, 41f
     sb $s6, 0x8($s1)
    li $a0, 0x40
    li $a1, 0x32
    jal SoundPlay
     sw $a2, 0x78($sp)
    lw $a2, 0x78($sp)
    b 42f
     li $t9, 0x9
41:
    lb $t6, 0x0($s3)
    lui $a0, %hi(board_column_voices)
    sll $t8, $t6, 1
    addu $a0, $a0, $t8
    lh $a0, %lo(board_column_voices)($a0)
    li $a1, 0x32
    jal SoundPlay
     sw $a2, 0x78($sp)
    lw $a2, 0x78($sp)
    nop
    li $t9, 0x9
42:
    sh $t9, 0x0($s5)
    sb $s6, 0x0($a2)
    b 69f
     sh $zero, 0x0($s0)
43:
    andi $t5, $a3, 0x4000
44:
    beq $t5, $zero, 69f
     li $a0, 0x18
    jal SoundPlay
     li $a1, 0x32
    li $t4, 0x9
    sb $t4, 0x8($s1)
    lui $at, %hi(board_menu_left)
    b 69f
     sb $s6, %lo(board_menu_left)($at)
45:
    li $at, 0x9
    bne $v1, $at, 46f
     addu $a2, $s2, $t7
    lbu $t6, 0x0($a2)
    nop
    addiu $t8, $t6, 0x1
    b 47f
     sb $t8, 0x0($a2)
46:
    sb $zero, 0x0($a2)
47:
    slti $at, $v1, 0x2
    bne $at, $zero, 69f
     slti $at, $v1, 0x5
    beq $at, $zero, 69f
     lui $t9, %hi(board_menu_left)
    lbu $t9, %lo(board_menu_left)($t9)
    sll $v0, $s2, 2
    bne $s7, $t9, 48f
     lui $a1, %hi(buttons_held)
    li $t5, 0x9
    b 69f
     sb $t5, 0x8($s1)
48:
    addu $a1, $a1, $v0
    lw $a1, %lo(buttons_held)($a1)
    lui $at, 0x1                         # 0x00010800
    lw $t7, 0x6C($sp)
    ori $at, $at, 0x800
    lui $t4, %hi(has_special_board)
    lui $t6, %hi(menu_hold_frames)
    lui $t8, %hi(buttons_pressed)
    addiu $t8, $t8, %lo(buttons_pressed)
    addiu $t6, $t6, %lo(menu_hold_frames)
    addiu $t4, $t4, %lo(has_special_board)
    and $a0, $a1, $at
    addu $s3, $s2, $t4
    addu $t0, $v0, $t8
    bne $a0, $zero, 49f
     addu $s0, $t7, $t6
    lui $at, 0x2                         # 0x00020400
    ori $at, $at, 0x400
    and $t9, $a1, $at
    bne $t9, $zero, 49f
     nop
    sh $zero, 0x0($s0)
49:
    lw $a3, 0x0($t0)
    lui $at, 0x1                         # 0x00010800
    ori $at, $at, 0x800
    and $t5, $a3, $at
    bne $t5, $zero, 50f
     nop
    beq $a0, $zero, 53f
     lui $at, 0x2                         # 0x00020000
    lhu $v0, 0x0($s0)
    nop
    slti $at, $v0, 0x9
    bne $at, $zero, 52f
     andi $t4, $v0, 0x1
    beq $t4, $zero, 53f
     lui $at, 0x2                         # 0x00020000
50:
    lhu $v0, 0x0($s0)
    slti $at, $v1, 0x3
    bne $v0, $zero, 51f
     addiu $t7, $v0, 0x1
    sh $t7, 0x0($s0)
51:
    bne $at, $zero, 56f
     addiu $t6, $v1, -0x1
    sh $t6, 0x0($s5)
    li $a0, 0x19
    li $a1, 0x32
    jal SoundPlay
     sw $t0, 0x48($sp)
    lw $t0, 0x48($sp)
    lh $v1, 0x0($s5)
    lw $a3, 0x0($t0)
    b 57f
     lhu $v0, 0x0($s0)
52:
    lui $at, 0x2                         # 0x00020400
53:
    ori $at, $at, 0x400
    and $t8, $a3, $at
    bne $t8, $zero, 54f
     lui $at, 0x2                         # 0x00020400
    ori $at, $at, 0x400
    and $t9, $a1, $at
    beq $t9, $zero, 56f
     nop
    lhu $v0, 0x0($s0)
    nop
    slti $at, $v0, 0x9
    bne $at, $zero, 56f
     andi $t5, $v0, 0x1
    beq $t5, $zero, 56f
     nop
54:
    lhu $v0, 0x0($s0)
    lui $t4, %hi(board_menu)
    addiu $t4, $t4, %lo(board_menu)
    bne $v0, $zero, 55f
     addu $a2, $s2, $t4
    addiu $t7, $v0, 0x1
    sh $t7, 0x0($s0)
55:
    lbu $t6, 0x24($a2)
    addiu $t9, $v1, 0x1
    addiu $t8, $t6, 0x1
    slt $at, $v1, $t8
    beq $at, $zero, 56f
     li $a0, 0x19
    sh $t9, 0x0($s5)
    li $a1, 0x32
    jal SoundPlay
     sw $t0, 0x48($sp)
    lw $t0, 0x48($sp)
    lh $v1, 0x0($s5)
    lw $a3, 0x0($t0)
    nop
56:
    lhu $v0, 0x0($s0)
57:
    ori $at, $zero, 0xFFFF
    beq $v0, $zero, 58f
     addiu $t5, $v0, 0x1
    andi $t4, $t5, 0xFFFF
    bne $t4, $at, 58f
     sh $t5, 0x0($s0)
    li $t7, 0xA
    sh $t7, 0x0($s0)
58:
    lbu $t6, 0x0($s3)
    lui $t8, %hi(menu_places)
    bne $s7, $t6, 59f
     addu $t8, $t8, $s2
    lb $t8, %lo(menu_places)($t8)
    li $at, 0x3
    bne $t8, $at, 59f
     sll $t9, $s2, 2
    subu $t9, $t9, $s2
    addu $t5, $t9, $v1
    lui $t4, %hi(board_list+0xE)
    addu $t4, $t4, $t5
    lbu $t4, %lo(board_list+0xE)($t4)
    b 60f
     sb $t4, 0x6($s1)
59:
    lbu $t6, 0x6($s1)
    li $at, 0x3
    div $zero, $t6, $at
    sll $t7, $v1, 2
    subu $t7, $t7, $v1
    mfhi $t8
    addu $t9, $t7, $t8
    addiu $t5, $t9, -0x6
    sb $t5, 0x6($s1)
60:
    andi $t4, $a3, 0x8000
    bne $t4, $zero, 61f
     andi $t6, $a3, 0x1000
    beq $t6, $zero, 68f
     andi $t5, $a3, 0x4000
61:
    lui $t7, %hi(board_menu)
    lw $t9, 0x6C($sp)
    addiu $t7, $t7, %lo(board_menu)
    lui $t8, %hi(board_scroll_step)
    addiu $t8, $t8, %lo(board_scroll_step)
    addu $a2, $s2, $t7
    sw $a2, 0x78($sp)
    addu $s4, $s2, $t8
    li $a0, 0x18
    li $a1, 0x32
    jal SoundPlay
     addu $s0, $t9, $t7
    li $t5, 0x2
    sb $t5, 0x8($s1)
    lui $at, %hi(board_level_text_on)
    sb $s6, %lo(board_level_text_on)($at)
    lbu $t4, 0x0($s3)
    lw $a2, 0x78($sp)
    bne $s7, $t4, 62f
     lui $t6, %hi(menu_places)
    addu $t6, $t6, $s2
    lb $t6, %lo(menu_places)($t6)
    li $at, 0x3
    bne $t6, $at, 62f
     sll $t8, $s2, 2
    lh $v1, 0x0($s5)
    subu $t8, $t8, $s2
    lui $t7, %hi(board_list+0xE)
    addu $t9, $t8, $v1
    addu $t7, $t7, $t9
    lbu $t7, %lo(board_list+0xE)($t7)
    b 64f
     sb $t7, 0x6($s1)
62:
    lbu $t5, 0x5($s1)
    li $at, 0x5
    bne $t5, $at, 63f
     move $v0, $zero
    b 63f
     li $v0, 0xC
63:
    lbu $t6, 0x6($s1)
    li $at, 0x3
    div $zero, $t6, $at
    lh $v1, 0x0($s5)
    nop
    sll $t4, $v1, 2
    subu $t4, $t4, $v1
    mfhi $t8
    addu $t9, $t4, $t8
    addu $t7, $t9, $v0
    addiu $t5, $t7, -0x6
    sb $t5, 0x6($s1)
64:
    lbu $v0, 0x6($s1)
    sll $t6, $s2, 4
    slti $at, $v0, 0x9
    bne $at, $zero, 65f
     subu $t6, $t6, $s2
    b 66f
     sb $zero, 0x7($s1)
65:
    sll $t6, $t6, 3
    addu $t6, $t6, $s2
    sll $t6, $t6, 5
    subu $t6, $t6, $s2
    sll $t6, $t6, 3
    addu $t4, $t6, $v0
    lui $t8, %hi(board_colors)
    addu $t8, $t8, $t4
    lb $t8, %lo(board_colors)($t8)
    nop
    sb $t8, 0x7($s1)
66:
    lbu $t7, 0x0($s4)
    addiu $t9, $v1, 0x3
    bne $t7, $zero, 67f
     sh $t9, 0x0($s5)
    sb $s6, 0xC($a2)
    sh $zero, 0x14($s0)
    b 69f
     sb $fp, 0x4($a2)
67:
    sb $s6, 0x10($a2)
    sh $zero, 0x1C($s0)
    b 69f
     sb $fp, 0x8($a2)
68:
    beq $t5, $zero, 69f
     li $a0, 0x18
    lui $t8, %hi(board_list)
    addiu $t8, $t8, %lo(board_list)
    lui $t6, %hi(menu_places)
    sll $t4, $s2, 2
    addu $t3, $t4, $t8
    addiu $t6, $t6, %lo(menu_places)
    addu $s3, $s2, $t6
    sw $t3, 0x44($sp)
    jal SoundPlay
     li $a1, 0x32
    lw $t3, 0x44($sp)
    lb $t5, 0x0($s3)
    lh $t9, 0x0($s5)
    addu $t6, $t3, $t5
    lbu $t4, 0x0($t6)
    addiu $t7, $t9, 0x3
    sh $zero, 0x0($s0)
    sh $t7, 0x0($s5)
    sb $t4, 0x6($s1)
69:
    lbu $t8, 0x8($s1)
    li $at, 0x2
    bne $t8, $at, 73f
     lui $t9, %hi(board_menu_left)
    lbu $t9, %lo(board_menu_left)($t9)
    sll $t5, $s2, 2
    bne $s7, $t9, 70f
     lui $t6, %hi(buttons_pressed)
    li $t7, 0x9
    b 73f
     sb $t7, 0x8($s1)
70:
    addu $t6, $t6, $t5
    lw $t6, %lo(buttons_pressed)($t6)
    lw $t9, 0xA0($sp)
    andi $t4, $t6, 0x4000
    beq $t4, $zero, 72f
     addiu $t7, $t9, 0x1
    lui $t8, %hi(board_menu)
    lw $t7, 0x6C($sp)
    addiu $t8, $t8, %lo(board_menu)
    lui $t9, %hi(board_scroll_step)
    lui $t5, %hi(menu_hold_frames)
    addiu $t5, $t5, %lo(menu_hold_frames)
    addiu $t9, $t9, %lo(board_scroll_step)
    addu $a2, $s2, $t8
    sw $a2, 0x78($sp)
    addu $s4, $s2, $t9
    li $a0, 0x18
    li $a1, 0x32
    jal SoundPlay
     addu $s0, $t7, $t5
    sh $zero, 0x0($s0)
    lui $at, %hi(board_level_text_on)
    sb $zero, %lo(board_level_text_on)($at)
    lh $t6, 0x0($s5)
    lbu $t8, 0x0($s4)
    lw $a2, 0x78($sp)
    addiu $t4, $t6, -0x3
    sb $s6, 0x8($s1)
    bne $t8, $zero, 71f
     sh $t4, 0x0($s5)
    b 73f
     sb $s6, 0x4($a2)
71:
    b 73f
     sb $s6, 0x8($a2)
72:
    sw $t7, 0xA0($sp)
73:
    lui $a0, %hi(player_count)
    lbu $a0, %lo(player_count)($a0)
    lw $t5, 0xA0($sp)
    addiu $s2, $s2, 0x1
    bne $t5, $a0, 74f
     addiu $s5, $s5, 0x2
    lui $at, %hi(board_menu_leave_frames)
    sb $s6, %lo(board_menu_leave_frames)($at)
74:
    lw $t6, 0x6C($sp)
    slt $at, $s2, $a0
    addiu $t4, $t6, 0x2
    sw $t4, 0x6C($sp)
    bne $at, $zero, 20b
     addiu $s1, $s1, 0x60C
    lui $v0, %hi(board_menu_leave_frames)
    lbu $v0, %lo(board_menu_leave_frames)($v0)
    b 77f
     li $at, 0x19
75:
    addiu $t8, $v1, 0x1
    sb $t8, 0x0($a1)
    andi $v0, $t8, 0xFF
76:
    li $at, 0x19
77:
    bne $v0, $at, 78f
     lui $a0, %hi(BoardSelectLeave)
    addiu $a0, $a0, %lo(BoardSelectLeave)
    jal TaskSetStep
     move $a1, $zero
    lui $t9, %hi(scene_signal)
    lw $t9, %lo(scene_signal)($t9)
    nop
    bne $t9, $zero, 78f
     nop
    jal SongStop
     li $a0, 0x8
78:
    lui $v0, %hi(cameras)
    lui $s1, %hi(current_camera)
    lui $s0, %hi(view_now)
    addiu $s0, $s0, %lo(view_now)
    addiu $s1, $s1, %lo(current_camera)
    addiu $v0, $v0, %lo(cameras)
79:
    sw $v0, 0x0($s0)
    sw $v0, 0x78($sp)
    lw $t9, 0x2C($v0)
    nop
    jalr $t9
     nop
    lw $v0, 0x78($sp)
    nop
    addiu $v0, $v0, 0xB0
    bne $v0, $s1, 79b
     nop
    jal ObjectsRun
     nop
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
     addiu $sp, $sp, 0xB0

# @routine 8000854C BoardSelectLeave
# WHAT IT DOES: Leaves the choosing of boards.
# HOW: Fades out; once the last frame is off the screen, wakes the task that
#   set this one up and ends it.
# Entry: nothing. Exit: nothing.
.section .text.BoardSelectLeave, "ax", @progbits
.globl BoardSelectLeave
BoardSelectLeave:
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
    b 3f
     sb $t1, %lo(drawing_off)($at)
1:
    jal ObjectsRun
     nop
    b 4f
     lw $ra, 0x14($sp)
2:
    lbu $t2, %lo(frames_free)($t2)
    li $at, 0x2
    bne $t2, $at, 4f
     lw $ra, 0x14($sp)
    jal DataSlotsFreeScene
     nop
    lui $at, %hi(drawing_off)
    sb $zero, %lo(drawing_off)($at)
    lui $at, %hi(draw_wait_length)
    sb $zero, %lo(draw_wait_length)($at)
    jal TaskResume
     li $a0, 0x2
    jal TaskEnd
     li $a0, 0x4
3:
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
