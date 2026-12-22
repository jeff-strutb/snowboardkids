# The screen where the players choose their riders.

.set noreorder
.set noat
.set nomacro

# @routine 80004960 RiderSelectSetup
# WHAT IT DOES: Sets up the screen where the players choose their riders.
# HOW: Coming from another screen, or back from the next, loads the pictures
#   and finds the place of each player's rider in the row; straight from the
#   Controller Paks, gives the players the first riders in turn. Then makes the
#   screen's objects and clears its record.
# Entry: nothing. Exit: nothing; the next frame runs RiderSelectRun.
.section .text.RiderSelectSetup, "ax", @progbits
.globl RiderSelectSetup
RiderSelectSetup:
    lui $t6, %hi(rider_menu_files_loaded)
    lbu $t6, %lo(rider_menu_files_loaded)($t6)
    addiu $sp, $sp, -0x28
    beq $t6, $zero, 1f
     sw $ra, 0x24($sp)
    lui $t7, %hi(menu_cancelled)
    lbu $t7, %lo(menu_cancelled)($t7)
    li $v0, 0x1
    bne $v0, $t7, 6f
     lui $v1, %hi(current_task)
1:
    jal SongPlay
     li $a0, 0x1
    jal ViewsReset
     nop
    lui $at, %hi(D_800E0980)
    lwc1 $f4, %lo(D_800E0980)($at)       # 1.33333337f
    li $t8, 0xD0
    li $t9, 0x140
    li $t2, 0xF0
    sw $t2, 0x18($sp)
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    move $a0, $zero
    li $a1, 0xA0
    li $a2, 0x78
    li $a3, 0x120
    jal ViewOpen
     swc1 $f4, 0x1C($sp)
    lui $at, %hi(draw_wait_length)
    sb $zero, %lo(draw_wait_length)($at)
    lui $at, %hi(choice_blink)
    sb $zero, %lo(choice_blink)($at)
    lui $v1, %hi(current_task)
    lui $at, %hi(menu_cancelled)
    addiu $v1, $v1, %lo(current_task)
    sb $zero, %lo(menu_cancelled)($at)
    lw $t4, 0x0($v1)
    li $t3, 0xFF
    sw $t3, 0x18($t4)
    lw $t5, 0x0($v1)
    lui $at, %hi(screen_dark)
    sw $zero, 0x1C($t5)
    lw $t6, 0x0($v1)
    lui $a0, 0x5A                        # 0x005A0000
    lw $t7, 0x18($t6)
    lui $a1, 0x5A                        # 0x005A0000
    addiu $a1, $a1, -0x2020
    addiu $a0, $a0, -0x5560
    li $a2, 0x21
    jal FileLoadPacked
     sh $t7, %lo(screen_dark)($at)
    lui $a0, 0x24                        # 0x00240000
    lui $a1, 0x25                        # 0x00250000
    addiu $a1, $a1, -0x3720
    addiu $a0, $a0, 0x5A80
    jal FileLoadPacked
     li $a2, 0x1F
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
    lui $a0, 0x61                        # 0x00610000
    lui $a1, 0x61                        # 0x00610000
    addiu $a1, $a1, -0x670
    addiu $a0, $a0, -0xE60
    jal FileLoadPacked
     li $a2, 0x29
    jal ObjectListInit
     move $a0, $zero
    lui $t0, %hi(player_count)
    lbu $t0, %lo(player_count)($t0)
    move $a3, $zero
    blez $t0, 8f
     lui $a2, %hi(riders)
    lui $t1, %hi(menu_places)
    addiu $t1, $t1, %lo(menu_places)
    addiu $a2, $a2, %lo(riders)
    li $a1, 0x6
2:
    lui $v1, %hi(rider_row)
    lbu $a0, 0x5($a2)
    addiu $v1, $v1, %lo(rider_row)
    move $v0, $zero
3:
    lhu $t8, 0x0($v1)
    nop
    bne $a0, $t8, 4f
     addu $t9, $t1, $a3
    b 5f
     sb $v0, 0x0($t9)
4:
    addiu $v0, $v0, 0x1
    bne $v0, $a1, 3b
     addiu $v1, $v1, 0x2
5:
    addiu $a3, $a3, 0x1
    slt $at, $a3, $t0
    bne $at, $zero, 2b
     addiu $a2, $a2, 0x60C
    b 8f
     nop
6:
    addiu $v1, $v1, %lo(current_task)
    lw $t2, 0x0($v1)
    lui $t0, %hi(player_count)
    sw $v0, 0x18($t2)
    lbu $t0, %lo(player_count)($t0)
    lui $at, %hi(screen_dark)
    sh $v0, %lo(screen_dark)($at)
    blez $t0, 8f
     move $a3, $zero
    lui $a2, %hi(riders)
    lui $v1, %hi(menu_places)
    addiu $v1, $v1, %lo(menu_places)
    addiu $a2, $a2, %lo(riders)
7:
    addiu $v0, $a3, 0x1
    slt $at, $v0, $t0
    sb $a3, 0x5($a2)
    move $a3, $v0
    addiu $a2, $a2, 0x60C
    addiu $v1, $v1, 0x1
    bne $at, $zero, 7b
     sb $v0, -0x1($v1)
8:
    lui $a0, %hi(RiderBoxInit)
    addiu $a0, $a0, %lo(RiderBoxInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $at, %hi(menu_object_a)
    lui $a0, %hi(ChosenMarksInit)
    sw $v0, %lo(menu_object_a)($at)
    addiu $a0, $a0, %lo(ChosenMarksInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $at, %hi(chosen_marks_object)
    lui $a0, %hi(RiderHandsInit)
    sw $v0, %lo(chosen_marks_object)($at)
    addiu $a0, $a0, %lo(RiderHandsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $at, %hi(board_levels_object)
    lui $a0, %hi(FaceRowInit)
    sw $v0, %lo(board_levels_object)($at)
    addiu $a0, $a0, %lo(FaceRowInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $at, %hi(menu_object_b)
    lui $a0, %hi(RiderFactsInit)
    sw $v0, %lo(menu_object_b)($at)
    addiu $a0, $a0, %lo(RiderFactsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(RiderPanelsInit)
    addiu $a0, $a0, %lo(RiderPanelsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    lui $at, %hi(menu_object_c)
    lui $a0, %hi(RiderSelectRun)
    sw $v0, %lo(menu_object_c)($at)
    addiu $a0, $a0, %lo(RiderSelectRun)
    jal TaskSetStep
     move $a1, $zero
    lui $t0, %hi(player_count)
    lbu $t0, %lo(player_count)($t0)
    lui $a2, %hi(riders)
    blez $t0, 10f
     lui $t5, %hi(title_code_entered)
    lui $t3, %hi(menu_hold_frames)
    addiu $v0, $t3, %lo(menu_hold_frames)
    sll $t4, $t0, 1
    addu $v1, $t4, $v0
    addiu $a2, $a2, %lo(riders)
9:
    addiu $v0, $v0, 0x2
    sltu $at, $v0, $v1
    addiu $a2, $a2, 0x60C
    sb $zero, -0x604($a2)
    bne $at, $zero, 9b
     sh $zero, -0x2($v0)
10:
    lui $v0, %hi(rider_menu)
    addiu $v0, $v0, %lo(rider_menu)
    sb $zero, 0x0($v0)
    sb $zero, 0x1($v0)
    sb $zero, 0x2($v0)
    sh $zero, 0x8($v0)
    sh $zero, 0xA($v0)
    sb $zero, 0xC($v0)
    sb $zero, 0xD($v0)
    sb $zero, 0xE($v0)
    sb $zero, 0xF($v0)
    sh $zero, 0x10($v0)
    sh $zero, 0x12($v0)
    lui $at, %hi(rider_menu+0x6)
    lui $v0, %hi(riders_shared)
    addiu $v0, $v0, %lo(riders_shared)
    sb $zero, %lo(rider_menu+0x3)($at)
    sb $zero, %lo(rider_menu+0x4)($at)
    sb $zero, %lo(rider_menu+0x5)($at)
    sb $zero, %lo(rider_menu+0x6)($at)
    sb $zero, 0x0($v0)
    lbu $t5, %lo(title_code_entered)($t5)
    li $t6, 0x1
    beq $t5, $zero, 11f
     nop
    sb $t6, 0x0($v0)
11:
    jal ObjectsRun
     nop
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 80004CC8 RiderSelectRun
# WHAT IT DOES: Runs the choosing of riders.
# HOW: Left and right move a player along the row, held ones repeat every
#   other frame. A rider another player has, or one that is not open, is
#   skipped in the direction moved; past the end the player stays where he
#   was. With the title's code entered riders may be shared. A takes the rider
#   and B gives him back. The object raises a player's mark to 3 when he is
#   shown as ready; with all of them there the question of RiderSelectConfirm
#   follows. The flag that says the last player is ready is left unset when
#   there are no players.
# Entry: nothing. Exit: nothing; each rider's chosen_character the choice.
.section .text.RiderSelectRun, "ax", @progbits
.globl RiderSelectRun
RiderSelectRun:
    addiu $sp, $sp, -0x88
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
    lui $a2, %hi(rider_menu)
    beq $v0, $zero, 1f
     addiu $a2, $a2, %lo(rider_menu)
    sll $a0, $v0, 16
    sra $t7, $a0, 16
    move $a0, $t7
    li $a1, 0x24
    jal ScreenDarkStep
     move $a2, $zero
    lw $t8, 0x0($s0)
    li $t7, 0x1
    sw $v0, 0x18($t8)
    lw $t9, 0x0($s0)
    lui $at, %hi(rider_menu)
    lw $t6, 0x18($t9)
    nop
    bne $t6, $zero, 38f
     nop
    b 38f
     sb $t7, %lo(rider_menu)($at)
1:
    lbu $v0, 0x0($a2)
    li $s5, 0x1
    slti $at, $v0, 0x3
    beq $at, $zero, 6f
     nop
    bne $s5, $v0, 38f
     nop
    lh $t8, 0x8($a2)
    li $at, 0x100
    bne $t8, $at, 38f
     lui $v0, %hi(buttons_pressed)
    lw $v0, %lo(buttons_pressed)($v0)
    li $t7, 0x2
    andi $t9, $v0, 0x8000
    bne $t9, $zero, 2f
     andi $t6, $v0, 0x1000
    beq $t6, $zero, 38f
     nop
2:
    sb $t7, 0x0($a2)
    li $a0, 0x1
    jal SoundPlay
     li $a1, 0x32
    lui $a3, %hi(player_count)
    lbu $a3, %lo(player_count)($a3)
    lui $t8, %hi(pak_findings)
    blez $a3, 38f
     addiu $v0, $t8, %lo(pak_findings)
    sll $t9, $a3, 1
    addu $t0, $t9, $v0
    li $a2, 0x13
    li $a1, 0x5
    li $a0, 0x12
3:
    lh $v1, 0x0($v0)
    nop
    beq $a0, $v1, 4f
     nop
    bne $a1, $v1, 5f
     nop
4:
    sh $a2, 0x0($v0)
5:
    addiu $v0, $v0, 0x2
    sltu $at, $v0, $t0
    bne $at, $zero, 3b
     nop
    b 38f
     nop
6:
    lbu $t6, 0x2($a2)
    li $s5, 0x1
    bne $s5, $t6, 38f
     lui $a3, %hi(player_count)
    lbu $t7, 0xE($a2)
    li $s1, 0x1
    beq $t7, $zero, 7f
     li $ra, 0x5
    b 7f
     move $s1, $zero
7:
    lbu $t9, 0xF($a2)
    lui $s4, %hi(riders)
    beq $t9, $zero, 8f
     addiu $s4, $s4, %lo(riders)
    b 8f
     li $ra, 0x6
8:
    lbu $a3, %lo(player_count)($a3)
    move $s0, $zero
    blez $a3, 35f
     move $a0, $zero
    lui $s7, %hi(buttons_pressed)
    lui $t0, %hi(menu_places)
    lbu $t5, 0x6A($sp)
    addiu $t0, $t0, %lo(menu_places)
    addiu $s7, $s7, %lo(buttons_pressed)
    li $s3, 0x7
    li $s2, 0x6
9:
    lbu $t8, 0x8($s4)
    sw $a0, 0x48($sp)
    bne $t8, $zero, 33f
     lui $v0, %hi(buttons_held)
    lw $t6, 0x48($sp)
    addu $fp, $t0, $s0
    addu $v0, $v0, $t6
    lb $t2, 0x0($fp)
    lw $v0, %lo(buttons_held)($v0)
    lui $at, 0x4                         # 0x00040100
    ori $at, $at, 0x100
    lui $t9, %hi(menu_hold_frames)
    lui $t3, %hi(riders_shared)
    lbu $t3, %lo(riders_shared)($t3)
    addiu $t9, $t9, %lo(menu_hold_frames)
    sll $t7, $s0, 1
    and $a1, $v0, $at
    addu $t1, $t7, $t9
    andi $a0, $t2, 0xFF
    bne $a1, $zero, 10f
     sw $t2, 0x50($sp)
    lui $at, 0x8                         # 0x00080200
    ori $at, $at, 0x200
    and $t8, $v0, $at
    bne $t8, $zero, 10f
     nop
    sh $zero, 0x0($t1)
10:
    lw $s6, 0x0($s7)
    lui $at, 0x8                         # 0x00080200
    ori $at, $at, 0x200
    and $t6, $s6, $at
    bne $t6, $zero, 11f
     lui $at, 0x8                         # 0x00080200
    ori $at, $at, 0x200
    and $t7, $v0, $at
    beq $t7, $zero, 14f
     lui $at, 0x4                         # 0x00040000
    lhu $v0, 0x0($t1)
    nop
    slti $at, $v0, 0xB
    bne $at, $zero, 13f
     andi $t9, $v0, 0x1
    beq $t9, $zero, 14f
     lui $at, 0x4                         # 0x00040000
11:
    lhu $v1, 0x0($t1)
    move $v0, $s1
    bne $v1, $zero, 12f
     slt $at, $v0, $a0
    addiu $t8, $v1, 0x1
    sh $t8, 0x0($t1)
12:
    beq $at, $zero, 14f
     lui $at, 0x4                         # 0x00040000
    addiu $a0, $a0, -0x1
    andi $t6, $a0, 0xFF
    move $a0, $t6
    li $t5, 0x1
13:
    lui $at, 0x4                         # 0x00040100
14:
    ori $at, $at, 0x100
    and $t7, $s6, $at
    lhu $v1, 0x0($t1)
    bne $t7, $zero, 15f
     move $a2, $a0
    beq $a1, $zero, 17f
     slti $at, $v1, 0xB
    bne $at, $zero, 17f
     move $v0, $v1
    andi $t9, $v0, 0x1
    beq $t9, $zero, 17f
     nop
15:
    bne $v1, $zero, 16f
     move $a1, $ra
    addiu $t8, $v1, 0x1
    sh $t8, 0x0($t1)
    andi $v1, $t8, 0xFFFF
16:
    slt $at, $a2, $a1
    beq $at, $zero, 17f
     nop
    addiu $a0, $a0, 0x1
    andi $t6, $a0, 0xFF
    move $a0, $t6
    li $t5, 0x2
17:
    beq $v1, $zero, 18f
     addiu $t7, $v1, 0x1
    andi $t9, $t7, 0xFFFF
    ori $at, $zero, 0xFFFF
    bne $t9, $at, 18f
     sh $t7, 0x0($t1)
    li $t8, 0xC
    sh $t8, 0x0($t1)
18:
    bne $t3, $zero, 29f
     lui $t4, %hi(rider_menu+0xF)
    lui $t3, %hi(rider_menu+0xE)
    lbu $t3, %lo(rider_menu+0xE)($t3)
    lbu $t4, %lo(rider_menu+0xF)($t4)
    move $t1, $zero
    move $v1, $zero
19:
    blez $a3, 22f
     move $v0, $zero
20:
    beq $v0, $s0, 21f
     addu $t6, $t0, $v0
    lb $t7, 0x0($t6)
    nop
    bne $a0, $t7, 21f
     nop
    addiu $v1, $v1, 0x1
    andi $t9, $v1, 0xFF
    move $v1, $t9
21:
    addiu $v0, $v0, 0x1
    slt $at, $v0, $a3
    bne $at, $zero, 20b
     nop
22:
    bne $t3, $zero, 23f
     addiu $t1, $t1, 0x1
    bne $a0, $zero, 23f
     nop
    addiu $v1, $v1, 0x1
    andi $t8, $v1, 0xFF
    move $v1, $t8
23:
    bne $t4, $zero, 24f
     move $v0, $s1
    bne $s2, $a0, 24f
     nop
    addiu $v1, $v1, 0x1
    andi $t6, $v1, 0xFF
    move $v1, $t6
24:
    beq $v1, $zero, 28f
     nop
    bne $s5, $t5, 25f
     move $a1, $ra
    addiu $a0, $a0, -0x1
    andi $t7, $a0, 0xFF
    b 26f
     move $a0, $t7
25:
    addiu $a0, $a0, 0x1
    andi $t9, $a0, 0xFF
    move $a0, $t9
26:
    slt $at, $a0, $v0
    beq $at, $zero, 27f
     move $a2, $a0
    andi $a0, $t2, 0xFF
    move $a2, $a0
27:
    slt $at, $a1, $a2
    beq $at, $zero, 28f
     nop
    andi $a0, $t2, 0xFF
28:
    beq $v1, $zero, 30f
     lw $t8, 0x50($sp)
    bne $t1, $s3, 19b
     move $v1, $zero
29:
    lw $t8, 0x50($sp)
30:
    move $a2, $a0
    beq $a0, $t8, 31f
     li $a1, 0x32
    sh $ra, 0x64($sp)
    li $a0, 0x19
    sw $a2, 0x40($sp)
    jal SoundPlay
     sb $t5, 0x6A($sp)
    lui $t0, %hi(menu_places)
    lw $a2, 0x40($sp)
    lbu $t5, 0x6A($sp)
    lhu $ra, 0x64($sp)
    lw $s6, 0x0($s7)
    addiu $t0, $t0, %lo(menu_places)
31:
    sb $a2, 0x0($fp)
    lb $v0, 0x0($fp)
    lui $t7, %hi(rider_row)
    sll $t6, $v0, 1
    addu $t7, $t7, $t6
    lhu $t7, %lo(rider_row)($t7)
    andi $t9, $s6, 0x8000
    move $v0, $t6
    bne $t9, $zero, 32f
     sb $t7, 0x5($s4)
    andi $t8, $s6, 0x1000
    beq $t8, $zero, 33f
     nop
32:
    lbu $t6, 0x8($s4)
    lui $a0, %hi(rider_voices)
    bne $t6, $zero, 33f
     addu $a0, $a0, $v0
    lui $t7, %hi(rider_menu)
    addiu $t7, $t7, %lo(rider_menu)
    addu $v1, $s0, $t7
    lh $a0, %lo(rider_voices)($a0)
    sh $ra, 0x64($sp)
    sw $v1, 0x54($sp)
    li $a1, 0x32
    jal SoundPlay
     sb $t5, 0x6A($sp)
    lw $v1, 0x54($sp)
    lui $t0, %hi(menu_places)
    li $t9, 0x1
    li $t8, 0x1
    lbu $t5, 0x6A($sp)
    lhu $ra, 0x64($sp)
    addiu $t0, $t0, %lo(menu_places)
    sb $t9, 0x8($s4)
    sb $t8, 0x3($v1)
33:
    lw $t6, 0x0($s7)
    lw $a0, 0x48($sp)
    lui $a3, %hi(player_count)
    lbu $a3, %lo(player_count)($a3)
    lbu $v0, 0x8($s4)
    andi $t7, $t6, 0x4000
    beq $t7, $zero, 34f
     addiu $a0, $a0, 0x4
    beq $v0, $zero, 34f
     lui $at, %hi(rider_menu+0x3)
    sb $zero, 0x8($s4)
    addu $at, $at, $s0
    sb $zero, %lo(rider_menu+0x3)($at)
    lbu $v0, 0x8($s4)
    nop
34:
    addiu $s0, $s0, 0x1
    slt $at, $s0, $a3
    addiu $s4, $s4, 0x60C
    addiu $s7, $s7, 0x4
    bne $at, $zero, 9b
     andi $t9, $v0, 0x1
    sb $t5, 0x6A($sp)
    sb $t9, 0x68($sp)
35:
    lbu $v1, 0x68($sp)
    sll $t7, $a3, 2
    beq $v1, $zero, 38f
     subu $t7, $t7, $a3
    blez $a3, 37f
     move $v0, $zero
    lui $t8, %hi(rider_menu)
    addiu $v1, $t8, %lo(rider_menu)
    addu $a0, $a3, $v1
36:
    lbu $t6, 0x3($v1)
    addiu $v1, $v1, 0x1
    sltu $at, $v1, $a0
    bne $at, $zero, 36b
     addu $v0, $v0, $t6
37:
    bne $v0, $t7, 38f
     li $t9, 0x4
    lui $v0, %hi(rider_menu)
    addiu $v0, $v0, %lo(rider_menu)
    li $t8, 0x100
    lui $a0, %hi(RiderSelectConfirm)
    sb $t9, 0x0($v0)
    sb $zero, 0xC($v0)
    sb $zero, 0xD($v0)
    sh $t8, 0xA($v0)
    addiu $a0, $a0, %lo(RiderSelectConfirm)
    jal TaskSetStep
     move $a1, $zero
38:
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
     addiu $sp, $sp, 0x88

# @routine 80005290 RiderSelectConfirm
# WHAT IT DOES: Asks whether the riders chosen are right.
# HOW: Waits for the window to be open. The first answer goes on; the second,
#   or B, gives all riders back and returns to the choosing.
# Entry: nothing. Exit: nothing.
.section .text.RiderSelectConfirm, "ax", @progbits
.globl RiderSelectConfirm
RiderSelectConfirm:
    lui $a2, %hi(rider_menu)
    addiu $a2, $a2, %lo(rider_menu)
    lh $t6, 0x8($a2)
    addiu $sp, $sp, -0x18
    li $at, 0x100
    bne $t6, $at, 11f
     sw $ra, 0x14($sp)
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    lui $at, 0x1                         # 0x00010800
    lbu $v0, 0xC($a2)
    ori $at, $at, 0x800
    and $t7, $v1, $at
    beq $t7, $zero, 1f
     move $a0, $v0
    beq $v0, $zero, 1f
     addiu $t8, $v0, -0x1
    sb $t8, 0xC($a2)
    b 2f
     andi $v0, $t8, 0xFF
1:
    lui $at, 0x2                         # 0x00020400
    ori $at, $at, 0x400
    and $t9, $v1, $at
    beq $t9, $zero, 2f
     nop
    bne $v0, $zero, 2f
     addiu $t0, $v0, 0x1
    sb $t0, 0xC($a2)
    andi $v0, $t0, 0xFF
2:
    beq $v0, $a0, 3f
     li $a1, 0x32
    jal SoundPlay
     li $a0, 0x19
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    nop
3:
    andi $t1, $v1, 0x8000
    bne $t1, $zero, 4f
     andi $t2, $v1, 0x1000
    beq $t2, $zero, 8f
     andi $t9, $v1, 0x4000
4:
    li $a0, 0x18
    jal SoundPlay
     li $a1, 0x32
    lui $a2, %hi(rider_menu)
    addiu $a2, $a2, %lo(rider_menu)
    lbu $t3, 0xC($a2)
    lui $a0, %hi(RiderSelectLeave)
    bne $t3, $zero, 5f
     lui $a1, %hi(player_count)
    addiu $a0, $a0, %lo(RiderSelectLeave)
    jal TaskSetStep
     move $a1, $zero
    lui $a2, %hi(rider_menu)
    addiu $a2, $a2, %lo(rider_menu)
    li $t4, 0x8C
    li $t5, 0x44
    li $t6, 0x3
    sh $t4, 0x10($a2)
    sh $t5, 0x12($a2)
    b 11f
     sb $t6, 0x1($a2)
5:
    lbu $a1, %lo(player_count)($a1)
    lui $v1, %hi(riders)
    blez $a1, 7f
     addiu $v1, $v1, %lo(riders)
    lui $t7, %hi(rider_menu)
    addiu $v0, $t7, %lo(rider_menu)
    addu $a0, $a1, $v0
6:
    addiu $v0, $v0, 0x1
    sltu $at, $v0, $a0
    addiu $v1, $v1, 0x60C
    sb $zero, -0x604($v1)
    bne $at, $zero, 6b
     sb $zero, 0x2($v0)
7:
    lui $a0, %hi(RiderSelectRun)
    addiu $a0, $a0, %lo(RiderSelectRun)
    jal TaskSetStep
     move $a1, $zero
    lui $a2, %hi(rider_menu)
    addiu $a2, $a2, %lo(rider_menu)
    li $t8, 0x3
    sb $t8, 0x0($a2)
    b 11f
     sh $zero, 0x8($a2)
8:
    beq $t9, $zero, 11f
     li $a0, 0x18
    jal SoundPlay
     li $a1, 0x32
    lui $a1, %hi(player_count)
    lbu $a1, %lo(player_count)($a1)
    lui $v1, %hi(riders)
    blez $a1, 10f
     addiu $v1, $v1, %lo(riders)
    lui $t0, %hi(rider_menu)
    addiu $v0, $t0, %lo(rider_menu)
    addu $a0, $a1, $v0
9:
    addiu $v0, $v0, 0x1
    sltu $at, $v0, $a0
    addiu $v1, $v1, 0x60C
    sb $zero, -0x604($v1)
    bne $at, $zero, 9b
     sb $zero, 0x2($v0)
10:
    lui $a0, %hi(RiderSelectRun)
    addiu $a0, $a0, %lo(RiderSelectRun)
    jal TaskSetStep
     move $a1, $zero
    lui $a2, %hi(rider_menu)
    addiu $a2, $a2, %lo(rider_menu)
    li $t1, 0x3
    sb $t1, 0x0($a2)
    sh $zero, 0x8($a2)
11:
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80005468 RiderSelectLeave
# WHAT IT DOES: Leaves the choosing of riders.
# HOW: Fades out; once the last frame is off the screen, wakes the task that
#   set this one up and ends it.
# Entry: nothing. Exit: nothing.
.section .text.RiderSelectLeave, "ax", @progbits
.globl RiderSelectLeave
RiderSelectLeave:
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
    lui $at, %hi(scene_signal)
    sw $zero, %lo(scene_signal)($at)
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
